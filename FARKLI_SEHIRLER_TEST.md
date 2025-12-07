# 🏙️ FARKLI ŞEHİRLER İÇİN TEST REHBERİ

## 🎯 DURUM
- **Sen:** Türkiye - Bir şehir 🇹🇷
- **Arkadaşın:** Türkiye - Başka şehir 🇹🇷
- **Sorun:** Aynı WiFi'de değilsiniz, localhost çalışmaz

## 🚀 ÇÖZÜM SEÇENEKLERİ

### ⚡ SEÇENEK 1: NGROK (Hızlı Test - 5 Dakika) - ÖNERİLEN

**Ngrok** ile backend servislerini internet üzerinden erişilebilir yapabilirsiniz.

#### Adım 1: Ngrok Kurulumu
1. https://ngrok.com/ adresinden kayıt ol (ücretsiz)
2. Ngrok'u indir ve kur
3. Auth token'ı al ve yapılandır:
   ```bash
   ngrok config add-authtoken YOUR_AUTH_TOKEN
   ```

#### Adım 2: Backend Servislerini Başlat
```powershell
.\start_all_services.ps1
```

#### Adım 3: Ngrok Tunnels Oluştur
**4 ayrı terminal aç ve her birinde:**

**Terminal 1 - STT Servisi:**
```bash
ngrok http 8000
# Public URL: https://abc123.ngrok.io
```

**Terminal 2 - Translation Servisi:**
```bash
ngrok http 8001
# Public URL: https://def456.ngrok.io
```

**Terminal 3 - TTS Servisi:**
```bash
ngrok http 8002
# Public URL: https://ghi789.ngrok.io
```

**Terminal 4 - Signaling Server:**
```bash
ngrok http 3000
# Public URL: https://jkl012.ngrok.io
```

#### Adım 4: env.json Güncelle
Her iki cihazda da `env.json` dosyasını güncelle:

```json
{
  "STT_SERVER_URL": "wss://abc123.ngrok.io",
  "TRANSLATION_SERVER_URL": "wss://def456.ngrok.io",
  "TTS_SERVER_URL": "wss://ghi789.ngrok.io",
  "SIGNALING_SERVER_URL": "https://jkl012.ngrok.io"
}
```

**Önemli:** 
- `ws://` yerine `wss://` kullan (ngrok HTTPS kullanır)
- `http://` yerine `https://` kullan

#### Adım 5: Flutter Uygulamasını Çalıştır
**Sen (Cihaz 1):**
```powershell
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

**Arkadaşın (Cihaz 2):**
```powershell
# Aynı env.json dosyasını kullan (ngrok URL'leri ile)
flutter run -d chrome --web-port=8081 --dart-define-from-file=env.json
```

**Not:** Ngrok ücretsiz planında URL'ler her restart'ta değişir. Her seferinde `env.json`'ı güncellemen gerekir.

---

### 🖥️ SEÇENEK 2: PORT FORWARDING (Eğer Public IP Varsa)

Eğer birinin internet bağlantısında **public IP** varsa ve **router'da port forwarding** yapabiliyorsanız:

#### Adım 1: Public IP Bul
```powershell
# Windows'ta
curl ifconfig.me

# veya
ipconfig
# Router'ın WAN IP'sini kontrol et
```

#### Adım 2: Router'da Port Forwarding Yap
Router ayarlarına gir ve şu portları forward et:
- 8000 → STT Servisi
- 8001 → Translation Servisi
- 8002 → TTS Servisi
- 3000 → Signaling Server

#### Adım 3: Firewall Ayarları
Windows Firewall'da bu portları aç:
```powershell
# PowerShell (Admin olarak)
New-NetFirewallRule -DisplayName "STT Service" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "Translation Service" -Direction Inbound -LocalPort 8001 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "TTS Service" -Direction Inbound -LocalPort 8002 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "Signaling Server" -Direction Inbound -LocalPort 3000 -Protocol TCP -Action Allow
```

#### Adım 4: env.json Güncelle
```json
{
  "STT_SERVER_URL": "ws://YOUR_PUBLIC_IP:8000",
  "TRANSLATION_SERVER_URL": "ws://YOUR_PUBLIC_IP:8001",
  "TTS_SERVER_URL": "ws://YOUR_PUBLIC_IP:8002",
  "SIGNALING_SERVER_URL": "http://YOUR_PUBLIC_IP:3000"
}
```

**Not:** Bu yöntem daha karmaşık ve güvenlik riski olabilir. Ngrok daha güvenli ve kolay.

---

### ☁️ SEÇENEK 3: PRODUCTION DEPLOYMENT (Kalıcı Çözüm)

Backend servislerini cloud'a deploy et (Railway, Heroku, AWS, vb.)

#### Railway (Önerilen - Kolay ve Hızlı)

**1. Railway Hesabı Oluştur:**
- https://railway.app/ adresinden kayıt ol
- GitHub ile bağla

**2. Backend Servislerini Deploy Et:**

Her servis için:
- Railway dashboard'da "New Project" → "Add Service"
- GitHub repo'yu bağla veya Dockerfile kullan
- Environment Variables ekle
- Deploy et
- Public URL'i al

**3. env.json Güncelle:**
```json
{
  "STT_SERVER_URL": "wss://stt-service.railway.app",
  "TRANSLATION_SERVER_URL": "wss://translation-service.railway.app",
  "TTS_SERVER_URL": "wss://tts-service.railway.app",
  "SIGNALING_SERVER_URL": "https://signaling-service.railway.app"
}
```

**Detaylı rehber:** `PRODUCTION_DEPLOYMENT.md` dosyasına bak

---

## 🎯 HANGİSİNİ SEÇMELİ?

### Test İçin (Hemen):
✅ **Ngrok** - 5 dakikada hazır, ücretsiz, güvenli

### Kalıcı Çözüm İçin:
✅ **Railway** - Kolay, hızlı, ücretsiz tier var
✅ **Heroku** - Popüler, kolay
✅ **Port Forwarding** - Eğer public IP varsa (daha karmaşık)

---

## 📋 NGROK İLE HIZLI TEST (Önerilen)

### Adım Adım:

1. **Ngrok Kur:**
   - https://ngrok.com/ kayıt ol
   - İndir ve kur
   - Auth token ekle

2. **Backend Başlat:**
   ```powershell
   .\start_all_services.ps1
   ```

3. **4 Ngrok Tunnel Aç:**
   - Her servis için ayrı terminal
   - Public URL'leri not et

4. **env.json Güncelle:**
   - Ngrok URL'lerini ekle
   - `ws://` → `wss://` (WebSocket için)
   - `http://` → `https://` (HTTP için)

5. **env.json'ı Paylaş:**
   - Güncellenmiş `env.json` dosyasını arkadaşına gönder
   - (Email, WhatsApp, vs.)

6. **Test Et:**
   - Her iki cihazda da uygulamayı çalıştır
   - Video call başlat
   - Translation test et

---

## ⚠️ ÖNEMLİ NOTLAR

### Ngrok Sınırlamaları:
- **Ücretsiz plan:** URL'ler her restart'ta değişir
- **Rate limiting:** Çok fazla istek olursa sınırlanabilir
- **Timeout:** Uzun süre kullanılmazsa kapanabilir

### Çözüm:
- Her restart'ta `env.json`'ı güncelle ve paylaş
- Veya production deployment yap (kalıcı URL)

---

## 🚀 HIZLI BAŞLANGIÇ (Ngrok)

```powershell
# 1. Ngrok kur (https://ngrok.com/)
# 2. Auth token ekle
ngrok config add-authtoken YOUR_TOKEN

# 3. Backend servisleri başlat
.\start_all_services.ps1

# 4. 4 ayrı terminal aç ve ngrok başlat:
# Terminal 1: ngrok http 8000
# Terminal 2: ngrok http 8001
# Terminal 3: ngrok http 8002
# Terminal 4: ngrok http 3000

# 5. env.json güncelle (ngrok URL'leri ile)
# 6. env.json'ı arkadaşına gönder
# 7. Her iki cihazda da Flutter çalıştır
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

---

## 📞 YARDIM

**Ngrok sorunları:**
- URL'ler değişti mi? → `env.json`'ı güncelle ve paylaş
- Bağlantı hatası? → Ngrok tunnel'ları kontrol et
- Timeout? → Ngrok'u yeniden başlat

**Production deployment:**
- `PRODUCTION_DEPLOYMENT.md` dosyasına bak
- Railway/Heroku dokümantasyonuna bak

---

## ✅ SONUÇ

**Hızlı test için:** Ngrok (5 dakika)
**Kalıcı çözüm için:** Railway/Heroku deployment

**Başarılar! 🚀**

