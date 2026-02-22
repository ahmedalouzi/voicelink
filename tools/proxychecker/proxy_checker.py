#!/usr/bin/env python3
"""Advanced asynchronous proxy checker.

Features:
- TCP reachability probe
- Multi-website HTTP(S) checks through proxy
- Optional IP-change verification via public endpoint
- Optional real browser verification with Playwright (Chromium)
- JSON / CSV reports and export of working proxies
"""

from __future__ import annotations

import argparse
import asyncio
import csv
import json
import re
import sys
import time
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any
from urllib.parse import quote, urlsplit

try:
    import httpx
except ImportError as exc:  # pragma: no cover - runtime dependency guard
    raise SystemExit(
        "Missing dependency: httpx. Install with `pip install httpx[socks]`."
    ) from exc

DEFAULT_URLS = (
    "https://example.com",
    "https://httpbin.org/get",
)
DEFAULT_IP_URL = "https://api.ipify.org?format=json"
DEFAULT_USER_AGENT = (
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
    "AppleWebKit/537.36 (KHTML, like Gecko) "
    "Chrome/127.0.0.0 Safari/537.36"
)
SUPPORTED_SCHEMES = {"http", "https", "socks4", "socks5", "socks5h"}
TITLE_RE = re.compile(r"<title[^>]*>(.*?)</title>", flags=re.IGNORECASE | re.DOTALL)
IP_RE = re.compile(
    r"\b(?:\d{1,3}\.){3}\d{1,3}\b|"
    r"\b(?:[0-9a-fA-F]{0,4}:){2,7}[0-9a-fA-F]{0,4}\b"
)


@dataclass(slots=True)
class ProxySpec:
    raw: str
    normalized: str
    scheme: str
    host: str
    port: int
    username: str | None = None
    password: str | None = None

    @property
    def host_for_url(self) -> str:
        return f"[{self.host}]" if ":" in self.host else self.host

    @property
    def masked(self) -> str:
        auth = ""
        if self.username:
            auth = f"{self.username}:***@"
        return f"{self.scheme}://{auth}{self.host_for_url}:{self.port}"

    @property
    def browser_server(self) -> str:
        return f"{self.scheme}://{self.host_for_url}:{self.port}"


@dataclass(slots=True)
class TargetResult:
    url: str
    ok: bool
    status_code: int | None = None
    latency_ms: float | None = None
    title: str | None = None
    error: str | None = None


@dataclass(slots=True)
class ProxyCheckResult:
    proxy: str
    raw_input: str
    scheme: str
    tcp_ok: bool = False
    tcp_latency_ms: float | None = None
    http_ok: bool = False
    browser_ok: bool | None = None
    working: bool = False
    ip_via_proxy: str | None = None
    ip_changed: bool | None = None
    web_successes: int = 0
    web_total: int = 0
    targets: list[TargetResult] = field(default_factory=list)
    browser_targets: list[TargetResult] = field(default_factory=list)
    error: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "proxy": self.proxy,
            "raw_input": self.raw_input,
            "scheme": self.scheme,
            "tcp_ok": self.tcp_ok,
            "tcp_latency_ms": self.tcp_latency_ms,
            "http_ok": self.http_ok,
            "browser_ok": self.browser_ok,
            "working": self.working,
            "ip_via_proxy": self.ip_via_proxy,
            "ip_changed": self.ip_changed,
            "web_successes": self.web_successes,
            "web_total": self.web_total,
            "targets": [target.__dict__ for target in self.targets],
            "browser_targets": [target.__dict__ for target in self.browser_targets],
            "error": self.error,
        }


@dataclass(slots=True)
class CheckerConfig:
    urls: list[str]
    timeout: float
    tcp_timeout: float
    concurrency: int
    min_success: int
    verify_tls: bool
    user_agent: str
    ip_url: str
    check_ip: bool
    browser_mode: str
    browser_timeout: float
    browser_workers: int
    browser_headless: bool
    max_body_kb: int
    browser_only_web_ok: bool


@dataclass(slots=True)
class FetchResult:
    status_code: int | None
    latency_ms: float | None
    body_sample: bytes = b""
    error: str | None = None


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Advanced proxy checker for websites and browser validation."
    )
    parser.add_argument(
        "-f",
        "--file",
        type=Path,
        help="Path to proxies file (one proxy per line).",
    )
    parser.add_argument(
        "-p",
        "--proxy",
        action="append",
        default=[],
        help="Proxy entry, e.g. socks5://user:pass@1.2.3.4:1080 or 1.2.3.4:8080.",
    )
    parser.add_argument(
        "--default-scheme",
        default="http",
        choices=sorted(SUPPORTED_SCHEMES),
        help="Scheme used when proxy has no scheme.",
    )
    parser.add_argument(
        "-u",
        "--url",
        action="append",
        default=[],
        help="Target URL to verify through proxy (can be repeated).",
    )
    parser.add_argument(
        "--ip-url",
        default=DEFAULT_IP_URL,
        help="URL returning caller IP (JSON/plaintext).",
    )
    parser.add_argument(
        "--no-ip-check",
        action="store_true",
        help="Disable direct/proxy IP comparison check.",
    )
    parser.add_argument(
        "--timeout",
        type=float,
        default=12.0,
        help="HTTP request timeout in seconds.",
    )
    parser.add_argument(
        "--tcp-timeout",
        type=float,
        default=4.0,
        help="TCP connect timeout in seconds.",
    )
    parser.add_argument(
        "--concurrency",
        type=int,
        default=100,
        help="Concurrent proxy checks.",
    )
    parser.add_argument(
        "--min-success",
        type=int,
        default=1,
        help="Minimum successful website checks required.",
    )
    parser.add_argument(
        "--insecure",
        action="store_true",
        help="Disable TLS certificate verification.",
    )
    parser.add_argument(
        "--user-agent",
        default=DEFAULT_USER_AGENT,
        help="User-Agent used for HTTP and browser checks.",
    )
    parser.add_argument(
        "--max-body-kb",
        type=int,
        default=128,
        help="Max response body sample size in KB.",
    )
    parser.add_argument(
        "--browser-mode",
        default="auto",
        choices=("auto", "on", "off"),
        help=(
            "Browser check mode: auto (if Playwright is available), "
            "on (required), off (disable)."
        ),
    )
    parser.add_argument(
        "--browser-timeout",
        type=float,
        default=20.0,
        help="Per-page browser timeout in seconds.",
    )
    parser.add_argument(
        "--browser-workers",
        type=int,
        default=5,
        help="Parallel browser checks.",
    )
    parser.add_argument(
        "--browser-headful",
        action="store_true",
        help="Run browser in headful mode instead of headless.",
    )
    parser.add_argument(
        "--browser-on-all",
        action="store_true",
        help="Run browser checks for all proxies (default is only HTTP-OK).",
    )
    parser.add_argument(
        "--json-out",
        type=Path,
        help="Write full report to JSON file.",
    )
    parser.add_argument(
        "--csv-out",
        type=Path,
        help="Write flat report to CSV file.",
    )
    parser.add_argument(
        "--working-out",
        type=Path,
        help="Write only working proxies to file.",
    )
    parser.add_argument(
        "--quiet",
        action="store_true",
        help="Only print summary.",
    )
    return parser.parse_args()


def parse_proxy(raw_proxy: str, default_scheme: str) -> ProxySpec:
    raw = raw_proxy.strip()
    if not raw:
        raise ValueError("empty proxy entry")
    if "://" not in raw:
        raw = f"{default_scheme}://{raw}"

    split = urlsplit(raw)
    scheme = split.scheme.lower()
    if scheme == "socks":
        scheme = "socks5"
    if scheme not in SUPPORTED_SCHEMES:
        raise ValueError(f"unsupported scheme '{scheme}'")
    if not split.hostname:
        raise ValueError("missing host")
    if split.port is None:
        raise ValueError("missing port")

    host = split.hostname
    host_for_url = f"[{host}]" if ":" in host else host

    auth = ""
    if split.username:
        auth = quote(split.username, safe="")
        if split.password:
            auth += ":" + quote(split.password, safe="")
        auth += "@"

    normalized = f"{scheme}://{auth}{host_for_url}:{split.port}"
    return ProxySpec(
        raw=raw_proxy,
        normalized=normalized,
        scheme=scheme,
        host=host,
        port=split.port,
        username=split.username,
        password=split.password,
    )


def load_proxy_lines(file_path: Path | None, inline: list[str]) -> list[str]:
    lines: list[str] = []
    if file_path:
        if not file_path.exists():
            raise FileNotFoundError(f"proxy file not found: {file_path}")
        lines.extend(file_path.read_text(encoding="utf-8").splitlines())
    lines.extend(inline)
    cleaned: list[str] = []
    seen: set[str] = set()
    for line in lines:
        value = line.strip()
        if not value or value.startswith("#"):
            continue
        if value in seen:
            continue
        seen.add(value)
        cleaned.append(value)
    return cleaned


def decode_body(body: bytes) -> str:
    if not body:
        return ""
    for encoding in ("utf-8", "latin-1"):
        try:
            return body.decode(encoding, errors="ignore")
        except UnicodeDecodeError:
            continue
    return ""


def extract_title(body: bytes) -> str | None:
    text = decode_body(body)
    if not text:
        return None
    match = TITLE_RE.search(text)
    if not match:
        return None
    title = " ".join(match.group(1).split())
    return title[:200] if title else None


def extract_ip(body: bytes) -> str | None:
    text = decode_body(body).strip()
    if not text:
        return None
    try:
        data = json.loads(text)
        if isinstance(data, dict):
            for key in ("ip", "origin", "client_ip"):
                value = data.get(key)
                if isinstance(value, str) and value.strip():
                    candidate = value.strip().split(",")[0].strip()
                    return candidate or None
    except json.JSONDecodeError:
        pass
    match = IP_RE.search(text)
    return match.group(0) if match else None


def build_client(
    *,
    proxy_url: str | None,
    timeout: httpx.Timeout,
    verify_tls: bool,
    user_agent: str,
) -> httpx.AsyncClient:
    base_kwargs: dict[str, Any] = {
        "timeout": timeout,
        "verify": verify_tls,
        "follow_redirects": True,
        "headers": {
            "User-Agent": user_agent,
            "Accept": "text/html,application/json;q=0.9,*/*;q=0.8",
            "Accept-Language": "en-US,en;q=0.9",
        },
    }
    if proxy_url is None:
        return httpx.AsyncClient(**base_kwargs)
    try:
        return httpx.AsyncClient(proxy=proxy_url, **base_kwargs)
    except TypeError:
        return httpx.AsyncClient(proxies=proxy_url, **base_kwargs)


async def fetch_sample(
    client: httpx.AsyncClient,
    url: str,
    max_bytes: int,
) -> FetchResult:
    start = time.perf_counter()
    try:
        async with client.stream("GET", url) as response:
            sample = bytearray()
            async for chunk in response.aiter_bytes():
                if max_bytes <= 0:
                    break
                remaining = max_bytes - len(sample)
                if remaining <= 0:
                    break
                sample.extend(chunk[:remaining])
                if len(sample) >= max_bytes:
                    break
        latency_ms = (time.perf_counter() - start) * 1000
        return FetchResult(
            status_code=response.status_code,
            latency_ms=latency_ms,
            body_sample=bytes(sample),
        )
    except Exception as exc:
        return FetchResult(
            status_code=None,
            latency_ms=None,
            error=f"{type(exc).__name__}: {exc}",
        )


async def tcp_probe(host: str, port: int, timeout: float) -> tuple[bool, float | None, str | None]:
    start = time.perf_counter()
    try:
        _, writer = await asyncio.wait_for(
            asyncio.open_connection(host=host, port=port),
            timeout=timeout,
        )
        writer.close()
        await writer.wait_closed()
        return True, (time.perf_counter() - start) * 1000, None
    except Exception as exc:
        return False, None, f"{type(exc).__name__}: {exc}"


def evaluate_website_result(url: str, fetch_result: FetchResult) -> TargetResult:
    if fetch_result.error:
        return TargetResult(
            url=url,
            ok=False,
            error=fetch_result.error,
        )
    status = fetch_result.status_code
    title = extract_title(fetch_result.body_sample)
    ok = bool(status is not None and 200 <= status < 400 and fetch_result.body_sample)
    error = None if ok else f"unexpected status: {status}"
    return TargetResult(
        url=url,
        ok=ok,
        status_code=status,
        latency_ms=fetch_result.latency_ms,
        title=title,
        error=error,
    )


async def fetch_direct_ip(
    ip_url: str,
    timeout_seconds: float,
    verify_tls: bool,
    user_agent: str,
    max_bytes: int,
) -> str | None:
    timeout = httpx.Timeout(timeout_seconds, connect=min(timeout_seconds, 5.0))
    try:
        async with build_client(
            proxy_url=None,
            timeout=timeout,
            verify_tls=verify_tls,
            user_agent=user_agent,
        ) as client:
            result = await fetch_sample(client, ip_url, max_bytes=max_bytes)
            if result.error:
                return None
            return extract_ip(result.body_sample)
    except Exception:
        return None


async def check_proxy_http(
    proxy: ProxySpec,
    config: CheckerConfig,
    direct_ip: str | None,
) -> ProxyCheckResult:
    result = ProxyCheckResult(
        proxy=proxy.masked,
        raw_input=proxy.raw,
        scheme=proxy.scheme,
        web_total=len(config.urls),
    )

    tcp_ok, tcp_latency_ms, tcp_error = await tcp_probe(proxy.host, proxy.port, config.tcp_timeout)
    result.tcp_ok = tcp_ok
    result.tcp_latency_ms = tcp_latency_ms
    if not tcp_ok:
        result.error = f"TCP probe failed: {tcp_error}"
        return result

    timeout = httpx.Timeout(
        config.timeout,
        connect=min(config.timeout, config.tcp_timeout + 2),
    )
    max_body_bytes = config.max_body_kb * 1024
    try:
        async with build_client(
            proxy_url=proxy.normalized,
            timeout=timeout,
            verify_tls=config.verify_tls,
            user_agent=config.user_agent,
        ) as client:
            if config.check_ip:
                ip_result = await fetch_sample(client, config.ip_url, max_body_bytes)
                if ip_result.error:
                    result.error = f"IP check failed: {ip_result.error}"
                else:
                    result.ip_via_proxy = extract_ip(ip_result.body_sample)
                    if direct_ip and result.ip_via_proxy:
                        result.ip_changed = direct_ip != result.ip_via_proxy

            for url in config.urls:
                website_fetch = await fetch_sample(client, url, max_body_bytes)
                target_result = evaluate_website_result(url, website_fetch)
                result.targets.append(target_result)
                if target_result.ok:
                    result.web_successes += 1

            result.http_ok = result.web_successes >= config.min_success
    except Exception as exc:
        result.error = f"HTTP checks failed: {type(exc).__name__}: {exc}"

    return result


async def check_http_batch(
    proxies: list[ProxySpec],
    config: CheckerConfig,
    direct_ip: str | None,
) -> list[ProxyCheckResult]:
    semaphore = asyncio.Semaphore(config.concurrency)

    async def runner(proxy: ProxySpec) -> ProxyCheckResult:
        async with semaphore:
            return await check_proxy_http(proxy, config, direct_ip)

    tasks = [asyncio.create_task(runner(proxy)) for proxy in proxies]
    return await asyncio.gather(*tasks)


def should_run_browser(mode: str, playwright_available: bool) -> bool:
    if mode == "off":
        return False
    if mode == "on":
        return True
    return playwright_available


def check_playwright_import() -> tuple[bool, str | None]:
    try:
        from playwright.async_api import async_playwright  # noqa: F401
    except Exception as exc:  # pragma: no cover - runtime environment detail
        return False, f"{type(exc).__name__}: {exc}"
    return True, None


async def run_browser_probe(
    proxy: ProxySpec,
    config: CheckerConfig,
) -> tuple[bool, list[TargetResult], str | None]:
    try:
        from playwright.async_api import async_playwright
    except Exception as exc:  # pragma: no cover - runtime dependency guard
        return False, [], f"Playwright unavailable: {type(exc).__name__}: {exc}"

    browser_targets: list[TargetResult] = []
    proxy_cfg: dict[str, str] = {"server": proxy.browser_server}
    if proxy.username:
        proxy_cfg["username"] = proxy.username
    if proxy.password:
        proxy_cfg["password"] = proxy.password

    async with async_playwright() as playwright:
        browser = None
        context = None
        try:
            browser = await playwright.chromium.launch(
                headless=config.browser_headless,
                proxy=proxy_cfg,
            )
            context = await browser.new_context(
                user_agent=config.user_agent,
                ignore_https_errors=not config.verify_tls,
            )
            page = await context.new_page()
            for url in config.urls:
                started = time.perf_counter()
                try:
                    response = await page.goto(
                        url,
                        wait_until="domcontentloaded",
                        timeout=int(config.browser_timeout * 1000),
                    )
                    latency_ms = (time.perf_counter() - started) * 1000
                    status = response.status if response else None
                    title = await page.title()
                    ok = bool(status is not None and 200 <= status < 400)
                    browser_targets.append(
                        TargetResult(
                            url=url,
                            ok=ok,
                            status_code=status,
                            latency_ms=latency_ms,
                            title=title[:200] if title else None,
                            error=None if ok else f"unexpected status: {status}",
                        )
                    )
                except Exception as exc:
                    browser_targets.append(
                        TargetResult(
                            url=url,
                            ok=False,
                            error=f"{type(exc).__name__}: {exc}",
                        )
                    )
            successes = sum(1 for item in browser_targets if item.ok)
            return successes >= config.min_success, browser_targets, None
        except Exception as exc:
            return False, browser_targets, f"{type(exc).__name__}: {exc}"
        finally:
            if context:
                await context.close()
            if browser:
                await browser.close()


async def run_browser_batch(
    proxies: list[ProxySpec],
    result_by_proxy: dict[str, ProxyCheckResult],
    config: CheckerConfig,
) -> None:
    semaphore = asyncio.Semaphore(config.browser_workers)

    async def runner(proxy: ProxySpec) -> None:
        async with semaphore:
            ok, targets, error = await run_browser_probe(proxy, config)
            result = result_by_proxy[proxy.raw]
            result.browser_ok = ok
            result.browser_targets = targets
            if error:
                if result.error:
                    result.error = f"{result.error} | Browser error: {error}"
                else:
                    result.error = f"Browser error: {error}"

    tasks = [asyncio.create_task(runner(proxy)) for proxy in proxies]
    if tasks:
        await asyncio.gather(*tasks)


def write_json(path: Path, report: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(report, indent=2), encoding="utf-8")


def write_csv(path: Path, results: list[ProxyCheckResult]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle,
            fieldnames=[
                "proxy",
                "raw_input",
                "scheme",
                "tcp_ok",
                "tcp_latency_ms",
                "http_ok",
                "browser_ok",
                "working",
                "ip_via_proxy",
                "ip_changed",
                "web_successes",
                "web_total",
                "error",
            ],
        )
        writer.writeheader()
        for result in results:
            writer.writerow(
                {
                    "proxy": result.proxy,
                    "raw_input": result.raw_input,
                    "scheme": result.scheme,
                    "tcp_ok": result.tcp_ok,
                    "tcp_latency_ms": result.tcp_latency_ms,
                    "http_ok": result.http_ok,
                    "browser_ok": result.browser_ok,
                    "working": result.working,
                    "ip_via_proxy": result.ip_via_proxy,
                    "ip_changed": result.ip_changed,
                    "web_successes": result.web_successes,
                    "web_total": result.web_total,
                    "error": result.error,
                }
            )


def write_working(path: Path, results: list[ProxyCheckResult]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as handle:
        for result in results:
            if result.working:
                handle.write(f"{result.raw_input}\n")


def print_detailed(results: list[ProxyCheckResult]) -> None:
    for result in results:
        label = "WORKING" if result.working else "FAILED"
        print(
            f"[{label}] {result.proxy} "
            f"tcp={result.tcp_ok} http={result.http_ok} browser={result.browser_ok} "
            f"success={result.web_successes}/{result.web_total}"
        )
        if result.ip_via_proxy:
            print(f"   ip_via_proxy={result.ip_via_proxy} changed={result.ip_changed}")
        for target in result.targets:
            print(
                "   web"
                f" url={target.url} ok={target.ok} status={target.status_code} "
                f"latency_ms={target.latency_ms} title={target.title!r} err={target.error}"
            )
        for target in result.browser_targets:
            print(
                "   browser"
                f" url={target.url} ok={target.ok} status={target.status_code} "
                f"latency_ms={target.latency_ms} title={target.title!r} err={target.error}"
            )
        if result.error:
            print(f"   error={result.error}")


def print_summary(
    *,
    total_input: int,
    total_valid: int,
    total_working: int,
    parse_errors: list[str],
    browser_enabled: bool,
    direct_ip: str | None,
) -> None:
    print("\n=== Proxy Checker Summary ===")
    print(f"Input entries:        {total_input}")
    print(f"Valid proxy entries:  {total_valid}")
    print(f"Working proxies:      {total_working}")
    print(f"Browser check:        {'enabled' if browser_enabled else 'disabled'}")
    print(f"Direct IP detected:   {direct_ip or 'unknown'}")
    if parse_errors:
        print(f"Invalid proxy lines:  {len(parse_errors)}")
        for line in parse_errors:
            print(f"  - {line}")


def finalize_working_flag(
    results: list[ProxyCheckResult],
    browser_enabled: bool,
) -> None:
    for result in results:
        base_ok = result.tcp_ok and result.http_ok
        if browser_enabled:
            result.working = base_ok and bool(result.browser_ok)
        else:
            result.working = base_ok


async def async_main(args: argparse.Namespace) -> int:
    raw_proxy_lines = load_proxy_lines(args.file, args.proxy)
    if not raw_proxy_lines:
        print("No proxy entries supplied. Use --file and/or --proxy.", file=sys.stderr)
        return 2

    parsed_proxies: list[ProxySpec] = []
    parse_errors: list[str] = []
    for line in raw_proxy_lines:
        try:
            parsed_proxies.append(parse_proxy(line, args.default_scheme))
        except ValueError as exc:
            parse_errors.append(f"{line!r}: {exc}")

    if not parsed_proxies:
        print("No valid proxies after parsing.", file=sys.stderr)
        for issue in parse_errors:
            print(f" - {issue}", file=sys.stderr)
        return 2

    browser_available, browser_import_error = check_playwright_import()
    if args.browser_mode == "on" and not browser_available:
        print(
            "Browser mode is ON but Playwright is not available: "
            f"{browser_import_error}",
            file=sys.stderr,
        )
        print(
            "Install with `pip install playwright` and "
            "`python -m playwright install chromium`.",
            file=sys.stderr,
        )
        return 2
    browser_enabled = should_run_browser(args.browser_mode, browser_available)

    urls = args.url or list(DEFAULT_URLS)
    config = CheckerConfig(
        urls=urls,
        timeout=args.timeout,
        tcp_timeout=args.tcp_timeout,
        concurrency=max(1, args.concurrency),
        min_success=max(1, args.min_success),
        verify_tls=not args.insecure,
        user_agent=args.user_agent,
        ip_url=args.ip_url,
        check_ip=not args.no_ip_check,
        browser_mode=args.browser_mode,
        browser_timeout=args.browser_timeout,
        browser_workers=max(1, args.browser_workers),
        browser_headless=not args.browser_headful,
        max_body_kb=max(1, args.max_body_kb),
        browser_only_web_ok=not args.browser_on_all,
    )

    max_body_bytes = config.max_body_kb * 1024
    direct_ip = None
    if config.check_ip:
        direct_ip = await fetch_direct_ip(
            ip_url=config.ip_url,
            timeout_seconds=config.timeout,
            verify_tls=config.verify_tls,
            user_agent=config.user_agent,
            max_bytes=max_body_bytes,
        )

    http_results = await check_http_batch(parsed_proxies, config, direct_ip)
    result_by_raw = {result.raw_input: result for result in http_results}

    if browser_enabled:
        if config.browser_only_web_ok:
            browser_targets = [
                proxy for proxy in parsed_proxies if result_by_raw[proxy.raw].http_ok
            ]
        else:
            browser_targets = parsed_proxies

        if browser_targets:
            await run_browser_batch(browser_targets, result_by_raw, config)
        for result in http_results:
            if result.browser_ok is None:
                result.browser_ok = False
    elif args.browser_mode == "auto" and not browser_available and not args.quiet:
        print(
            "Playwright not available, browser check skipped "
            f"(details: {browser_import_error}).",
            file=sys.stderr,
        )

    finalize_working_flag(http_results, browser_enabled=browser_enabled)

    working_count = sum(1 for result in http_results if result.working)
    if not args.quiet:
        print_detailed(http_results)
    print_summary(
        total_input=len(raw_proxy_lines),
        total_valid=len(parsed_proxies),
        total_working=working_count,
        parse_errors=parse_errors,
        browser_enabled=browser_enabled,
        direct_ip=direct_ip,
    )

    report = {
        "meta": {
            "total_input": len(raw_proxy_lines),
            "total_valid": len(parsed_proxies),
            "total_working": working_count,
            "browser_enabled": browser_enabled,
            "direct_ip": direct_ip,
            "checked_urls": config.urls,
        },
        "invalid_entries": parse_errors,
        "results": [result.to_dict() for result in http_results],
    }

    if args.json_out:
        write_json(args.json_out, report)
    if args.csv_out:
        write_csv(args.csv_out, http_results)
    if args.working_out:
        write_working(args.working_out, http_results)

    return 0 if working_count > 0 else 1


def main() -> int:
    args = parse_args()
    try:
        return asyncio.run(async_main(args))
    except KeyboardInterrupt:
        print("\nInterrupted.", file=sys.stderr)
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
