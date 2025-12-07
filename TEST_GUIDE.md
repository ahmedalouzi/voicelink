# 🧪 Test Kılavuzu - VoiceLink

## ✅ Test Öncesi Kontrol Listesi

### 1. Backend Servisleri
- [ ] STT Servisi çalışıyor (Port 8000)
- [ ] Translation Servisi çalışıyor (Port 8001)
- [ ] TTS Servisi çalışıyor (Port 8002)
- [ ] Signaling Server çalışıyor (Port 3000)

### 2. API Key'ler
- [ ] Deepgram API key eklendi (`backend-stt/.env`)
- [ ] OpenAI API key eklendi (tüm servislere)
- [ ] `.env` dosyaları doğru yerde

### 3. Flutter Uygulaması
- [ ] `flutter pub get` çalıştırıldı
- [ ] `env.json` dosyası güncel
- [ ] Uygulama derleniyor

---

## 🚀 Test Senaryoları

### Senaryo 1: Temel Video Call Testi

**Amaç:** Video call bağlantısının çalıştığını doğrulamak

**Adımlar:**
1. İki cihazda uygulamayı açın
2. Home Dashboard → "Start Video Call"
3. Room ID oluşturun
4. Room ID'yi karşı tarafa gönderin
5. Karşı taraf aynı Room ID ile bağlansın
6. Video call başlatın

**Beklenen Sonuç:**
- ✅ Video call bağlantısı kurulur
- ✅ Her iki tarafta video görünür
- ✅ Ses çalışır

---

### Senaryo 2: STT (Speech-to-Text) Testi

**Amaç:** Konuşmanın metne çevrildiğini doğrulamak

**Adımlar:**
1. Video call başlatın
2. Bir kişi İngilizce konuşsun (örn: "Hello, how are you?")
3. UI'da transcription'ı kontrol edin

**Beklenen Sonuç:**
- ✅ Konuşma metne çevrilir
- ✅ UI'da transcription görünür
- ✅ Latency: ~600-900ms (Deepgram ile)

**Kontrol:**
- Console'da "Transcription: ..." logları görünmeli
- Video overlay'de metin görünmeli

---

### Senaryo 3: Translation Testi

**Amaç:** Metnin çevrildiğini doğrulamak

**Adımlar:**
1. Video call başlatın
2. Language Settings'den dil ayarlarını yapın:
   - Source Language: English
   - Target Language: Spanish
3. Bir kişi İngilizce konuşsun (örn: "Hello, how are you?")
4. UI'da çeviriyi kontrol edin

**Beklenen Sonuç:**
- ✅ Metin çevrilir (örn: "Hola, ¿cómo estás?")
- ✅ UI'da çeviri görünür
- ✅ Latency: ~150-250ms

**Kontrol:**
- Console'da "Translation: ... -> ..." logları görünmeli
- Video overlay'de çeviri metni görünmeli

---

### Senaryo 4: TTS (Text-to-Speech) Testi

**Amaç:** Çevrilmiş metnin sese çevrildiğini doğrulamak

**Adımlar:**
1. Video call başlatın
2. Language Settings'den dil ayarlarını yapın
3. Bir kişi İngilizce konuşsun
4. TTS audio'nun çalıp çalışmadığını kontrol edin

**Beklenen Sonuç:**
- ✅ Çevrilmiş metin sese çevrilir
- ✅ TTS audio local'de çalır
- ✅ Latency: ~350-450ms

**Kontrol:**
- Console'da "TTS audio playing ..." logları görünmeli
- Ses çalmalı (local'de)

---

### Senaryo 5: End-to-End Pipeline Testi

**Amaç:** Tüm pipeline'ın çalıştığını doğrulamak

**Adımlar:**
1. Video call başlatın
2. Language Settings:
   - Source: English
   - Target: Spanish
3. Bir kişi İngilizce konuşsun: "Hello, my name is John"
4. Tüm adımları gözlemleyin

**Beklenen Sonuç:**
- ✅ STT: "Hello, my name is John" (İngilizce metin)
- ✅ Translation: "Hola, mi nombre es John" (İspanyolca metin)
- ✅ TTS: İspanyolca ses çalar
- ✅ **Toplam Latency: ~1.5 saniye** ⚡

**Kontrol:**
- Console'da tüm adımların logları görünmeli
- UI'da hem orijinal hem çeviri metni görünmeli
- TTS audio çalmalı

---

### Senaryo 6: Latency Ölçümü

**Amaç:** Latency'nin 1.5 saniye hedefinde olduğunu doğrulamak

**Adımlar:**
1. Video call başlatın
2. Bir kişi konuşmaya başlasın
3. Zamanlayıcı ile ölçün:
   - Konuşma başlangıcı
   - TTS audio başlangıcı

**Beklenen Sonuç:**
- ✅ Latency: ~1.2-1.8 saniye
- ✅ Ortalama: ~1.5 saniye

**Not:** Network kalitesine bağlı olarak değişebilir

---

### Senaryo 7: Farklı Diller Testi

**Amaç:** Farklı dil kombinasyonlarının çalıştığını doğrulamak

**Test Edilecek Diller:**
- [ ] English → Spanish
- [ ] English → French
- [ ] English → German
- [ ] Spanish → English
- [ ] French → English

**Beklenen Sonuç:**
- ✅ Tüm dil kombinasyonları çalışır
- ✅ Çeviri kalitesi iyi

---

### Senaryo 8: Hata Senaryoları

**Amaç:** Hata durumlarının doğru yönetildiğini doğrulamak

**Test Edilecek Senaryolar:**
- [ ] Backend servisi kapanırsa (reconnect çalışmalı)
- [ ] Network kesilirse (reconnect çalışmalı)
- [ ] API key geçersizse (hata mesajı görünmeli)
- [ ] Mikrofon izni verilmezse (hata mesajı görünmeli)

**Beklenen Sonuç:**
- ✅ Hatalar graceful handle edilir
- ✅ Kullanıcıya anlamlı hata mesajları gösterilir
- ✅ Auto-reconnect çalışır

---

## 📊 Test Sonuçları

### Başarı Kriterleri

- ✅ Video call bağlantısı kurulur
- ✅ STT çalışır (latency: ~600-900ms)
- ✅ Translation çalışır (latency: ~150-250ms)
- ✅ TTS çalışır (latency: ~350-450ms)
- ✅ **Toplam latency: ~1.5 saniye** ⚡
- ✅ Farklı diller çalışır
- ✅ Hata durumları handle edilir

---

## 🔧 Sorun Giderme

### Video Call Bağlanmıyor
- Signaling server çalışıyor mu? (Port 3000)
- İki cihaz aynı Room ID'yi kullanıyor mu?
- Network bağlantısı var mı?

### STT Çalışmıyor
- STT servisi çalışıyor mu? (Port 8000)
- Deepgram API key doğru mu?
- Mikrofon izni verildi mi?

### Translation Çalışmıyor
- Translation servisi çalışıyor mu? (Port 8001)
- OpenAI API key doğru mu?
- Dil ayarları doğru mu?

### TTS Çalışmıyor
- TTS servisi çalışıyor mu? (Port 8002)
- OpenAI API key doğru mu?
- Audio player çalışıyor mu?

### Latency Çok Yüksek
- Deepgram kullanılıyor mu? (OpenAI Whisper daha yavaş)
- Network kalitesi nasıl? (WiFi vs 4G/5G)
- Buffer size 0.3s mi? (kontrol edin)

---

## 📝 Test Raporu Şablonu

```
Test Tarihi: ___________
Test Eden: ___________
Cihaz: ___________

✅ Video Call: [ ] Başarılı [ ] Başarısız
✅ STT: [ ] Başarılı [ ] Başarısız (Latency: ___ms)
✅ Translation: [ ] Başarılı [ ] Başarısız (Latency: ___ms)
✅ TTS: [ ] Başarılı [ ] Başarısız (Latency: ___ms)
✅ Toplam Latency: ___ saniye
✅ Farklı Diller: [ ] Başarılı [ ] Başarısız
✅ Hata Yönetimi: [ ] Başarılı [ ] Başarısız

Notlar:
_________________________________
_________________________________
```

---

## 🎯 Sonuç

**Proje test için hazır!** 🚀

Tüm test senaryolarını çalıştırıp sonuçları kaydedin.



