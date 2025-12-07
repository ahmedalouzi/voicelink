# 🧪 VoiceLink Test Senaryosu

## ✅ Backend Servisler Durumu
- ✅ STT Service (Port 8000) - Çalışıyor
- ✅ Translation Service (Port 8001) - Çalışıyor  
- ✅ TTS Service (Port 8002) - Çalışıyor
- ✅ Signaling Server (Port 3000) - Çalışıyor

## 📱 Test Senaryoları

### Test 1: Uygulama Başlatma
1. ✅ Flutter uygulaması Windows'ta başlatıldı
2. ✅ Login ekranı görünüyor olmalı
3. ✅ Backend servisler çalışıyor

### Test 2: Video Arama Başlatma
1. Login yapın (veya test kullanıcısı ile giriş)
2. Home Dashboard'a gidin
3. "Start Video Call" butonuna tıklayın
4. Room Selection ekranında:
   - Yeni bir Room ID oluşturun VEYA
   - Mevcut bir Room ID'ye katılın
5. Video Call Interface açılmalı

### Test 3: İki Cihaz ile Test (Gerçek Test)
**Cihaz 1 (Caller):**
1. Room ID oluştur: `test-room-123`
2. User ID: `user1`
3. "Start Call" butonuna tıkla
4. Kamera ve mikrofon izinleri ver
5. Bekle (ikinci kullanıcı katılana kadar)

**Cihaz 2 (Receiver):**
1. Aynı Room ID'ye katıl: `test-room-123`
2. User ID: `user2`
3. "Join Call" butonuna tıkla
4. Kamera ve mikrofon izinleri ver

**Beklenen Sonuç:**
- ✅ İki cihaz arasında video bağlantısı kurulmalı
- ✅ Her iki tarafta da local ve remote video görünmeli

### Test 4: Çeviri Pipeline Testi
**Cihaz 1:**
1. Language Settings'ten:
   - Speak Language: `English (en)`
   - Translate To: `Spanish (es)`
2. Mikrofona konuş: "Hello, how are you?"
3. Beklenen:
   - ✅ STT: "Hello, how are you?" (ekranda görünmeli)
   - ✅ Translation: "Hola, ¿cómo estás?" (ekranda görünmeli)
   - ✅ TTS: İspanyolca ses çalmalı (~1.5-1.6 saniye gecikme)

**Cihaz 2:**
1. Language Settings'ten:
   - Speak Language: `Spanish (es)`
   - Translate To: `English (en)`
2. Mikrofona konuş: "Hola, ¿cómo estás?"
3. Beklenen:
   - ✅ STT: "Hola, ¿cómo estás?" (ekranda görünmeli)
   - ✅ Translation: "Hello, how are you?" (ekranda görünmeli)
   - ✅ TTS: İngilizce ses çalmalı (~1.5-1.6 saniye gecikme)

### Test 5: Latency Testi
1. Bir cihazda konuşma başlat
2. Konuşmanın başlangıcından çevrilmiş sesin çalmasına kadar geçen süreyi ölç
3. **Hedef:** 1.5-1.6 saniye
4. **Bileşenler:**
   - STT (Deepgram): ~600ms
   - Translation (OpenAI): ~400ms
   - TTS (OpenAI): ~500ms
   - **Toplam:** ~1.5 saniye

### Test 6: Hata Yönetimi
1. Backend servislerden birini durdur (örn: TTS)
2. Uygulama hata mesajı göstermeli
3. Servisi tekrar başlat
4. Uygulama otomatik olarak yeniden bağlanmalı

## 🔍 Debug Bilgileri

### Log Kontrolü
Flutter uygulamasında debug console'da şunları kontrol edin:
- `STT service connected`
- `Translation service connected`
- `TTS service connected`
- `Signaling service connected`
- `Transcription: [metin]`
- `Translation: [çevrilmiş metin]`
- `TTS audio generated: [bytes] bytes`

### Backend Log Kontrolü
Her servisin PowerShell penceresinde:
- **STT Service:** `Transcription received: [metin]`
- **Translation Service:** `Translation: [kaynak] -> [hedef]`
- **TTS Service:** `TTS audio generated: [bytes] bytes`
- **Signaling Server:** `User joined room: [roomId]`

## ⚠️ Bilinen Sorunlar
1. **Android Gradle Hatası:** Flutter SDK path'inde Türkçe karakter var (`ı` → `Ä±`). Çözüm: Flutter SDK'yı İngilizce karakterli bir path'e taşıyın.
2. **TTS Remote Transmission:** TTS sesi şu anda sadece lokal çalıyor. Remote peer'a göndermek için native audio mixing gerekiyor (opsiyonel).

## ✅ Başarı Kriterleri
- [x] Tüm backend servisler çalışıyor
- [ ] İki cihaz arasında video bağlantısı kuruluyor
- [ ] STT çalışıyor (konuşma → metin)
- [ ] Translation çalışıyor (metin → çevrilmiş metin)
- [ ] TTS çalışıyor (metin → ses)
- [ ] Latency ~1.5-1.6 saniye
- [ ] Hata yönetimi çalışıyor

## 🚀 Hızlı Test Komutları

```powershell
# Backend servisleri test et
.\test_services.ps1

# Flutter uygulamasını başlat
flutter run -d windows

# Flutter analyze
flutter analyze

# Backend servislerini başlat
.\start_all_services.ps1
```



