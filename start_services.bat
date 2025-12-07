@echo off
echo ========================================
echo Starting VoiceLink Backend Services
echo ========================================
echo.

echo [1/4] Starting STT Service (Port 8000)...
start "STT Service" cmd /k "cd backend-stt && venv\bin\python.exe main.py"
timeout /t 2 /nobreak >nul

echo [2/4] Starting Translation Service (Port 8001)...
start "Translation Service" cmd /k "cd backend-translation && venv\bin\python.exe main.py"
timeout /t 2 /nobreak >nul

echo [3/4] Starting TTS Service (Port 8002)...
start "TTS Service" cmd /k "cd backend-tts && venv\bin\python.exe main.py"
timeout /t 2 /nobreak >nul

echo [4/4] Starting Signaling Server (Port 3000)...
start "Signaling Server" cmd /k "cd backend && npm start"
timeout /t 2 /nobreak >nul

echo.
echo ========================================
echo All services starting...
echo ========================================
echo.
echo Services will open in separate windows.
echo Wait 10 seconds for services to start, then test.
echo.
pause



