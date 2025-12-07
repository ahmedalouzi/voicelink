# 📋 API Key'ler Verildikten Sonra Kalan İşler

## ✅ Tamamlanan (Core Features)
- ✅ Tüm backend servisleri
- ✅ Flutter entegrasyonları
- ✅ End-to-End Pipeline
- ✅ UI/UX

---

## ⏳ Kalan İşler (API Key'ler Verildikten Sonra)

### 🔴 1. Environment Variables Yapılandırması (1 Gün)

**Yapılacaklar:**
- [ ] `backend-stt/.env` dosyası oluştur ve API key'leri ekle
- [ ] `backend-translation/.env` dosyası oluştur ve API key'leri ekle
- [ ] `backend-tts/.env` dosyası oluştur ve API key'leri ekle
- [ ] `env.json` dosyasını güncelle (Flutter için)
- [ ] Server URL'lerini production'a göre ayarla

**Dosyalar:**
```
backend-stt/.env
DEEPGRAM_API_KEY=your-key
OPENAI_API_KEY=your-key
STT_PROVIDER=deepgram

backend-translation/.env
OPENAI_API_KEY=your-key

backend-tts/.env
ELEVENLABS_API_KEY=your-key (veya)
OPENAI_API_KEY=your-key
TTS_PROVIDER=elevenlabs (veya openai)
```

---

### 🔴 2. TTS Audio Playback Entegrasyonu (3 Gün)

**Durum:** TTS audio oluşturuluyor ama oynatılmıyor

**Yapılacaklar:**
- [ ] TTS audio'yu decode et (MP3 → PCM)
- [ ] Audio player entegrasyonu
- [ ] WebRTC audio stream'e mix etme
- [ ] Remote kullanıcıya gönderme
- [ ] Local playback (opsiyonel)

**Gerekli Paketler:**
```yaml
# pubspec.yaml
audioplayers: ^5.2.1
just_audio: ^0.9.36
```

**Zorluk:** Orta-Yüksek

---

### 🔴 3. Language Settings Entegrasyonu (2 Gün)

**Durum:** Dil ayarları hardcoded

**Yapılacaklar:**
- [ ] User preferences'tan dil ayarlarını al
- [ ] Language settings ekranını entegre et
- [ ] Source/Target language dinamik yap
- [ ] Dil değişikliğinde pipeline'ı güncelle

**Mevcut:**
- `lib/presentation/language_settings/` ekranı var
- Ama Video Call Interface'de kullanılmıyor

**Yapılacak:**
```dart
// Video Call Interface'de
final userPrefs = await getUserPreferences();
_sourceLanguage = userPrefs.sourceLanguage;
_targetLanguage = userPrefs.targetLanguage;
```

---

### 🟡 4. Error Handling ve Recovery (2 Gün)

**Yapılacaklar:**
- [ ] Network hatalarına karşı retry mekanizması
- [ ] Servis bağlantı kopmalarında otomatik reconnect
- [ ] API hatalarında kullanıcıya bilgi ver
- [ ] Fallback mekanizmaları (STT → Translation → TTS)
- [ ] Error logging

**Örnek:**
```dart
// Retry logic
int retryCount = 0;
while (retryCount < 3) {
  try {
    await _translationService.translate(...);
    break;
  } catch (e) {
    retryCount++;
    await Future.delayed(Duration(seconds: retryCount));
  }
}
```

---

### 🟡 5. Server URL Yapılandırması (1 Gün)

**Durum:** URL'ler hardcoded (localhost)

**Yapılacaklar:**
- [ ] `env.json` dosyasına server URL'leri ekle
- [ ] Production/Development environment ayarları
- [ ] Gerçek cihazlar için IP adresi yapılandırması

**env.json örneği:**
```json
{
  "SUPABASE_URL": "...",
  "STT_SERVER_URL": "ws://localhost:8000",
  "TRANSLATION_SERVER_URL": "ws://localhost:8001",
  "TTS_SERVER_URL": "ws://localhost:8002",
  "SIGNALING_SERVER_URL": "http://localhost:3000"
}
```

---

### 🟡 6. Testing ve Debugging (3 Gün)

**Yapılacaklar:**
- [ ] İki cihazla end-to-end test
- [ ] Pipeline latency ölçümü
- [ ] Error senaryolarını test et
- [ ] Performance profiling
- [ ] Memory leak kontrolü

**Test Senaryoları:**
- [ ] STT → Translation → TTS pipeline test
- [ ] Network kesintisi testi
- [ ] API hata testi
- [ ] Latency testi
- [ ] Memory testi

---

### 🟢 7. UI/UX İyileştirmeleri (2 Gün)

**Yapılacaklar:**
- [ ] Loading state'leri iyileştir
- [ ] Error mesajları kullanıcı dostu hale getir
- [ ] Translation overlay animasyonları
- [ ] TTS playback indicator
- [ ] Language switch UI

---

### 🟢 8. Production Hazırlığı (3 Gün)

**Yapılacaklar:**
- [ ] Production server URL'leri
- [ ] SSL/TLS yapılandırması
- [ ] CORS ayarları (production)
- [ ] Environment variables güvenliği
- [ ] Logging ve monitoring
- [ ] Rate limiting

---

### 🟢 9. TURN Server Yapılandırması (Opsiyonel - 2 Gün)

**Durum:** Farklı ağlardaki cihazlar için gerekli

**Yapılacaklar:**
- [ ] TURN server kurulumu (Coturn veya Twilio)
- [ ] WebRTC ICE configuration
- [ ] NAT traversal testi

---

### 🟢 10. Alpha Test Hazırlığı (2 Gün)

**Yapılacaklar:**
- [ ] Crash reporting (Sentry/Firebase)
- [ ] Analytics entegrasyonu
- [ ] User feedback sistemi
- [ ] Beta test planı

---

## 📊 Öncelik Sırası

### 🔴 Yüksek Öncelik (Çalışması için gerekli):
1. **Environment Variables** (1 gün) - İlk yapılmalı
2. **TTS Audio Playback** (3 gün) - Core özellik
3. **Language Settings** (2 gün) - Kullanılabilirlik
4. **Server URL Config** (1 gün) - Gerçek cihazlar için

### 🟡 Orta Öncelik (Stabilite için):
5. **Error Handling** (2 gün)
6. **Testing** (3 gün)

### 🟢 Düşük Öncelik (Nice to have):
7. **UI/UX İyileştirmeleri** (2 gün)
8. **Production Hazırlığı** (3 gün)
9. **TURN Server** (2 gün - opsiyonel)
10. **Alpha Test** (2 gün)

---

## ⏱️ Toplam Süre

**Yüksek Öncelik:** 7 gün
**Orta Öncelik:** 5 gün
**Düşük Öncelik:** 9 gün

**Toplam:** ~21 gün (sadece yüksek öncelik: 7 gün)

---

## 🚀 Hızlı Başlangıç (API Key'ler Verildikten Sonra)

### Adım 1: Environment Variables (30 dakika)
```bash
# backend-stt/.env
DEEPGRAM_API_KEY=your-key
OPENAI_API_KEY=your-key
STT_PROVIDER=deepgram

# backend-translation/.env
OPENAI_API_KEY=your-key

# backend-tts/.env
ELEVENLABS_API_KEY=your-key
TTS_PROVIDER=elevenlabs
```

### Adım 2: Servisleri Test Et (1 saat)
```bash
# Her servisi ayrı ayrı test et
cd backend-stt && python main.py
# Health check: http://localhost:8000/health
```

### Adım 3: Flutter'da Test Et (1 saat)
```bash
flutter run
# Video call başlat ve test et
```

---

## 💡 Öneriler

1. **Önce Environment Variables:** API key'leri ekle, servisleri test et
2. **Sonra TTS Playback:** Audio oynatma en önemli eksik
3. **Language Settings:** Kullanıcı deneyimi için önemli
4. **Error Handling:** Production için kritik

---

## 🎯 Sonuç

API key'ler verildikten sonra:
- ✅ **Core pipeline çalışır** (STT → Translation → TTS)
- ⏳ **TTS audio playback** eklenmeli
- ⏳ **Language settings** entegre edilmeli
- ⏳ **Error handling** iyileştirilmeli
- ⏳ **Testing** yapılmalı

**Minimum çalışır durum için:** 7 gün
**Production ready için:** 21 gün









