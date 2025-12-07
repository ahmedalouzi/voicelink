# VoiceLink Backend Services Test Script
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Testing Backend Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$services = @(
    @{Name="STT Service"; Port=8000},
    @{Name="Translation Service"; Port=8001},
    @{Name="TTS Service"; Port=8002},
    @{Name="Signaling Server"; Port=3000}
)

$results = @()

foreach ($service in $services) {
    Write-Host "Testing $($service.Name) (Port $($service.Port))..." -ForegroundColor Yellow
    
    try {
        $connection = Test-NetConnection -ComputerName localhost -Port $service.Port -InformationLevel Quiet -WarningAction SilentlyContinue -ErrorAction SilentlyContinue
        
        if ($connection) {
            Write-Host "  OK $($service.Name): Running" -ForegroundColor Green
            $results += @{Name=$service.Name; Status="OK"}
        } else {
            Write-Host "  FAIL $($service.Name): Not running" -ForegroundColor Red
            $results += @{Name=$service.Name; Status="FAIL"}
        }
    } catch {
        Write-Host "  FAIL $($service.Name): Not running" -ForegroundColor Red
        $results += @{Name=$service.Name; Status="FAIL"}
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$running = ($results | Where-Object { $_.Status -eq "OK" }).Count
$total = $results.Count

Write-Host "Services Running: $running/$total" -ForegroundColor $(if ($running -eq $total) { "Green" } else { "Yellow" })

foreach ($result in $results) {
    Write-Host "  $($result.Status) $($result.Name)"
}

Write-Host ""

if ($running -eq $total) {
    Write-Host "All services are running!" -ForegroundColor Green
    Write-Host "Ready for Flutter app testing!" -ForegroundColor Green
} elseif ($running -gt 0) {
    Write-Host "$($total - $running) service(s) not running" -ForegroundColor Yellow
    Write-Host "Start missing services to continue testing" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "To start services, run: .\start_services.bat" -ForegroundColor Cyan
} else {
    Write-Host "No services are running" -ForegroundColor Red
    Write-Host "Start all backend services first" -ForegroundColor Red
    Write-Host ""
    Write-Host "To start services, run: .\start_services.bat" -ForegroundColor Cyan
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
