# 🚀 Railway Deployment Rehberi

Bu rehber, Callalo projesinin tüm backend servislerini Railway'e deploy etmek için adım adım talimatlar içerir.

## 📋 İçindekiler

1. [Railway Hesabı Oluşturma](#1-railway-hesabı-oluşturma)
2. [Proje Oluşturma](#2-proje-oluşturma)
3. [Servisleri Deploy Etme](#3-servisleri-deploy-etme)
4. [Environment Variables](#4-environment-variables)
5. [Public URL'leri Alma](#5-public-urlleri-alma)
6. [Flutter App'i Güncelleme](#6-flutter-appi-güncelleme)
7. [Test Etme](#7-test-etme)

---

## 1. Railway Hesabı Oluşturma

1. **Railway'e git:** https://railway.app
2. **"Start a New Project"** butonuna tıkla
3. **GitHub ile giriş yap** (önerilen) veya email ile kayıt ol
4. **Ücretsiz plan** ile başla ($5 kredi/ay)

---

## 2. Proje Oluşturma

1. Railway dashboard'da **"New Project"** butonuna tıkla
2. **"Deploy from GitHub repo"** seçeneğini seç
3. GitHub repo'nu bağla (eğer repo yoksa, önce GitHub'a push et)
4. Projeye bir isim ver: `callalo-backend`

---

## 3. Servisleri Deploy Etme

Railway'de **4 ayrı servis** oluşturacağız:

### 3.1. STT Servisi (Port 8000)

1. Railway projesinde **"New Service"** → **"GitHub Repo"** seç
2. **"Configure Service"** → **"Root Directory"** → `backend-stt` yaz
3. **"Deploy"** butonuna tıkla
4. Servis adını **"stt-service"** olarak değiştir

### 3.2. Translation Servisi (Port 8001)

1. **"New Service"** → **"GitHub Repo"** seç
2. **"Root Directory"** → `backend-translation` yaz
3. **"Deploy"** butonuna tıkla
4. Servis adını **"translation-service"** olarak değiştir

### 3.3. TTS Servisi (Port 8002)

1. **"New Service"** → **"GitHub Repo"** seç
2. **"Root Directory"** → `backend-tts` yaz
3. **"Deploy"** butonuna tıkla
4. Servis adını **"tts-service"** olarak değiştir

### 3.4. Signaling Servisi (Port 3000)

1. **"New Service"** → **"GitHub Repo"** seç
2. **"Root Directory"** → `backend` yaz
3. **"Deploy"** butonuna tıkla
4. Servis adını **"signaling-service"** olarak değiştir

---

## 4. Environment Variables

Her servis için gerekli environment variables'ları ekle:

### 4.1. STT Servisi

Railway dashboard'da **stt-service** → **"Variables"** sekmesine git:

```
OPENAI_API_KEY=your-openai-api-key-here
DEEPGRAM_API_KEY=your-deepgram-api-key-here (optional)
```

### 4.2. Translation Servisi

**translation-service** → **"Variables"**:

```
OPENAI_API_KEY=your-openai-api-key-here
```

### 4.3. TTS Servisi

**tts-service** → **"Variables"**:

```
OPENAI_API_KEY=your-openai-api-key-here
```

### 4.4. Signaling Servisi

**signaling-service** için environment variable gerekmez (Node.js servisi).

---

## 5. Public URL'leri Alma

Her servis deploy edildikten sonra:

1. Railway dashboard'da servise tıkla
2. **"Settings"** sekmesine git
3. **"Generate Domain"** butonuna tıkla
4. Public URL'i kopyala (örn: `stt-service-production.up.railway.app`)

**Örnek URL'ler:**
- STT: `https://stt-service-production.up.railway.app`
- Translation: `https://translation-service-production.up.railway.app`
- TTS: `https://tts-service-production.up.railway.app`
- Signaling: `https://signaling-service-production.up.railway.app`

**⚠️ ÖNEMLİ:** Railway URL'leri `https://` ile başlar, ama WebSocket için `wss://` kullanmalısın!

---

## 6. Flutter App'i Güncelleme

`env.json` dosyasını güncelle:

```json
{
  "STT_SERVER_URL": "wss://stt-service-production.up.railway.app",
  "TRANSLATION_SERVER_URL": "wss://translation-service-production.up.railway.app",
  "TTS_SERVER_URL": "wss://tts-service-production.up.railway.app",
  "SIGNALING_SERVER_URL": "https://signaling-service-production.up.railway.app"
}
```

**Not:** 
- HTTP servisleri için `https://` kullan
- WebSocket servisleri için `wss://` kullan (güvenli WebSocket)

---

## 7. Test Etme

### 7.1. Servisleri Test Et

Her servis için health check endpoint'lerini test et:

```bash
# STT Servisi
curl https://stt-service-production.up.railway.app/health

# Translation Servisi
curl https://translation-service-production.up.railway.app/health

# TTS Servisi
curl https://tts-service-production.up.railway.app/health

# Signaling Servisi
curl https://signaling-service-production.up.railway.app/health
```

### 7.2. Flutter App'i Test Et

1. Flutter app'i çalıştır
2. Video call başlat
3. Translation'ı test et
4. Farklı şehirlerde test et (arkadaşınla)

---

## 🔧 Sorun Giderme

### Servis Başlamıyor

1. **Logs kontrol et:** Railway dashboard → Servis → **"Logs"** sekmesi
2. **Environment variables kontrol et:** Tüm API key'ler doğru mu?
3. **Build logs kontrol et:** Dependencies yüklendi mi?

### WebSocket Bağlantı Hatası

1. **URL'leri kontrol et:** `wss://` kullandığından emin ol
2. **CORS ayarları:** Railway'de CORS otomatik ayarlanır
3. **Firewall:** Railway servisleri internet üzerinden erişilebilir

### Port Hatası

Railway otomatik olarak `PORT` environment variable'ını set eder. Kodunda `os.getenv("PORT")` kullandığından emin ol.

---

## 💰 Maliyet

- **Ücretsiz Plan:** $5 kredi/ay
- **Her servis:** ~$0.01-0.02/saat (idle)
- **Aktif kullanım:** ~$0.05-0.10/saat
- **Tahmini aylık maliyet:** $5-10 (düşük trafik için)

---

## ✅ Tamamlandı!

Artık tüm backend servislerin Railway'de çalışıyor ve internet üzerinden erişilebilir! 🎉

Arkadaşınla farklı şehirlerde test edebilirsin!

---

## 📞 Destek

Sorun yaşarsan:
1. Railway dashboard → **"Logs"** sekmesini kontrol et
2. Railway docs: https://docs.railway.app
3. Railway Discord: https://discord.gg/railway

