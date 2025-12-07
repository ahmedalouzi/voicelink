# Signaling Server Kurulum ve Kullanım Kılavuzu

## ✅ Tamamlanan İşler

### 1. Node.js Signaling Server
- ✅ Socket.IO ile WebRTC signaling server
- ✅ Room yönetimi
- ✅ Offer/Answer/ICE candidate routing
- ✅ Kullanıcı bağlantı yönetimi

### 2. Flutter Socket.IO Client
- ✅ Socket.IO client paketi eklendi
- ✅ Signaling Service gerçek Socket.IO ile güncellendi
- ✅ Video Call Interface entegrasyonu

## 🚀 Kurulum

### Backend (Signaling Server)

1. **Backend klasörüne git:**
   ```bash
   cd backend
   ```

2. **Paketleri yükle:**
   ```bash
   npm install
   ```

3. **Server'ı başlat:**
   ```bash
   # Development (auto-reload)
   npm run dev
   
   # Production
   npm start
   ```

4. **Server çalışıyor mu kontrol et:**
   ```bash
   curl http://localhost:3000/health
   ```

### Flutter App

1. **Paketleri yükle:**
   ```bash
   flutter pub get
   ```

2. **env.json'a signaling server URL'i ekle (opsiyonel):**
   ```json
   {
     "SIGNALING_SERVER_URL": "http://localhost:3000"
   }
   ```

3. **Uygulamayı çalıştır:**
   ```bash
   flutter run --dart-define-from-file=env.json
   ```

## 📱 Test Etme

### İki Cihaz Arası Test

1. **Server'ı başlat:**
   ```bash
   cd backend
   npm start
   ```

2. **İlk cihazda:**
   - Uygulamayı aç
   - "Start Video Call" butonuna tıkla
   - Room ID'yi not et (console'da görünecek)

3. **İkinci cihazda:**
   - Aynı room ID'yi kullan (şu anda otomatik oluşturuluyor)
   - Video call başlat
   - İki cihaz birbirine bağlanmalı

### Tek Cihazda Test (Local)

1. **Server'ı başlat**
2. **Uygulamayı çalıştır**
3. **Local video görünecek** (PIP widget)
4. **Remote video için ikinci bir cihaz gerekli**

## 🔧 Yapılandırma

### Server Port Değiştirme

```bash
# Environment variable ile
PORT=4000 npm start

# veya server.js'de değiştir
const PORT = process.env.PORT || 4000;
```

### Flutter'da Server URL Değiştirme

`lib/presentation/video_call_interface/video_call_interface.dart` dosyasında:

```dart
await _signalingService.initialize(
  baseUrl: 'http://YOUR_SERVER_IP:3000',
);
```

### Production için

1. **Server'ı bir VPS'e deploy et**
2. **HTTPS kullan (WSS için gerekli)**
3. **CORS ayarlarını güncelle**
4. **Firewall'da port'u aç**

## 📊 Server Endpoints

### HTTP
- `GET /health` - Health check

### WebSocket Events

#### Client → Server
- `join-room` - Odaya katıl
- `offer` - WebRTC offer gönder
- `answer` - WebRTC answer gönder
- `ice-candidate` - ICE candidate gönder
- `leave-room` - Odadan ayrıl

#### Server → Client
- `joined-room` - Odaya katıldı onayı
- `user-joined` - Yeni kullanıcı katıldı
- `user-left` - Kullanıcı ayrıldı
- `offer` - Offer alındı
- `answer` - Answer alındı
- `ice-candidate` - ICE candidate alındı
- `error` - Hata mesajı

## 🐛 Sorun Giderme

### Server bağlanmıyor

1. **Server çalışıyor mu kontrol et:**
   ```bash
   curl http://localhost:3000/health
   ```

2. **Port kullanımda mı kontrol et:**
   ```bash
   # Windows
   netstat -ano | findstr :3000
   
   # Linux/Mac
   lsof -i :3000
   ```

3. **Firewall kontrolü:**
   - Port 3000'in açık olduğundan emin ol

### Flutter bağlanamıyor

1. **Server URL'i kontrol et:**
   - `http://localhost:3000` (emulator için)
   - `http://YOUR_COMPUTER_IP:3000` (gerçek cihaz için)

2. **CORS hatası alıyorsan:**
   - `backend/server.js`'de CORS ayarlarını kontrol et

3. **Network izinleri:**
   - Android: `AndroidManifest.xml`'de internet izni var mı?
   - iOS: `Info.plist`'te network izinleri var mı?

### WebRTC bağlantısı kurulmuyor

1. **STUN/TURN server kontrolü:**
   - `lib/services/webrtc_service.dart`'ta STUN server'lar var
   - Farklı ağlardaysanız TURN server gerekli

2. **ICE candidate'ler geliyor mu:**
   - Console'da ICE candidate logları var mı?

3. **Offer/Answer exchange:**
   - Server loglarında offer/answer görünüyor mu?

## 📝 Sonraki Adımlar

1. ✅ Signaling Server - TAMAMLANDI
2. ⏳ WebRTC Test (iki cihaz) - YAPILACAK
3. ⏳ STT (Speech-to-Text) - YAPILACAK
4. ⏳ Translation - YAPILACAK
5. ⏳ TTS (Text-to-Speech) - YAPILACAK

## 🔗 Kaynaklar

- [Socket.IO Documentation](https://socket.io/docs/v4/)
- [WebRTC Flutter](https://pub.dev/packages/flutter_webrtc)
- [WebRTC Best Practices](https://webrtc.org/getting-started/overview)










