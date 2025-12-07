# 🔑 API Key'ler Verildikten Sonra Yapılacaklar

## 📋 Hızlı Checklist

### ✅ Adım 1: Environment Variables (30 dakika)

#### 1.1. Backend STT Servisi
```bash
cd backend-stt
# .env dosyası oluştur
cat > .env << EOF
DEEPGRAM_API_KEY=your-deepgram-api-key-here
OPENAI_API_KEY=your-openai-api-key-here
STT_PROVIDER=deepgram
EOF
```

#### 1.2. Backend Translation Servisi
```bash
cd backend-translation
# .env dosyası oluştur
cat > .env << EOF
OPENAI_API_KEY=your-openai-api-key-here
EOF
```

#### 1.3. Backend TTS Servisi
```bash
cd backend-tts
# .env dosyası oluştur
cat > .env << EOF
ELEVENLABS_API_KEY=your-elevenlabs-api-key-here
TTS_PROVIDER=elevenlabs
# VEYA OpenAI TTS kullanıyorsanız:
# OPENAI_API_KEY=your-openai-api-key-here
# TTS_PROVIDER=openai
EOF
```

### ✅ Adım 2: Servisleri Test Et (1 saat)

#### 2.1. STT Servisi
```bash
cd backend-stt
python main.py
# Health check: http://localhost:8000/health
```

#### 2.2. Translation Servisi
```bash
cd backend-translation
python main.py
# Health check: http://localhost:8001/health
```

#### 2.3. TTS Servisi
```bash
cd backend-tts
python main.py
# Health check: http://localhost:8002/health
```

#### 2.4. Signaling Servisi
```bash
cd backend
npm start
# Health check: http://localhost:3000/health
```

### ✅ Adım 3: Flutter'da Test Et (1 saat)

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

---

## 🎯 Sonraki Adımlar (Yüksek Öncelik)

### 1. TTS Audio Playback (3 gün)
- Audio decode ve playback
- WebRTC stream'e mix etme

### 2. Language Settings (2 gün)
- User preferences entegrasyonu
- Dinamik dil ayarları

### 3. Server URL Config (1 gün)
- env.json'dan URL'leri oku
- Production/Development ayarları

---

## 📊 Durum

**API Key'ler verildikten sonra:**
- ✅ Core pipeline çalışır (STT → Translation → TTS)
- ⏳ TTS audio playback eklenmeli
- ⏳ Language settings entegre edilmeli
- ⏳ Error handling iyileştirilmeli

**Minimum çalışır durum:** 7 gün
**Production ready:** 21 gün

---

## 💡 İpuçları

1. **Önce test et:** Her servisi ayrı ayrı test et
2. **Sonra entegre et:** Flutter'da test et
3. **Sonra iyileştir:** TTS playback ve language settings

---

Detaylı bilgi için: `REMAINING_TASKS.md`









