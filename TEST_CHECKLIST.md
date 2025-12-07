# ✅ Test Checklist - VoiceLink

## 🚀 Hızlı Test (5 dakika)

- [ ] Backend servisleri çalışıyor (4 terminal)
- [ ] Flutter uygulaması çalışıyor
- [ ] Video call bağlantısı kuruldu
- [ ] STT transcription görünüyor
- [ ] Translation metni görünüyor
- [ ] TTS audio çalıyor (local'de)

**Sonuç:** ✅ Başarılı / ❌ Başarısız

---

## 📊 Detaylı Test (30 dakika)

### Backend Servisleri
- [ ] STT Servisi (Port 8000) - Health check: `http://localhost:8000/health`
- [ ] Translation Servisi (Port 8001) - Health check: `http://localhost:8001/health`
- [ ] TTS Servisi (Port 8002) - Health check: `http://localhost:8002/health`
- [ ] Signaling Server (Port 3000) - Health check: `http://localhost:3000`

### Video Call
- [ ] Room ID oluşturma
- [ ] Room ID paylaşma
- [ ] Video call bağlantısı
- [ ] Video görüntü kalitesi
- [ ] Ses kalitesi
- [ ] Mute/Unmute
- [ ] Camera switch

### STT (Speech-to-Text)
- [ ] Mikrofon izni
- [ ] Audio capture
- [ ] Transcription görünüyor
- [ ] Latency: ~600-900ms
- [ ] Farklı diller (English, Spanish, French)

### Translation
- [ ] Dil ayarları kaydediliyor
- [ ] Çeviri doğru
- [ ] Latency: ~150-250ms
- [ ] Farklı dil kombinasyonları

### TTS (Text-to-Speech)
- [ ] TTS audio oluşturuluyor
- [ ] TTS audio çalıyor (local)
- [ ] Latency: ~350-450ms
- [ ] Farklı diller

### End-to-End Pipeline
- [ ] STT → Translation → TTS pipeline
- [ ] Toplam latency: ~1.5 saniye ⚡
- [ ] UI'da metinler görünüyor
- [ ] TTS audio çalıyor

### Hata Yönetimi
- [ ] Backend servisi kapanırsa (reconnect)
- [ ] Network kesilirse (reconnect)
- [ ] API key geçersizse (hata mesajı)
- [ ] Mikrofon izni verilmezse (hata mesajı)

---

## 🎯 Başarı Kriterleri

**Minimum:**
- ✅ Video call çalışıyor
- ✅ STT çalışıyor
- ✅ Translation çalışıyor
- ✅ TTS çalışıyor

**Hedef:**
- ✅ Toplam latency: ~1.5 saniye ⚡
- ✅ Tüm dil kombinasyonları çalışıyor
- ✅ Hata durumları handle ediliyor

---

**Test tamamlandı!** 🎉



