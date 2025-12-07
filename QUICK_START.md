# 🚀 Hızlı Başlangıç Kılavuzu

## 1️⃣ Backend Servislerini Başlatın

### Terminal 1 - STT Servisi
```bash
cd backend-stt
python -m venv venv
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

pip install -r requirements.txt
python main.py
```
✅ Port: **8000**

### Terminal 2 - Translation Servisi
```bash
cd backend-translation
python -m venv venv
venv\Scripts\activate  # Windows
pip install -r requirements.txt
python main.py
```
✅ Port: **8001**

### Terminal 3 - TTS Servisi
```bash
cd backend-tts
python -m venv venv
venv\Scripts\activate  # Windows
pip install -r requirements.txt
python main.py
```
✅ Port: **8002**

### Terminal 4 - Signaling Server
```bash
cd backend
npm install
npm start
```
✅ Port: **3000**

## 2️⃣ Flutter Uygulamasını Çalıştırın

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

## 3️⃣ Test Senaryosu

1. **İki cihazda uygulamayı açın**
2. **Room ID oluşturun** (Home Dashboard → Start Video Call)
3. **Room ID'yi paylaşın** (karşı tarafa)
4. **Video call başlatın**
5. **Bir kişi İngilizce konuşsun**
6. **Diğer kişi çeviriyi görsün** (UI'da metin olarak)

## ✅ Kontrol Listesi

- [ ] Tüm backend servisleri çalışıyor mu? (4 terminal)
- [ ] Flutter uygulaması çalışıyor mu?
- [ ] Video call bağlantısı kuruldu mu?
- [ ] STT transcription görünüyor mu?
- [ ] Translation metni görünüyor mu?
- [ ] TTS audio local'de çalıyor mu?

## 🔧 Sorun Giderme

### Servisler başlamıyor
- Python ve pip'in yüklü olduğundan emin olun
- Virtual environment'ı doğru aktive ettiniz mi?
- `.env` dosyalarında API key'ler var mı?

### API key hataları
- `.env` dosyalarını kontrol edin
- API key'lerin doğru olduğundan emin olun

### Video call bağlanmıyor
- Signaling server çalışıyor mu? (Port 3000)
- İki cihaz aynı Room ID'yi kullanıyor mu?
- Network bağlantısı var mı?

## 📊 Latency Beklentileri

- **En İyi:** ~1.6 saniye
- **Ortalama:** ~2.3 saniye
- **En Kötü:** ~3.0 saniye

**Not:** Deepgram kullanmak önemli! OpenAI Whisper kullanırsanız latency 2x artar.

---

**Hazır! Test edebilirsiniz.** 🎉



