# İki Cihaz Arası WebRTC Test Kılavuzu

Bu kılavuz, iki cihaz arasında WebRTC video call bağlantısını nasıl test edeceğinizi gösterir.

## 📋 Gereksinimler

1. **Signaling Server** çalışıyor olmalı
2. **İki cihaz** (telefon, tablet veya emulator)
3. **Aynı WiFi ağı** (veya TURN server yapılandırılmış olmalı)

## 🚀 Adım Adım Test

### 1. Signaling Server'ı Başlat

```bash
cd backend
npm install  # İlk kez çalıştırıyorsanız
npm start
```

Server `http://localhost:3000` adresinde çalışacak.

**Önemli:** Eğer gerçek cihazlar kullanıyorsanız, server'ın IP adresini bulun:
- Windows: `ipconfig` komutu ile
- Mac/Linux: `ifconfig` veya `ip addr` komutu ile

Örnek: `http://192.168.1.100:3000`

### 2. Flutter Uygulamasını İlk Cihazda Çalıştır

```bash
flutter run --dart-define-from-file=env.json
```

**Not:** Eğer gerçek cihaz kullanıyorsanız, `room_selection.dart` dosyasındaki server URL'ini güncelleyin:

```dart
await _signalingService.initialize(
  baseUrl: 'http://YOUR_COMPUTER_IP:3000', // localhost yerine
);
```

### 3. Room Oluştur (İlk Cihaz)

1. Uygulamayı aç
2. Home Dashboard'dan **"Start Video Call"** butonuna tıkla
3. **"Create New Room"** butonuna tıkla
4. Room ID otomatik oluşturulacak ve video call ekranına yönlendirileceksin
5. **Room ID'yi not et** (console'da görünecek veya ekranda gösterilecek)

### 4. Room ID'yi Paylaş

Room ID'yi ikinci cihaza iletmen gerekiyor. Birkaç yöntem:

**Yöntem 1: Manuel Kopyalama**
- Console'dan room ID'yi kopyala
- İkinci cihaza gönder (mesaj, email, vs.)

**Yöntem 2: QR Code (Gelecek özellik)**
- Room ID'yi QR code olarak göster
- İkinci cihaz QR code'u okusun

**Yöntem 3: Test için Basit Yöntem**
- İki cihazda da aynı room ID'yi manuel gir
- Örnek: `room-1234567890`

### 5. İkinci Cihazda Room'a Katıl

1. İkinci cihazda uygulamayı aç
2. **"Start Video Call"** butonuna tıkla
3. **"Join Existing Room"** bölümüne git
4. Room ID'yi gir
5. **"Join Room"** butonuna tıkla

### 6. Bağlantı Kurulması

İki cihaz da aynı room'a bağlandığında:

1. **İlk cihaz (Caller):**
   - Local video görünecek (PIP)
   - "User joined" mesajı görünecek
   - Otomatik olarak offer oluşturulacak

2. **İkinci cihaz (Receiver):**
   - Local video görünecek (PIP)
   - Offer alınacak
   - Answer oluşturulacak ve gönderilecek

3. **ICE Candidate Exchange:**
   - Her iki cihaz da ICE candidate'leri gönderecek
   - WebRTC bağlantısı kurulacak

4. **Video Stream:**
   - Her iki cihaz da birbirinin video'sunu görecek
   - Remote video full screen'de görünecek
   - Local video PIP widget'ta görünecek

## 🔍 Sorun Giderme

### Problem: "Failed to connect to signaling server"

**Çözüm:**
- Server'ın çalıştığından emin ol: `curl http://localhost:3000/health`
- Gerçek cihaz kullanıyorsanız, `localhost` yerine bilgisayarın IP adresini kullanın
- Firewall'ın port 3000'i engellemediğinden emin olun

### Problem: "Not connected to room"

**Çözüm:**
- Room ID'nin doğru olduğundan emin olun
- Her iki cihazın da aynı server'a bağlı olduğundan emin olun
- Server loglarını kontrol edin

### Problem: Video görünmüyor

**Çözüm:**
- Camera izinlerinin verildiğinden emin olun
- Local video görünüyor mu kontrol edin
- Remote video için ICE candidate'lerin exchange edildiğini kontrol edin
- Console loglarını kontrol edin

### Problem: "Connection timeout"

**Çözüm:**
- Aynı WiFi ağında olduğunuzdan emin olun
- Farklı ağlardaysanız TURN server gerekli
- STUN server'ların çalıştığından emin olun

## 📊 Test Senaryoları

### Senaryo 1: Aynı WiFi, İki Gerçek Cihaz
✅ En kolay test senaryosu
✅ STUN server yeterli
✅ TURN server gerekmez

### Senaryo 2: Farklı WiFi, İki Gerçek Cihaz
⚠️ TURN server gerekli
⚠️ NAT traversal sorunları olabilir

### Senaryo 3: Emulator + Gerçek Cihaz
✅ Aynı WiFi'de kolay
⚠️ localhost yerine IP adresi kullan

### Senaryo 4: İki Emulator
✅ En kolay test
✅ localhost kullanılabilir

## 🧪 Test Checklist

- [ ] Signaling server çalışıyor
- [ ] İlk cihaz room oluşturdu
- [ ] Room ID paylaşıldı
- [ ] İkinci cihaz room'a katıldı
- [ ] Her iki cihazda da local video görünüyor
- [ ] Offer/Answer exchange edildi
- [ ] ICE candidate'ler exchange edildi
- [ ] Remote video görünüyor
- [ ] Audio çalışıyor (mute/unmute test)
- [ ] Camera switch çalışıyor
- [ ] Call end çalışıyor

## 📝 Console Logları

Başarılı bir bağlantıda şu logları görmelisiniz:

**İlk Cihaz (Caller):**
```
Connected to signaling server. Socket ID: abc123
Joining room: room-1234567890 as user: user-1234567890
User joined: user-9876543210 (xyz789)
Another user joined, creating offer...
Offer created and sent
ICE Candidate: candidate:...
Connection state: RTCPeerConnectionStateConnected
```

**İkinci Cihaz (Receiver):**
```
Connected to signaling server. Socket ID: xyz789
Joining room: room-1234567890 as user: user-9876543210
Received offer from abc123
Answer created and sent
ICE Candidate: candidate:...
Connection state: RTCPeerConnectionStateConnected
```

## 🎯 Sonraki Adımlar

Bağlantı başarılı olduktan sonra:
1. ✅ STT (Speech-to-Text) entegrasyonu
2. ✅ Translation entegrasyonu
3. ✅ TTS (Text-to-Speech) entegrasyonu
4. ✅ End-to-end pipeline test

## 💡 İpuçları

1. **Test için basit room ID kullan:**
   - `test-room-1` gibi sabit bir ID kullan
   - Her seferinde yeni ID oluşturmak yerine

2. **Server loglarını izle:**
   - `backend/server.js` console'unda tüm event'leri görebilirsin

3. **Network tab'ını kontrol et:**
   - Browser DevTools'da WebSocket bağlantısını görebilirsin
   - Flutter DevTools'da network trafiğini görebilirsin

4. **Step-by-step debug:**
   - Önce signaling bağlantısını test et
   - Sonra WebRTC bağlantısını test et
   - En son video stream'i test et

## 🆘 Yardım

Sorun yaşıyorsanız:
1. Console loglarını kontrol edin
2. Server loglarını kontrol edin
3. Network bağlantısını kontrol edin
4. Firewall ayarlarını kontrol edin
5. Camera/microphone izinlerini kontrol edin









