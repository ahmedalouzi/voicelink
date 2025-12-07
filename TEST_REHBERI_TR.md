# 🎥 Arkadaşınla Test Etme Rehberi (Türkçe)

## 🚀 Hızlı Başlangıç

### Senaryo: Sen İspanyolca, Arkadaşın İngilizce Konuşacak

---

## 📱 ADIM ADIM NASIL YAPILIR?

### 1️⃣ Her İki Kişi de Uygulamayı Açsın

1. Flutter uygulaması açıldı mı? ✅
2. **Login** yap (veya yeni hesap oluştur)
3. Ana ekrana git

---

### 2️⃣ Video Call Başlat

**Sen (İspanyolca konuşacak olan):**
1. Ana ekranda **"Start Video Call"** butonuna tıkla
2. **"Create Room"** butonuna tıkla
3. Bir **Room ID** oluşturulacak (örn: `room-abc123`)
4. Bu Room ID'yi arkadaşına gönder (WhatsApp, mesaj, vs.)

**Arkadaşın (İngilizce konuşacak olan):**
1. Ana ekranda **"Start Video Call"** butonuna tıkla
2. **"Join Room"** sekmesine git
3. Senin gönderdiğin **Room ID**'yi gir
4. **"Join"** butonuna tıkla

**Sonuç:** İki kişi aynı room'da buluşur ve video call başlar! 🎉

---

### 3️⃣ Dil Ayarlarını Yap

**ÖNEMLİ:** Her iki kişi de kendi dil ayarlarını yapmalı!

#### Sen (İspanyolca → İngilizce):
1. Video call ekranında **⚙️ Settings** (Ayarlar) butonuna tıkla
2. **Language Settings** (Dil Ayarları) seçeneğine git
3. **Source Language** (Konuştuğun dil): **Spanish (es)** seç
4. **Target Language** (Karşı tarafın duyacağı dil): **English (en)** seç
5. **Kaydet**

#### Arkadaşın (İngilizce → İspanyolca):
1. Video call ekranında **⚙️ Settings** (Ayarlar) butonuna tıkla
2. **Language Settings** (Dil Ayarları) seçeneğine git
3. **Source Language** (Konuştuğun dil): **English (en)** seç
4. **Target Language** (Karşı tarafın duyacağı dil): **Spanish (es)** seç
5. **Kaydet**

---

### 4️⃣ Konuşmaya Başla!

#### Nasıl Çalışır?

**Sen İspanyolca konuştuğunda:**
1. Mikrofonun açık olduğundan emin ol (mikrofon butonu yeşil olmalı)
2. İspanyolca konuş: "Hola, ¿cómo estás?"
3. Sistem otomatik olarak:
   - ✅ **STT**: Konuşmanı metne çevirir (~0.8 saniye)
   - ✅ **Translation**: Metni İngilizce'ye çevirir (~0.2 saniye)
   - ✅ **TTS**: İngilizce metni sese çevirir (~0.4 saniye)
   - ✅ **Toplam**: ~1.5 saniye sonra arkadaşın İngilizce duyar! 🎉

**Arkadaşın İngilizce konuştuğunda:**
1. Mikrofonun açık olduğundan emin ol
2. İngilizce konuş: "Hello, how are you?"
3. Sistem otomatik olarak:
   - ✅ **STT**: Konuşmanı metne çevirir
   - ✅ **Translation**: Metni İspanyolca'ya çevirir
   - ✅ **TTS**: İspanyolca metni sese çevirir
   - ✅ **Toplam**: ~1.5 saniye sonra sen İspanyolca duyarsın! 🎉

---

## 🎯 Test Senaryosu

### Örnek Konuşma:

**Sen (İspanyolca):**
- "Hola, ¿cómo estás?" → Arkadaşın duyar: "Hello, how are you?"
- "Mi nombre es [İsmin]" → Arkadaşın duyar: "My name is [İsmin]"
- "Mucho gusto" → Arkadaşın duyar: "Nice to meet you"

**Arkadaşın (İngilizce):**
- "Hello, how are you?" → Sen duyarsın: "Hola, ¿cómo estás?"
- "My name is [İsmi]" → Sen duyarsın: "Mi nombre es [İsmi]"
- "Nice to meet you" → Sen duyarsın: "Mucho gusto"

---

## 📊 Ekranda Ne Görünecek?

Video call ekranında:
- **Üstte**: Orijinal konuşma metni (senin konuştuğun dil)
- **Altta**: Çevrilmiş metin (karşı tarafın duyacağı dil)
- **Örnek:**
  ```
  [Orijinal]: "Hola, ¿cómo estás?"
  [Çeviri]: "Hello, how are you?"
  ```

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
- ✅ Dil ayarları doğru mu?
  - Sen: Source = Spanish, Target = English
  - Arkadaşın: Source = English, Target = Spanish

### Ses Çıkmıyor
- ✅ Mikrofon izni verildi mi?
- ✅ Mikrofon butonu açık mı? (yeşil olmalı)
- ✅ TTS servisi çalışıyor mu? (Port 8002)

---

## 💡 İpuçları

1. **İlk test için basit cümleler kullan**: "Hola", "Hello", "Gracias", "Thank you"
2. **Yavaş ve net konuş**: Daha iyi STT sonuçları için
3. **Sessiz bir ortam seç**: Arka plan gürültüsü STT'yi etkileyebilir
4. **WiFi kullan**: Daha düşük latency için
5. **Her iki taraf da aynı network'te olabilir**: Localhost test için

---

## 🎉 Başarılı Test İşaretleri

✅ Video call bağlantısı kuruldu
✅ Her iki tarafta video görünüyor
✅ Konuşma metne çevriliyor (ekranda görünüyor)
✅ Metin çevriliyor (ekranda görünüyor)
✅ Çevrilmiş metin sese çevriliyor (karşı taraf duyuyor)
✅ Latency ~1.5 saniye civarında

---

## 🚀 Hadi Başlayalım!

1. ✅ Backend servisleri çalışıyor
2. ✅ Flutter uygulaması açılıyor
3. ⏳ Login yap
4. ⏳ Room oluştur veya join et
5. ⏳ Dil ayarlarını yap
6. ⏳ Konuş ve test et!

**İyi testler! 🎉**

