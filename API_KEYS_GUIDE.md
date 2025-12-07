# 🔑 API Key'ler Nereye Eklenecek?

## 📋 Hızlı Rehber

### 1. Backend STT Servisi (`backend-stt/`)

**Dosya:** `backend-stt/.env` (oluştur)

```bash
# .env.example dosyasını kopyala
cd backend-stt
cp .env.example .env

# .env dosyasını düzenle ve API key'leri ekle:
```

**İçerik:**
```env
# TODO: API KEY EKLE - Deepgram (800ms latency için önerilir)
DEEPGRAM_API_KEY=your-deepgram-api-key-here

# TODO: API KEY EKLE - OpenAI (Fallback)
OPENAI_API_KEY=your-openai-api-key-here

# Provider seçimi
STT_PROVIDER=deepgram
```

**Nereden alınır:**
- Deepgram: https://console.deepgram.com/
- OpenAI: https://platform.openai.com/api-keys

---

### 2. Backend Translation Servisi (`backend-translation/`)

**Dosya:** `backend-translation/.env` (oluştur)

```bash
cd backend-translation
cp .env.example .env
```

**İçerik:**
```env
# TODO: API KEY EKLE - OpenAI Translation için
OPENAI_API_KEY=your-openai-api-key-here
```

**Nereden alınır:**
- OpenAI: https://platform.openai.com/api-keys

---

### 3. Backend TTS Servisi (`backend-tts/`)

**Dosya:** `backend-tts/.env` (oluştur)

```bash
cd backend-tts
cp .env.example .env
```

**İçerik (ElevenLabs - Önerilen):**
```env
# TODO: API KEY EKLE - ElevenLabs (daha iyi kalite)
ELEVENLABS_API_KEY=your-elevenlabs-api-key-here
TTS_PROVIDER=elevenlabs
```

**VEYA (OpenAI TTS - Cost-effective):**
```env
# TODO: API KEY EKLE - OpenAI TTS
OPENAI_API_KEY=your-openai-api-key-here
TTS_PROVIDER=openai
```

**Nereden alınır:**
- ElevenLabs: https://elevenlabs.io/app/settings/api-keys
- OpenAI: https://platform.openai.com/api-keys

---

### 4. Flutter App (`env.json`)

**Dosya:** `env.json` (zaten var, sadece güncelle)

```json
{
  "// TODO: API KEY'LER EKLE": "Aşağıdaki değerleri gerçek API key'lerinizle değiştirin",
  "OPENAI_API_KEY": "your-openai-api-key-here",
  
  "// Server URL'leri": "Gerçek cihazlar için localhost yerine IP adresi kullanın",
  "STT_SERVER_URL": "ws://localhost:8000",
  "TRANSLATION_SERVER_URL": "ws://localhost:8001",
  "TTS_SERVER_URL": "ws://localhost:8002",
  "SIGNALING_SERVER_URL": "http://localhost:3000"
}
```

**Not:** Flutter'da API key'ler genelde backend'de kullanılır, ama gerekirse buraya da eklenebilir.

---

## 📝 Yapılacaklar Checklist

### Backend Servisleri:
- [ ] `backend-stt/.env` oluştur ve API key'leri ekle
- [ ] `backend-translation/.env` oluştur ve API key'i ekle
- [ ] `backend-tts/.env` oluştur ve API key'i ekle

### Flutter:
- [ ] `env.json` dosyasını güncelle (server URL'leri)

---

## 🔍 Kodda İşaretlenmiş Yerler

### Backend STT (`backend-stt/main.py`):
```python
# TODO: API KEY EKLE - .env dosyasına OPENAI_API_KEY ekle
openai_client = openai.OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# TODO: API KEY EKLE - .env dosyasına DEEPGRAM_API_KEY ekle (800ms latency için önerilir)
deepgram_api_key = os.getenv("DEEPGRAM_API_KEY")
```

### Backend Translation (`backend-translation/main.py`):
```python
# TODO: API KEY EKLE - .env dosyasına OPENAI_API_KEY ekle
openai_client = openai.OpenAI(api_key=os.getenv("OPENAI_API_KEY"))
```

### Backend TTS (`backend-tts/main.py`):
```python
# TODO: API KEY EKLE - .env dosyasına OPENAI_API_KEY ekle (TTS için)
openai_client = openai.OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

# TODO: API KEY EKLE - .env dosyasına ELEVENLABS_API_KEY ekle (daha iyi kalite için önerilir)
ELEVENLABS_API_KEY = os.getenv("ELEVENLABS_API_KEY")
```

---

## 🚀 Hızlı Kurulum

### Adım 1: .env Dosyalarını Oluştur

```bash
# STT
cd backend-stt
cp .env.example .env
# .env dosyasını düzenle

# Translation
cd ../backend-translation
cp .env.example .env
# .env dosyasını düzenle

# TTS
cd ../backend-tts
cp .env.example .env
# .env dosyasını düzenle
```

### Adım 2: API Key'leri Ekle

Her `.env` dosyasına ilgili API key'leri ekle.

### Adım 3: Test Et

```bash
# Her servisi ayrı ayrı test et
cd backend-stt && python main.py
cd ../backend-translation && python main.py
cd ../backend-tts && python main.py
```

---

## ⚠️ Önemli Notlar

1. **.env dosyaları git'e eklenmemeli** (zaten .gitignore'da)
2. **.env.example dosyaları template olarak kullanılır**
3. **Gerçek cihazlarda localhost yerine IP adresi kullan**
4. **Production'da environment variables kullan**

---

## 📚 API Key Kaynakları

- **Deepgram:** https://console.deepgram.com/
- **OpenAI:** https://platform.openai.com/api-keys
- **ElevenLabs:** https://elevenlabs.io/app/settings/api-keys

---

**Hazır! API key'leri ekledikten sonra test edebilirsiniz.** 🚀









