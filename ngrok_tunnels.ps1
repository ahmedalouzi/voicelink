# Ngrok Tunnels Başlatma Scripti
# Bu script 4 ayrı terminal açıp her birinde ngrok tunnel başlatır

Write-Host "`n🚀 NGROK TUNNELS BAŞLATILIYOR...`n" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════`n" -ForegroundColor Cyan

$projectPath = "C:\Users\ahmad alı\Desktop\voicelink"

# Terminal 1 - STT Servisi (Port 8000)
Write-Host "[1/4] STT Servisi için ngrok başlatılıyor..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$projectPath'; Write-Host 'STT Servisi - Ngrok Tunnel (Port 8000)' -ForegroundColor Green; Write-Host 'URL burada görünecek...' -ForegroundColor Yellow; .\ngrok http 8000" -WindowStyle Normal
Start-Sleep -Seconds 2

# Terminal 2 - Translation Servisi (Port 8001)
Write-Host "[2/4] Translation Servisi için ngrok başlatılıyor..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$projectPath'; Write-Host 'Translation Servisi - Ngrok Tunnel (Port 8001)' -ForegroundColor Green; Write-Host 'URL burada görünecek...' -ForegroundColor Yellow; .\ngrok http 8001" -WindowStyle Normal
Start-Sleep -Seconds 2

# Terminal 3 - TTS Servisi (Port 8002)
Write-Host "[3/4] TTS Servisi için ngrok başlatılıyor..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$projectPath'; Write-Host 'TTS Servisi - Ngrok Tunnel (Port 8002)' -ForegroundColor Green; Write-Host 'URL burada görünecek...' -ForegroundColor Yellow; .\ngrok http 8002" -WindowStyle Normal
Start-Sleep -Seconds 2

# Terminal 4 - Signaling Server (Port 3000)
Write-Host "[4/4] Signaling Server için ngrok başlatılıyor..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$projectPath'; Write-Host 'Signaling Server - Ngrok Tunnel (Port 3000)' -ForegroundColor Green; Write-Host 'URL burada görünecek...' -ForegroundColor Yellow; .\ngrok http 3000" -WindowStyle Normal

Write-Host "`n✅ 4 NGROK TUNNEL BAŞLATILDI!`n" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════════════════════`n" -ForegroundColor Cyan
Write-Host "📋 ŞİMDİ YAPMAN GEREKENLER:`n" -ForegroundColor Yellow
Write-Host "1. Açılan 4 terminal penceresinde ngrok URL'lerini gör" -ForegroundColor White
Write-Host "2. Her terminalde 'Forwarding' satırında URL var (örn: https://abc123.ngrok.io)" -ForegroundColor White
Write-Host "3. Bu 4 URL'yi not et:" -ForegroundColor White
Write-Host "   • STT URL (Port 8000)" -ForegroundColor Gray
Write-Host "   • Translation URL (Port 8001)" -ForegroundColor Gray
Write-Host "   • TTS URL (Port 8002)" -ForegroundColor Gray
Write-Host "   • Signaling URL (Port 3000)`n" -ForegroundColor Gray
Write-Host "4. URL'leri aldıktan sonra haber ver, env.json'ı güncelleyelim!`n" -ForegroundColor Cyan

