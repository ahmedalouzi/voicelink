# 🎥 Arkadaşınla Test Etme Rehberi

## 🚀 Hızlı Başlangıç

### 1. Backend Servisleri Başlat
```powershell
.\start_all_services.ps1
```

### 2. Uygulamayı Başlat
```powershell
flutter run -d chrome --web-port=5050
```

---

## 📱 İki Kişi Nasıl Bağlanır?

### Yöntem 1: Room ID ile Bağlanma (Önerilen)

**Kişi 1 (Arayan):**
1. Uygulamayı aç
2. Login yap (veya kayıt ol)
3. Home Dashboard'a git
4. **"Start Video Call"** butonuna tıkla
5. **"Create Room"** butonuna tıkla
6. Bir **Room ID** oluşturulacak (örn: `room-12345`)
7. Bu Room ID'yi arkadaşına gönder (WhatsApp, mesaj, vs.)

**Kişi 2 (Aranan):**
1. Uygulamayı aç
2. Login yap (veya kayıt ol)
3. Home Dashboard'a git
4. **"Start Video Call"** butonuna tıkla
5. **"Join Room"** sekmesine git
6. Arkadaşından aldığın **Room ID**'yi gir
7. **"Join"** butonuna tıkla

**Sonuç:** İki kişi aynı room'da buluşur ve video call başlar! 🎉

---

## 🎤 Gerçek Zamanlı Çeviri Nasıl Çalışır?

### Adım 1: Dil Ayarları
1. Video call ekranında **⚙️ Settings** butonuna tıkla
2. **Language Settings**'e git
3. **Source Language** (Senin konuştuğun dil): İngilizce seç
4. **Target Language** (Karşı tarafın duyacağı dil): İspanyolca seç
5. Kaydet

### Adım 2: Konuşma
1. **Mikrofon açık** olduğundan emin ol (mikrofon butonu yeşil olmalı)
2. İngilizce konuş: "Hello, how are you?"
3. Sistem otomatik olarak:
   - ✅ **STT**: Konuşmanı metne çevirir (~0.8 saniye)
   - ✅ **Translation**: Metni İspanyolca'ya çevirir (~0.2 saniye)
   - ✅ **TTS**: İspanyolca metni sese çevirir (~0.4 saniye)
   - ✅ **Toplam**: ~1.5 saniye sonra karşı taraf İspanyolca duyar! 🎉

### Adım 3: Karşı Taraf
- Karşı taraf senin İngilizce konuşmanı İspanyolca olarak duyacak
- Ekranda hem orijinal (İngilizce) hem çeviri (İspanyolca) metni görünecek

---

## 🔄 İki Yönlü Çeviri

**Sen (İngilizce → İspanyolca):**
- Source: English
- Target: Spanish
- İngilizce konuş → Karşı taraf İspanyolca duyar

**Arkadaşın (İspanyolca → İngilizce):**
- Source: Spanish
- Target: English
- İspanyolca konuş → Sen İngilizce duyarsın

**Sonuç:** Her iki taraf kendi dilinde konuşur, karşı taraf kendi dilinde duyar! 🌍

---

## 🎯 Test Senaryoları

### Senaryo 1: Basit Konuşma
1. İki kişi bağlan
2. Bir kişi: "Hello, my name is John"
3. Karşı taraf: İspanyolca "Hola, mi nombre es John" duyar
4. ✅ Test başarılı!

### Senaryo 2: Uzun Konuşma
1. İki kişi bağlan
2. Bir kişi: "Hello, how are you? I'm fine, thank you. What about you?"
3. Karşı taraf: İspanyolca çeviriyi duyar
4. ✅ Test başarılı!

### Senaryo 3: Farklı Diller
1. İki kişi bağlan
2. Dil ayarlarını değiştir (örn: English → French)
3. Konuş ve test et
4. ✅ Test başarılı!

---

## ⚠️ Sorun Giderme

### Video Call Bağlanmıyor
- ✅ Backend servisleri çalışıyor mu? (Port 3000 - Signaling)
- ✅ İki kişi aynı Room ID'yi kullanıyor mu?
- ✅ İnternet bağlantısı var mı?

### Çeviri Çalışmıyor
- ✅ Backend servisleri çalışıyor mu?
  - STT: Port 8000
  - Translation: Port 8001
  - TTS: Port 8002
- ✅ API key'ler doğru mu? (Backend .env dosyalarında)
- ✅ Dil ayarları doğru mu?

### Ses Çıkmıyor
- ✅ Mikrofon izni verildi mi?
- ✅ Mikrofon butonu açık mı? (yeşil olmalı)
- ✅ TTS servisi çalışıyor mu? (Port 8002)

### Latency Çok Yüksek
- ✅ Deepgram API key kullanılıyor mu? (STT için)
- ✅ WiFi bağlantısı kullan (4G/5G daha yavaş olabilir)
- ✅ Backend servisleri aynı bilgisayarda mı?

---

## 📊 Beklenen Performans

- **STT Latency**: ~0.8 saniye (Deepgram ile)
- **Translation Latency**: ~0.2 saniye
- **TTS Latency**: ~0.4 saniye
- **Toplam Latency**: ~1.5 saniye ⚡

---

## 🎉 Başarılı Test İşaretleri

✅ Video call bağlantısı kuruldu
✅ Her iki tarafta video görünüyor
✅ Konuşma metne çevriliyor (ekranda görünüyor)
✅ Metin çevriliyor (ekranda görünüyor)
✅ Çevrilmiş metin sese çevriliyor (karşı taraf duyuyor)
✅ Latency ~1.5 saniye civarında

---

## 💡 İpuçları

1. **İlk test için basit cümleler kullan**: "Hello", "How are you?", "Thank you"
2. **Yavaş ve net konuş**: Daha iyi STT sonuçları için
3. **Sessiz bir ortam seç**: Arka plan gürültüsü STT'yi etkileyebilir
4. **WiFi kullan**: Daha düşük latency için
5. **Her iki taraf da aynı network'te olabilir**: Localhost test için

---

## 🚀 Hadi Başlayalım!

1. Backend servislerini başlat
2. Uygulamayı aç
3. Login yap
4. Room oluştur veya join et
5. Konuş ve test et!

**İyi testler! 🎉**


