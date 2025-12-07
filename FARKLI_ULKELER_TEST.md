# 🌍 FARKLI ÜLKELER İÇİN TEST REHBERİ

## 🎯 DURUM
- **Sen:** Türkiye 🇹🇷
- **Arkadaşın:** Amerika 🇺🇸
- **Sorun:** Aynı WiFi'de değilsiniz, localhost çalışmaz

## 🚀 ÇÖZÜM SEÇENEKLERİ

### ⚡ SEÇENEK 1: NGROK (Hızlı Test - 5 Dakika)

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
Her iki cihazda:
```powershell
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

**Not:** Ngrok ücretsiz planında URL'ler her restart'ta değişir. Her seferinde `env.json`'ı güncellemen gerekir.

---

### ☁️ SEÇENEK 2: PRODUCTION DEPLOYMENT (Kalıcı Çözüm)

Backend servislerini cloud'a deploy et (Railway, Heroku, AWS, vb.)

#### Railway (Önerilen - Kolay ve Hızlı)

**1. Railway Hesabı Oluştur:**
- https://railway.app/ adresinden kayıt ol
- GitHub ile bağla

**2. Backend Servislerini Deploy Et:**

**STT Servisi:**
```bash
# Railway CLI kur
npm i -g @railway/cli

# Login
railway login

# Proje oluştur
railway init

# Deploy
railway up
```

**3. Environment Variables Ekle:**
Railway dashboard'da:
- `OPENAI_API_KEY`
- `DEEPGRAM_API_KEY`
- `PORT` (her servis için: 8000, 8001, 8002, 3000)

**4. Public URL'leri Al:**
Her servis için Railway bir public URL verir:
- STT: `https://stt-service.railway.app`
- Translation: `https://translation-service.railway.app`
- TTS: `https://tts-service.railway.app`
- Signaling: `https://signaling-service.railway.app`

**5. env.json Güncelle:**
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

### 🖥️ SEÇENEK 3: VPS (Virtual Private Server)

Kendi sunucunu kiralayabilirsin (DigitalOcean, Linode, AWS EC2, vb.)

**Avantajlar:**
- Tam kontrol
- Kalıcı URL
- Daha ucuz (uzun vadede)

**Dezavantajlar:**
- Kurulum daha karmaşık
- Sunucu yönetimi gerekli

---

## 🎯 HANGİSİNİ SEÇMELİ?

### Test İçin (Hemen):
✅ **Ngrok** - 5 dakikada hazır, ücretsiz

### Production İçin (Kalıcı):
✅ **Railway** - Kolay, hızlı, ücretsiz tier var
✅ **Heroku** - Popüler, kolay
✅ **AWS/GCP** - Daha profesyonel, daha karmaşık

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

5. **Test Et:**
   - Her iki cihazda da uygulamayı çalıştır
   - Video call başlat
   - Translation test et

---

## ⚠️ ÖNEMLİ NOTLAR

### Ngrok Sınırlamaları:
- **Ücretsiz plan:** URL'ler her restart'ta değişir
- **Rate limiting:** Çok fazla istek olursa sınırlanabilir
- **Timeout:** Uzun süre kullanılmazsa kapanabilir

### Production Deployment:
- **Kalıcı URL:** Her zaman aynı
- **Daha stabil:** Rate limiting yok
- **Scalable:** Daha fazla kullanıcı destekler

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
# 6. Flutter çalıştır
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

---

## 📞 YARDIM

**Ngrok sorunları:**
- URL'ler değişti mi? → `env.json`'ı güncelle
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

