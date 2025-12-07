# 🧪 VoiceLink - Test Kılavuzu

## 🚀 Hızlı Başlangıç

### 1. Backend Servisler (Zaten Çalışıyor ✅)
Tüm servisler çalışıyor:
- ✅ STT Service (Port 8000)
- ✅ Translation Service (Port 8001)
- ✅ TTS Service (Port 8002)
- ✅ Signaling Server (Port 3000)

### 2. Flutter Uygulaması
Uygulama Windows'ta başlatılıyor...

---

## 📱 İki Kişi ile Test Etme

### Adım 1: İlk Kullanıcı (Sen)

1. **Uygulamayı Aç**
   - Login ekranı görünecek
   - Giriş yap veya test kullanıcısı oluştur

2. **Home Dashboard'a Git**
   - Ana ekranda "Start Video Call" butonuna tıkla

3. **Room Oluştur**
   - Room Selection ekranında:
     - "Create New Room" butonuna tıkla
     - Otomatik bir Room ID oluşturulacak (örn: `room-abc123`)
     - **Room ID'yi kopyala** (arkadaşına göndermek için)

4. **Video Call Başlat**
   - "Start Call" butonuna tıkla
   - Kamera ve mikrofon izinlerini ver
   - Bekle (ikinci kullanıcı katılana kadar)

5. **Dil Ayarlarını Yap**
   - Language Settings'e git
   - **Speak Language:** Kendi konuştuğun dil (örn: Türkçe)
   - **Translate To:** Arkadaşının anlayacağı dil (örn: İngilizce)

---

### Adım 2: İkinci Kullanıcı (Arkadaşın)

1. **Uygulamayı Aç**
   - Aynı şekilde login yap

2. **Home Dashboard'a Git**
   - "Start Video Call" butonuna tıkla

3. **Room'a Katıl**
   - Room Selection ekranında:
     - "Join Existing Room" butonuna tıkla
     - **Room ID'yi yapıştır** (senin gönderdiğin)
     - "Join Call" butonuna tıkla

4. **Video Call'a Katıl**
   - Kamera ve mikrofon izinlerini ver
   - Bağlantı kurulacak

5. **Dil Ayarlarını Yap**
   - Language Settings'e git
   - **Speak Language:** Kendi konuştuğu dil (örn: İngilizce)
   - **Translate To:** Senin anlayacağın dil (örn: Türkçe)

---

## 🎤 Test Senaryosu

### Senaryo 1: Basit Konuşma

**Sen (Türkçe):**
1. Mikrofona konuş: "Merhaba, nasılsın?"
2. **Beklenen:**
   - ✅ STT: "Merhaba, nasılsın?" (ekranda görünür)
   - ✅ Translation: "Hello, how are you?" (ekranda görünür)
   - ✅ TTS: İngilizce ses çalar (~1.5 saniye sonra)

**Arkadaşın (İngilizce):**
1. Mikrofona konuş: "Hello, how are you?"
2. **Beklenen:**
   - ✅ STT: "Hello, how are you?" (ekranda görünür)
   - ✅ Translation: "Merhaba, nasılsın?" (ekranda görünür)
   - ✅ TTS: Türkçe ses çalar (~1.5 saniye sonra)

---

### Senaryo 2: Uzun Konuşma

1. Birkaç cümle konuş
2. Çevirinin doğruluğunu kontrol et
3. Latency'yi ölç (konuşmanın başlangıcından çevrilmiş sesin çalmasına kadar)

**Hedef Latency:** ~1.5-1.6 saniye ⚡

---

## 🔍 Kontrol Edilecekler

### ✅ Video Call
- [ ] İki cihaz arasında video bağlantısı kuruldu mu?
- [ ] Her iki tarafta da local ve remote video görünüyor mu?
- [ ] Ses duyuluyor mu?

### ✅ STT (Speech-to-Text)
- [ ] Konuşma metne çevriliyor mu?
- [ ] Ekranda orijinal metin görünüyor mu?
- [ ] Doğruluk yeterli mi?

### ✅ Translation
- [ ] Metin çevriliyor mu?
- [ ] Ekranda çevrilmiş metin görünüyor mu?
- [ ] Çeviri doğru mu?

### ✅ TTS (Text-to-Speech)
- [ ] Çevrilmiş metin sese çevriliyor mu?
- [ ] Ses çalıyor mu? (local'de)
- [ ] Latency kabul edilebilir mi? (~1.5 saniye)

---

## 🐛 Sorun Giderme

### Video Bağlantısı Kurulmuyor
- ✅ Backend servislerin çalıştığını kontrol et: `.\test_services.ps1`
- ✅ Aynı Room ID kullanıldığından emin ol
- ✅ İnternet bağlantısını kontrol et

### STT Çalışmıyor
- ✅ Mikrofon izni verildi mi?
- ✅ STT servisi çalışıyor mu? (Port 8000)
- ✅ Console'da hata var mı?

### Çeviri Çalışmıyor
- ✅ Translation servisi çalışıyor mu? (Port 8001)
- ✅ Dil ayarları doğru mu?
- ✅ API key'ler doğru mu?

### TTS Çalışmıyor
- ✅ TTS servisi çalışıyor mu? (Port 8002)
- ✅ Ses seviyesi açık mı?
- ✅ Console'da hata var mı?

---

## 📊 Beklenen Performans

**Latency:**
- STT: ~600ms
- Translation: ~400ms
- TTS: ~500ms
- **Toplam: ~1.5 saniye** ⚡

**Doğruluk:**
- STT: %90-95 (Deepgram ile)
- Translation: %95+ (OpenAI ile)
- TTS: Yüksek kalite (OpenAI TTS)

---

## 💡 İpuçları

1. **İyi İnternet Bağlantısı:** WiFi veya 4G/5G kullan
2. **Sessiz Ortam:** Arka plan gürültüsü azalt
3. **Açık Konuşma:** Net ve yavaş konuş
4. **Test Farklı Diller:** Farklı dil kombinasyonlarını dene

---

## 🎉 Başarı Kriterleri

Test başarılı sayılır eğer:
- ✅ İki cihaz arasında video bağlantısı kuruldu
- ✅ Konuşma metne çevrildi
- ✅ Metin çevrildi
- ✅ Çevrilmiş metin sese çevrildi
- ✅ Latency ~1.5-1.6 saniye

**Hazırsın! Test et ve geri bildirim ver!** 🚀



