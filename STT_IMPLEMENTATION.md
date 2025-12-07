# STT (Speech-to-Text) Implementation Guide

## ✅ Tamamlanan İşler

### 1. Python FastAPI STT Servisi
- ✅ `backend-stt/main.py` - FastAPI servisi
- ✅ WebSocket endpoint (`/ws/stt/{user_id}`)
- ✅ OpenAI Whisper API entegrasyonu
- ✅ Audio buffer yönetimi
- ✅ Real-time transcription

### 2. Flutter STT Servisi
- ✅ `lib/services/stt_service.dart` - WebSocket client
- ✅ Audio chunk gönderme
- ✅ Transcription callback'leri
- ✅ Buffer yönetimi

### 3. Audio Capture Servisi
- ✅ `lib/services/audio_capture_service.dart` - Microphone capture
- ✅ Record paketi entegrasyonu
- ✅ 16kHz, 16-bit, mono PCM format

### 4. Video Call Interface Entegrasyonu
- ✅ STT servisi başlatma
- ✅ Audio capture başlatma
- ✅ Transcription UI güncellemesi
- ✅ Real-time text gösterimi

## 🚀 Kurulum

### Backend STT Servisi

1. **Backend klasörüne git:**
   ```bash
   cd backend-stt
   ```

2. **Virtual environment oluştur (önerilen):**
   ```bash
   python -m venv venv
   source venv/bin/activate  # Windows: venv\Scripts\activate
   ```

3. **Paketleri yükle:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Environment variables:**
   ```bash
   cp .env.example .env
   # .env dosyasını düzenle ve OPENAI_API_KEY ekle
   ```

5. **Server'ı başlat:**
   ```bash
   python main.py
   # veya
   uvicorn main:app --reload --host 0.0.0.0 --port 8000
   ```

### Flutter App

1. **Paketleri yükle:**
   ```bash
   flutter pub get
   ```

2. **STT servis URL'ini güncelle:**
   - `lib/presentation/video_call_interface/video_call_interface.dart`
   - `ws://localhost:8000` (emulator için)
   - `ws://YOUR_IP:8000` (gerçek cihaz için)

## 📊 Nasıl Çalışıyor?

### 1. Audio Capture
- Microphone'dan audio capture edilir
- 16kHz, 16-bit, mono PCM formatında
- Chunk'lar halinde STT servisine gönderilir

### 2. STT Processing
- Audio chunk'lar buffer'da birikir
- ~2 saniyelik audio biriktiğinde transcription yapılır
- OpenAI Whisper API kullanılır

### 3. Transcription Result
- Transcription text Flutter'a gönderilir
- Video overlay'de gösterilir
- Sonraki adım: Translation servisine gönderilecek

## 🔧 Yapılandırma

### Audio Format
- **Sample Rate:** 16kHz
- **Bit Depth:** 16-bit
- **Channels:** Mono
- **Format:** PCM

### Buffer Size
- **Max Buffer:** ~2 saniye audio
- **Chunk Size:** Değişken (audio capture'a bağlı)

### Language Support
- OpenAI Whisper 99 dil destekler
- Language hint opsiyonel ama önerilir
- Default: 'en' (English)

## 🧪 Test Etme

### 1. STT Servisini Başlat
```bash
cd backend-stt
python main.py
```

### 2. Flutter Uygulamasını Çalıştır
```bash
flutter run --dart-define-from-file=env.json
```

### 3. Video Call Başlat
- Room oluştur veya katıl
- Microphone izinlerini ver
- Konuşmaya başla
- Transcription'lar görünecek

## 📝 Sonraki Adımlar

1. ⏳ **Translation Servisi** - STT çıktısını çevir
2. ⏳ **TTS Servisi** - Çevrilmiş metni sese çevir
3. ⏳ **End-to-End Pipeline** - STT → Translation → TTS

## 🐛 Bilinen Sorunlar

1. **Audio Format:** Record paketi tüm formatları desteklemeyebilir
   - Çözüm: Audio conversion gerekebilir

2. **Latency:** Whisper API latency'si ~2-3 saniye olabilir
   - Çözüm: Streaming transcription kullanılabilir (gelecek)

3. **Network:** WebSocket bağlantısı kopabilir
   - Çözüm: Reconnection logic eklenmeli

## 💡 İyileştirme Önerileri

1. **Streaming Transcription:** Daha düşük latency için
2. **Local STT:** Cihazda çalışan STT (daha hızlı)
3. **Audio Quality:** Daha iyi audio preprocessing
4. **Error Recovery:** Network hatalarına karşı dayanıklılık

## 📚 Kaynaklar

- [OpenAI Whisper API](https://platform.openai.com/docs/guides/speech-to-text)
- [FastAPI WebSockets](https://fastapi.tiangolo.com/advanced/websockets/)
- [Flutter Record Package](https://pub.dev/packages/record)









