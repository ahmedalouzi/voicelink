# 🧪 CALLALO TEST REHBERİ - İKİ CİHAZ İLE TEST

## 🚀 HIZLI BAŞLANGIÇ

### 1️⃣ BACKEND SERVİSLERİNİ BAŞLAT

**Windows PowerShell'de:**

```powershell
# Proje klasörüne git
cd "C:\Users\ahmad alı\Desktop\voicelink"

# Tüm servisleri başlat
.\start_all_services.ps1
```

**Veya manuel olarak:**

```powershell
# Terminal 1 - STT Servisi
cd backend-stt
.\venv\Scripts\activate
python main.py

# Terminal 2 - Translation Servisi
cd backend-translation
.\venv\Scripts\activate
python main.py

# Terminal 3 - TTS Servisi
cd backend-tts
.\venv\Scripts\activate
python main.py

# Terminal 4 - Signaling Server
cd backend
npm start
```

**Kontrol Et:**
- STT Servisi: http://localhost:8000 ✅
- Translation Servisi: http://localhost:8001 ✅
- TTS Servisi: http://localhost:8002 ✅
- Signaling Server: http://localhost:3000 ✅

---

### 2️⃣ FLUTTER UYGULAMASINI ÇALIŞTIR

#### **Sen (Cihaz 1):**

```powershell
# Proje klasörüne git
cd "C:\Users\ahmad alı\Desktop\voicelink"

# Flutter uygulamasını çalıştır (Chrome'da)
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

**Veya Windows Desktop'ta:**
```powershell
flutter run -d windows --dart-define-from-file=env.json
```

#### **Arkadaşın (Cihaz 2):**

**Seçenek 1: Aynı WiFi'de (Önerilen)**
1. Arkadaşının bilgisayarına projeyi kopyala
2. Aynı komutu çalıştır:
```powershell
flutter run -d chrome --web-port=8081 --dart-define-from-file=env.json
```

**Seçenek 2: Farklı cihazlar (Telefon/Tablet)**
- Android: `flutter run -d <device-id>`
- iOS: `flutter run -d <device-id>`

**Seçenek 3: Web üzerinden (Production)**
- Backend servisleri cloud'da deploy edilmişse
- `env.json` dosyasındaki URL'leri güncelle:
```json
{
  "STT_SERVER_URL": "ws://YOUR_IP:8000",
  "TRANSLATION_SERVER_URL": "ws://YOUR_IP:8001",
  "TTS_SERVER_URL": "ws://YOUR_IP:8002",
  "SIGNALING_SERVER_URL": "http://YOUR_IP:3000"
}
```

---

### 3️⃣ TEST SENARYOSU

#### **Adım 1: Login**
1. Her iki cihazda da uygulamayı aç
2. **TEST MODE** aktif (Supabase bypass)
3. Direkt olarak "Home Dashboard" ekranına gider

#### **Adım 2: Video Call Başlat**
1. Her iki cihazda da **"Start Video Call"** butonuna bas
2. Sistem otomatik olarak eşleştirir
3. "Searching for next user..." mesajı görünür
4. Eşleşme bulunca video call başlar

#### **Adım 3: Translation Test**
1. Sol taraftaki kontrol panelinde **"Translate"** butonuna bas
2. Dil seçimi yap:
   - **Sen:** İspanyolca (Source)
   - **Arkadaşın:** İngilizce (Target)
3. **"Start Translation"** butonuna bas
4. Sen İspanyolca konuş: "Hola, ¿cómo estás?"
5. Arkadaşın İngilizce duyar: "Hello, how are you?"
6. **Latency:** ~1.5 saniye içinde çeviri olmalı

#### **Adım 4: Arkadaş Ekleme Test**
1. Video call sırasında sol panelde **"Add Friend"** butonuna bas
2. Friend request gönderilir
3. **"View Profile"** butonuna bas → Profil ve reels görüntüle

#### **Adım 5: Next Match Test**
1. Sol panelde **"Next"** (refresh) butonuna bas
2. Yeni bir kişiyle eşleşir (arkadaşınla tekrar eşleşebilir)

---

## 🔧 SORUN GİDERME

### Backend Servisleri Çalışmıyor

**Kontrol:**
```powershell
# Servisleri test et
.\test_services.ps1
```

**Çözüm:**
- Python virtual environment aktif mi? (`venv\Scripts\activate`)
- API key'ler `.env` dosyalarında mı?
- Portlar kullanımda mı? (8000, 8001, 8002, 3000)

### Flutter Uygulaması Açılmıyor

**Kontrol:**
```powershell
flutter doctor
flutter devices
```

**Çözüm:**
- Chrome yüklü mü?
- Port 8080 kullanımda mı? (farklı port dene: `--web-port=8081`)
- `env.json` dosyası var mı?

### Video Call Bağlanmıyor

**Kontrol:**
- Her iki cihaz aynı WiFi'de mi?
- Signaling server çalışıyor mu? (http://localhost:3000)
- WebRTC bağlantısı kuruluyor mu? (console'da log'ları kontrol et)

**Çözüm:**
- Firewall ayarlarını kontrol et
- TURN server gerekebilir (NAT traversal için)

### Translation Çalışmıyor

**Kontrol:**
- STT servisi çalışıyor mu? (http://localhost:8000)
- Translation servisi çalışıyor mu? (http://localhost:8001)
- TTS servisi çalışıyor mu? (http://localhost:8002)
- Mikrofon izni verildi mi?

**Çözüm:**
- Browser'da mikrofon izni ver
- Console'da hata var mı kontrol et
- API key'ler doğru mu?

---

## 📱 FARKLI CİHAZLAR İLE TEST

### Senaryo 1: İki Bilgisayar (Aynı WiFi)

**Cihaz 1 (Sen):**
```powershell
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

**Cihaz 2 (Arkadaşın):**
```powershell
# env.json'da IP adresini güncelle
# "SIGNALING_SERVER_URL": "http://192.168.1.100:3000"
flutter run -d chrome --web-port=8081 --dart-define-from-file=env.json
```

### Senaryo 2: Bilgisayar + Telefon

**Bilgisayar (Sen):**
```powershell
flutter run -d chrome --web-port=8080 --dart-define-from-file=env.json
```

**Telefon (Arkadaşın):**
- Android: `flutter run -d <device-id>`
- iOS: `flutter run -d <device-id>`
- **Önemli:** `env.json`'da IP adresini bilgisayarın IP'si yap

### Senaryo 3: İki Telefon

**Her iki telefon:**
- Aynı WiFi'de olmalı
- Backend servisleri bir bilgisayarda çalışmalı
- `env.json`'da IP adresini bilgisayarın IP'si yap

---

## 🌐 IP ADRESİ BULMA

**Windows:**
```powershell
ipconfig
# "IPv4 Address" değerini kullan (örn: 192.168.1.100)
```

**Mac/Linux:**
```bash
ifconfig
# veya
ip addr
```

**env.json Güncelle:**
```json
{
  "STT_SERVER_URL": "ws://192.168.1.100:8000",
  "TRANSLATION_SERVER_URL": "ws://192.168.1.100:8001",
  "TTS_SERVER_URL": "ws://192.168.1.100:8002",
  "SIGNALING_SERVER_URL": "http://192.168.1.100:3000"
}
```

---

## ✅ TEST CHECKLIST

### Backend
- [ ] STT Servisi çalışıyor (Port 8000)
- [ ] Translation Servisi çalışıyor (Port 8001)
- [ ] TTS Servisi çalışıyor (Port 8002)
- [ ] Signaling Server çalışıyor (Port 3000)

### Frontend
- [ ] Flutter uygulaması açılıyor
- [ ] Login ekranı görünüyor (TEST MODE)
- [ ] Home Dashboard açılıyor
- [ ] "Start Video Call" butonu çalışıyor

### Video Call
- [ ] Random matching çalışıyor
- [ ] Video/Audio stream görünüyor
- [ ] Camera switch çalışıyor
- [ ] Mute/Unmute çalışıyor

### Translation
- [ ] Translation butonu çalışıyor
- [ ] Dil seçimi yapılabiliyor
- [ ] STT çalışıyor (konuşma metne çevriliyor)
- [ ] Translation çalışıyor (metin çevriliyor)
- [ ] TTS çalışıyor (ses üretiliyor)
- [ ] Latency ~1.5 saniye

### Sosyal Özellikler
- [ ] Add Friend çalışıyor
- [ ] View Profile çalışıyor
- [ ] Reels görüntülenebiliyor

---

## 🎯 TEST SENARYOLARI

### Senaryo 1: Basit Çeviri Testi
1. İki cihaz eşleş
2. Translation aktif et
3. Bir kişi İspanyolca konuş: "Hola, ¿cómo estás?"
4. Diğer kişi İngilizce duyar: "Hello, how are you?"
5. **Beklenen:** ~1.5 saniye içinde çeviri

### Senaryo 2: Arkadaş Ekleme
1. Video call sırasında "Add Friend" butonuna bas
2. Friend request gönder
3. "View Profile" butonuna bas
4. Profil ve reels görüntüle

### Senaryo 3: Next Match
1. "Next" butonuna bas
2. Yeni bir kişiyle eşleş
3. Tekrar "Next" bas
4. Farklı kişilerle eşleş

---

## 📞 YARDIM

**Sorun mu var?**
1. Console log'larını kontrol et (F12 → Console)
2. Backend servis log'larını kontrol et
3. Network tab'ını kontrol et (WebSocket bağlantıları)
4. `test_services.ps1` çalıştır

**Hala çalışmıyor mu?**
- Backend servisleri yeniden başlat
- Flutter uygulamasını yeniden başlat
- Browser cache'ini temizle
- Port'ları kontrol et (başka bir uygulama kullanıyor olabilir)

---

## 🎉 BAŞARILI TEST!

Test başarılı olduysa:
- ✅ Video call çalışıyor
- ✅ Translation çalışıyor (~1.5s latency)
- ✅ Arkadaş ekleme çalışıyor
- ✅ Reels görüntülenebiliyor

**Sonraki adımlar:**
1. Production deployment
2. App Store hazırlığı
3. Beta test (daha fazla kullanıcı)
4. Marketing

**Başarılar! 🚀**

