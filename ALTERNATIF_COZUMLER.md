# 🔧 NGROK ALTERNATİF ÇÖZÜMLER

## ❌ SORUN
Ngrok'un ücretsiz planında aynı endpoint URL'si kullanılamıyor. Sadece 1 tunnel çalışıyor.

---

## ✅ ÇÖZÜM SEÇENEKLERİ

### 1. 🚀 PRODUCTION DEPLOYMENT (En İyi Çözüm - Önerilen)

**Railway ile Hızlı Deploy (15-20 dakika):**

#### Adım 1: Railway Hesabı
1. https://railway.app/ adresine git
2. GitHub ile kayıt ol
3. New Project → Add Service

#### Adım 2: Her Servisi Deploy Et

**STT Servisi:**
```bash
# Railway dashboard'da:
1. New Service → GitHub Repo
2. backend-stt klasörünü seç
3. Environment Variables ekle:
   - OPENAI_API_KEY=your-key
   - DEEPGRAM_API_KEY=your-key
   - PORT=8000
4. Deploy et
5. Public URL'i al: https://stt-service.railway.app
```

**Aynı adımları diğer servisler için tekrarla:**
- Translation: Port 8001
- TTS: Port 8002
- Signaling: Port 3000

#### Adım 3: env.json Güncelle
```json
{
  "STT_SERVER_URL": "wss://stt-service.railway.app",
  "TRANSLATION_SERVER_URL": "wss://translation-service.railway.app",
  "TTS_SERVER_URL": "wss://tts-service.railway.app",
  "SIGNALING_SERVER_URL": "https://signaling-service.railway.app"
}
```

**Avantajlar:**
- ✅ Kalıcı URL'ler
- ✅ Tüm servisler çalışır
- ✅ Ücretsiz tier var
- ✅ Kolay deploy

---

### 2. 🌐 ALTERNATİF TUNNEL SERVİSLERİ

#### A. LocalTunnel (Ücretsiz, Kolay)

**Kurulum:**
```bash
npm install -g localtunnel
```

**Kullanım:**
```bash
# Terminal 1 - STT
lt --port 8000

# Terminal 2 - Translation
lt --port 8001

# Terminal 3 - TTS
lt --port 8002

# Terminal 4 - Signaling
lt --port 3000
```

**Avantajlar:**
- ✅ Ücretsiz
- ✅ Aynı anda birden fazla tunnel
- ✅ Kolay kullanım

**Dezavantajlar:**
- ⚠️ URL'ler her restart'ta değişir
- ⚠️ Bazen yavaş olabilir

---

#### B. Cloudflare Tunnel (Ücretsiz, Güvenilir)

**Kurulum:**
```bash
# Cloudflare hesabı gerekli
# https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/install-and-setup/
```

**Avantajlar:**
- ✅ Ücretsiz
- ✅ Güvenilir
- ✅ Hızlı

**Dezavantajlar:**
- ⚠️ Kurulum biraz karmaşık

---

### 3. 💻 VPS KULLANIMI (Kendi Sunucun)

**DigitalOcean / Linode / AWS EC2:**
- VPS kiralayın ($5-10/ay)
- Tüm servisleri deploy edin
- Kalıcı URL'ler alın

**Avantajlar:**
- ✅ Tam kontrol
- ✅ Kalıcı URL
- ✅ Daha ucuz (uzun vadede)

**Dezavantajlar:**
- ⚠️ Sunucu yönetimi gerekli
- ⚠️ Kurulum karmaşık

---

### 4. 🔄 NGROK PAID PLAN

**Ngrok Pro ($8/ay):**
- Aynı anda birden fazla tunnel
- Kalıcı URL'ler
- Daha fazla özellik

**Avantajlar:**
- ✅ Kolay kullanım
- ✅ Ngrok zaten kurulu

**Dezavantajlar:**
- ⚠️ Ücretli

---

## 🎯 ÖNERİLEN ÇÖZÜM

### Hızlı Test İçin:
✅ **LocalTunnel** - 5 dakikada hazır, ücretsiz

### Production İçin:
✅ **Railway** - Kolay, hızlı, ücretsiz tier var

---

## 🚀 HIZLI BAŞLANGIÇ (LocalTunnel)

```bash
# 1. LocalTunnel kur
npm install -g localtunnel

# 2. Her servis için tunnel aç
# Terminal 1
lt --port 8000

# Terminal 2
lt --port 8001

# Terminal 3
lt --port 8002

# Terminal 4
lt --port 3000

# 3. URL'leri al ve env.json'a ekle
```

---

## 📋 KARŞILAŞTIRMA

| Çözüm | Hız | Maliyet | Kalıcılık | Zorluk |
|-------|-----|---------|-----------|--------|
| Railway | ⭐⭐⭐⭐ | Ücretsiz | ✅ | ⭐⭐ |
| LocalTunnel | ⭐⭐⭐⭐⭐ | Ücretsiz | ❌ | ⭐ |
| Cloudflare | ⭐⭐⭐⭐ | Ücretsiz | ✅ | ⭐⭐⭐ |
| VPS | ⭐⭐⭐ | $5-10/ay | ✅ | ⭐⭐⭐⭐ |
| Ngrok Paid | ⭐⭐⭐⭐⭐ | $8/ay | ✅ | ⭐ |

---

## 💡 TAVSİYE

**Şimdilik:** LocalTunnel kullan (5 dakika)
**Sonra:** Railway'e deploy et (kalıcı çözüm)

