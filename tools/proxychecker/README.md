# Advanced Proxy Checker (Python)

Asynchronous proxy checker for verifying whether proxy addresses:

1. accept TCP connections,
2. work on real websites over HTTP/HTTPS,
3. (optionally) work in a real Chromium browser via Playwright.

## Features

- Concurrent checks for large proxy lists
- Supports `http`, `https`, `socks4`, `socks5`, `socks5h`
- Tests multiple target URLs
- Optional IP rotation validation (`direct IP` vs `proxy IP`)
- Optional browser-level validation (`auto / on / off`)
- Outputs: terminal summary + JSON + CSV + working proxy export

## Install

Core dependency:

```bash
pip install httpx[socks]
```

Optional browser validation:

```bash
pip install playwright
python -m playwright install chromium
```

## Usage

### 1) Check a single proxy

```bash
python tools/proxychecker/proxy_checker.py \
  --proxy socks5://127.0.0.1:1080 \
  --url https://example.com \
  --url https://httpbin.org/get
```

### 2) Check proxies from file

```bash
python tools/proxychecker/proxy_checker.py \
  --file proxies.txt \
  --concurrency 200 \
  --timeout 10 \
  --tcp-timeout 3
```

`proxies.txt` format (one per line):

```text
1.2.3.4:8080
http://5.6.7.8:3128
socks5://user:pass@9.10.11.12:1080
```

### 3) Force browser validation

```bash
python tools/proxychecker/proxy_checker.py \
  --file proxies.txt \
  --browser-mode on \
  --browser-workers 4
```

Browser mode values:

- `auto` (default): browser checks run only if Playwright is available
- `on`: browser checks are required (fails if Playwright missing)
- `off`: disable browser checks

## Useful options

- `--min-success 2` minimum successful site checks required
- `--no-ip-check` disable IP comparison check
- `--insecure` skip TLS certificate validation
- `--browser-on-all` run browser checks for all proxies (default: only HTTP-OK proxies)
- `--json-out report.json` save full nested report
- `--csv-out report.csv` save flat table
- `--working-out working.txt` save only working proxies

## Exit codes

- `0` at least one proxy is working
- `1` all checked proxies failed
- `2` usage/config/parsing error
