# Start all VoiceLink backend services
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Starting VoiceLink Backend Services" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Install packages if needed
Write-Host "[1/4] Starting STT Service (Port 8000)..." -ForegroundColor Yellow
cd backend-stt
if (-not (Test-Path venv)) { python -m venv venv }
$pythonPath = ".\venv\Scripts\python.exe"
if (-not (Test-Path $pythonPath)) { $pythonPath = "python" }
Write-Host "  Starting STT Service..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'C:\Users\ahmad alı\Desktop\voicelink\backend-stt'; if (Test-Path '.\venv\Scripts\python.exe') { .\venv\Scripts\python.exe main.py } else { python main.py }" -WindowStyle Normal
Start-Sleep -Seconds 3

Write-Host "[2/4] Starting Translation Service (Port 8001)..." -ForegroundColor Yellow
cd ..\backend-translation
if (-not (Test-Path venv)) { python -m venv venv }
Write-Host "  Starting Translation Service..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'C:\Users\ahmad alı\Desktop\voicelink\backend-translation'; if (Test-Path '.\venv\Scripts\python.exe') { .\venv\Scripts\python.exe main.py } else { python main.py }" -WindowStyle Normal
Start-Sleep -Seconds 3

Write-Host "[3/4] Starting TTS Service (Port 8002)..." -ForegroundColor Yellow
cd ..\backend-tts
if (-not (Test-Path venv)) { python -m venv venv }
Write-Host "  Starting TTS Service..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'C:\Users\ahmad alı\Desktop\voicelink\backend-tts'; if (Test-Path '.\venv\Scripts\python.exe') { .\venv\Scripts\python.exe main.py } else { python main.py }" -WindowStyle Normal
Start-Sleep -Seconds 3

Write-Host "[4/4] Starting Signaling Server (Port 3000)..." -ForegroundColor Yellow
cd ..\backend
if (-not (Test-Path node_modules)) { npm install --silent 2>&1 | Out-Null }
Write-Host "  Starting Signaling Server..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd 'C:\Users\ahmad alı\Desktop\voicelink\backend'; npm start" -WindowStyle Normal

cd ..

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Waiting 15 seconds for services to start..." -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Start-Sleep -Seconds 15

Write-Host ""
Write-Host "Testing services..." -ForegroundColor Yellow
.\test_services.ps1

Write-Host ""
Write-Host "Services started in separate windows." -ForegroundColor Green
Write-Host "Check the windows for any errors." -ForegroundColor Yellow
Write-Host ""



