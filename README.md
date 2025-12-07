# 🎥 VoiceLink - Real-Time Video Call Translation

Azar benzeri video arama uygulaması + gerçek zamanlı tercümanlık özelliği.

## ✨ Özellikler

- ✅ **Video Call:** WebRTC ile peer-to-peer video/audio arama
- ✅ **Real-Time Translation:** STT → Translation → TTS pipeline
- ✅ **Low Latency:** ~2.3 saniye ortalama latency (Deepgram ile)
- ✅ **Multi-Language:** İngilizce, İspanyolca, Fransızca, Almanca, İtalyanca, Portekizce ve daha fazlası
- ✅ **Modern UI:** Flutter ile modern ve kullanıcı dostu arayüz

## 🚀 Hızlı Başlangıç

### 1. Backend Servisleri

```bash
# STT Servisi (Port 8000)
cd backend-stt
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python main.py

# Translation Servisi (Port 8001)
cd backend-translation
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python main.py

# TTS Servisi (Port 8002)
cd backend-tts
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python main.py

# Signaling Server (Port 3000)
cd backend
npm install
npm start
```

### 2. Flutter Uygulaması

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

## 🔑 API Key'ler

API key'ler `.env` dosyalarına eklenmiş durumda:

- **Deepgram API Key:** `backend-stt/.env`
- **OpenAI API Key:** Tüm servislere eklendi

## 📊 Latency

**Pipeline:** STT → Translation → TTS → Remote

- **En İyi:** ~1.6 saniye
- **Ortalama:** ~2.3 saniye
- **En Kötü:** ~3.0 saniye

**Not:** Deepgram kullanmak önemli! OpenAI Whisper kullanırsanız latency 2x artar.

## 🏗️ Proje Yapısı

```
voicelink/
├── lib/
│   ├── presentation/          # UI ekranları
│   ├── services/              # STT, Translation, TTS servisleri
│   └── core/                  # Config, theme, routes
├── backend-stt/              # STT servisi (Python FastAPI)
├── backend-translation/      # Translation servisi (Python FastAPI)
├── backend-tts/              # TTS servisi (Python FastAPI)
├── backend/                  # Signaling server (Node.js)
└── env.json                  # Server URL'leri
```

## 📝 Kullanım

1. **Room Oluştur:** Home Dashboard'dan "Start Video Call" butonuna tıklayın
2. **Room ID Paylaş:** Oluşturulan Room ID'yi karşı tarafa gönderin
3. **Bağlan:** Karşı taraf aynı Room ID ile bağlanır
4. **Konuş:** Bir kişi konuşur, diğeri çeviriyi görür ve duyar

## 🔧 Teknik Detaylar

### STT (Speech-to-Text)
- **Deepgram Nova-2:** ~800ms latency (önerilen)
- **OpenAI Whisper:** ~2-3s latency (fallback)
- **Buffer:** 0.5 saniye (optimize edilmiş)

### Translation
- **OpenAI GPT-4o-mini:** Hızlı ve maliyet-etkin
- **Latency:** ~250-600ms

### TTS (Text-to-Speech)
- **OpenAI TTS:** tts-1 model
- **Speed:** 1.1x (optimize edilmiş)
- **Latency:** ~350-700ms

## 📚 Dokümantasyon

- `PROJECT_COMPLETION_STATUS.md` - Proje durumu
- `LATENCY_CALCULATION.md` - Latency hesaplamaları
- `API_KEYS_GUIDE.md` - API key kurulumu

## ⚠️ Bilinen Sorunlar

1. **Android Gradle Hatası:** Flutter SDK path'inde Türkçe karakter sorunu
   - **Çözüm:** Flutter SDK'yı Türkçe karakter içermeyen bir path'e taşıyın

2. **TTS Audio Remote Transmission:** Native audio mixing gerekiyor
   - **Durum:** Yapı hazır, gelecekte native code ile implement edilebilir
   - **Geçici:** TTS audio local'de çalıyor, remote kullanıcı orijinal sesi duyuyor

## 🎯 Durum

**Proje %95 tamamlandı!** ✅

- ✅ Core pipeline çalışıyor
- ✅ API key'ler eklendi
- ✅ Video call çalışıyor
- ✅ Real-time çeviri gösterimi

## 📄 Lisans

Bu proje özel bir projedir.

---

**Hazır! Test edebilirsiniz.** 🚀
