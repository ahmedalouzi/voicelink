# 🚀 PRODUCTION DEPLOYMENT REHBERİ

**Callalo Projesi - Cloud'a Deploy Etme Kılavuzu**

---

## 📋 İÇİNDEKİLER

1. [Backend Servisleri Deploy](#backend-servisleri-deploy)
2. [Flutter Uygulaması Build](#flutter-uygulaması-build)
3. [Environment Variables](#environment-variables)
4. [Domain ve SSL](#domain-ve-ssl)
5. [Monitoring ve Logging](#monitoring-ve-logging)

---

## 1. BACKEND SERVİSLERİ DEPLOY

### Seçenek 1: Railway (Önerilen - Kolay)

#### STT Servisi Deploy:
```bash
# Railway CLI kurulumu
npm i -g @railway/cli

# Projeye git
cd backend-stt

# Railway'e deploy et
railway login
railway init
railway up
```

**Railway Dashboard'da:**
1. New Project → Add Service
2. GitHub repo'yu bağla veya Dockerfile kullan
3. Environment Variables ekle:
   - `OPENAI_API_KEY=your-key`
   - `DEEPGRAM_API_KEY=your-key` (opsiyonel)
   - `STT_PROVIDER=deepgram`
   - `PORT=8000`
4. Deploy et
5. Public URL'i al (örn: `https://stt-service.railway.app`)

#### Translation Servisi Deploy:
Aynı adımları `backend-translation` için tekrarla:
- Port: 8001
- Environment: `OPENAI_API_KEY`

#### TTS Servisi Deploy:
Aynı adımları `backend-tts` için tekrarla:
- Port: 8002
- Environment: `OPENAI_API_KEY`

#### Signaling Server Deploy:
Aynı adımları `backend` (Node.js) için tekrarla:
- Port: 3000
- Environment: `PORT=3000`

---

### Seçenek 2: Heroku

#### Heroku CLI Kurulumu:
```bash
# Heroku CLI indir: https://devcenter.heroku.com/articles/heroku-cli
heroku login
```

#### STT Servisi:
```bash
cd backend-stt

# Heroku app oluştur
heroku create callalo-stt

# Environment variables ekle
heroku config:set OPENAI_API_KEY=your-key
heroku config:set DEEPGRAM_API_KEY=your-key
heroku config:set STT_PROVIDER=deepgram

# Deploy et
git push heroku main
```

#### Diğer Servisler:
Aynı adımları her servis için tekrarla:
- Translation: `heroku create callalo-translation`
- TTS: `heroku create callalo-tts`
- Signaling: `heroku create callalo-signaling`

---

### Seçenek 3: AWS EC2 / DigitalOcean

#### Server Setup:
```bash
# Ubuntu server'a bağlan
ssh user@your-server-ip

# Python ve Node.js kur
sudo apt update
sudo apt install python3 python3-pip nodejs npm

# PM2 kur (Node.js process manager)
sudo npm install -g pm2

# Servisleri başlat
cd /path/to/backend-stt
pip3 install -r requirements.txt
pm2 start main.py --name stt-service --interpreter python3

cd /path/to/backend-translation
pip3 install -r requirements.txt
pm2 start main.py --name translation-service --interpreter python3

cd /path/to/backend-tts
pip3 install -r requirements.txt
pm2 start main.py --name tts-service --interpreter python3

cd /path/to/backend
npm install
pm2 start server.js --name signaling-server

# PM2'yi startup'a ekle
pm2 startup
pm2 save
```

#### Nginx Reverse Proxy:
```nginx
# /etc/nginx/sites-available/callalo
server {
    listen 80;
    server_name your-domain.com;

    # STT Service
    location /stt/ {
        proxy_pass http://localhost:8000/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Translation Service
    location /translation/ {
        proxy_pass http://localhost:8001/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # TTS Service
    location /tts/ {
        proxy_pass http://localhost:8002/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    # Signaling Server
    location /signaling/ {
        proxy_pass http://localhost:3000/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

---

## 2. FLUTTER UYGULAMASI BUILD

### Web Build:
```bash
# Production build
flutter build web --release

# Build çıktısı: build/web/
# Bu klasörü web server'a upload et
```

### Deploy Seçenekleri:

#### Firebase Hosting:
```bash
# Firebase CLI kur
npm install -g firebase-tools

# Login
firebase login

# Initialize
firebase init hosting

# Deploy
flutter build web --release
firebase deploy
```

#### Netlify:
```bash
# Netlify CLI kur
npm install -g netlify-cli

# Deploy
flutter build web --release
netlify deploy --prod --dir=build/web
```

#### Vercel:
```bash
# Vercel CLI kur
npm install -g vercel

# Deploy
flutter build web --release
vercel --prod build/web
```

---

## 3. ENVIRONMENT VARIABLES

### Flutter App (`env.json`):
```json
{
  "SUPABASE_URL": "https://your-project.supabase.co",
  "SUPABASE_ANON_KEY": "your-anon-key",
  "OPENAI_API_KEY": "your-openai-key",
  
  "STT_SERVER_URL": "wss://stt-service.railway.app",
  "TRANSLATION_SERVER_URL": "wss://translation-service.railway.app",
  "TTS_SERVER_URL": "wss://tts-service.railway.app",
  "SIGNALING_SERVER_URL": "https://signaling-service.railway.app"
}
```

**ÖNEMLİ:** Production'da `ws://` yerine `wss://` (secure WebSocket) kullan!

### Backend Servisleri:
Her servis için `.env` dosyası:
```env
OPENAI_API_KEY=your-key
DEEPGRAM_API_KEY=your-key (STT için)
PORT=8000 (her servis için farklı)
```

---

## 4. DOMAIN VE SSL

### SSL Sertifikası (Let's Encrypt):
```bash
# Certbot kur
sudo apt install certbot python3-certbot-nginx

# SSL sertifikası al
sudo certbot --nginx -d your-domain.com

# Otomatik yenileme
sudo certbot renew --dry-run
```

### Nginx SSL Config:
```nginx
server {
    listen 443 ssl;
    server_name your-domain.com;

    ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;

    # WebSocket için
    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }
}
```

---

## 5. MONITORING VE LOGGING

### PM2 Monitoring:
```bash
# PM2 dashboard
pm2 monit

# Logs
pm2 logs

# Status
pm2 status
```

### Health Check Endpoints:
Her servis için health check:
- STT: `https://stt-service.railway.app/health`
- Translation: `https://translation-service.railway.app/health`
- TTS: `https://tts-service.railway.app/health`
- Signaling: `https://signaling-service.railway.app/health`

---

## 📝 DEPLOYMENT CHECKLIST

### Backend:
- [ ] STT servisi deploy edildi
- [ ] Translation servisi deploy edildi
- [ ] TTS servisi deploy edildi
- [ ] Signaling server deploy edildi
- [ ] Environment variables ayarlandı
- [ ] Health check'ler çalışıyor
- [ ] SSL sertifikası kuruldu (production için)

### Flutter App:
- [ ] Web build alındı
- [ ] `env.json` production URL'leriyle güncellendi
- [ ] WebSocket URL'leri `wss://` olarak ayarlandı
- [ ] Deploy edildi (Firebase/Netlify/Vercel)
- [ ] Test edildi

### Testing:
- [ ] Backend servisleri test edildi
- [ ] WebRTC bağlantısı test edildi
- [ ] Translation pipeline test edildi
- [ ] Latency ölçüldü (~1.5s hedef)

---

## 🎯 PRODUCTION URL ÖRNEKLERİ

### Railway:
- STT: `wss://stt-service.railway.app/ws/stt/{user_id}`
- Translation: `wss://translation-service.railway.app/ws/translate/{user_id}`
- TTS: `wss://tts-service.railway.app/ws/tts/{user_id}`
- Signaling: `https://signaling-service.railway.app`

### Custom Domain:
- STT: `wss://stt.yourdomain.com/ws/stt/{user_id}`
- Translation: `wss://translation.yourdomain.com/ws/translate/{user_id}`
- TTS: `wss://tts.yourdomain.com/ws/tts/{user_id}`
- Signaling: `https://signaling.yourdomain.com`

---

## 💰 MALİYET TAHMİNİ

### Railway:
- Free tier: $5/ay (limited)
- Pro: $20/ay (4 servis için yeterli)

### Heroku:
- Free tier: Kaldırıldı
- Basic: $7/ay per dyno (4 servis = $28/ay)

### AWS EC2:
- t3.micro: ~$10/ay
- t3.small: ~$20/ay (daha iyi performans)

### DigitalOcean:
- Basic Droplet: $6/ay
- Standard Droplet: $12/ay

---

## 🚨 ÖNEMLİ NOTLAR

1. **WebSocket Security:**
   - Production'da mutlaka `wss://` (secure) kullan
   - HTTP → HTTPS redirect yap

2. **CORS:**
   - Backend servislerde CORS ayarlarını production domain'e göre güncelle
   - `allow_origins=["*"]` yerine spesifik domain kullan

3. **API Keys:**
   - Production'da API key'leri environment variables'da sakla
   - Git'e commit etme!

4. **Monitoring:**
   - PM2 veya benzeri process manager kullan
   - Health check endpoint'leri ekle
   - Logging sistemi kur

5. **Scaling:**
   - Yüksek trafik için load balancer ekle
   - Database için connection pooling kullan
   - Redis cache ekle (opsiyonel)

---

## ✅ DEPLOYMENT SONRASI

1. **Test Et:**
   - Her servisi test et
   - WebRTC bağlantısını test et
   - Translation pipeline'ı test et

2. **Monitor:**
   - Servis loglarını izle
   - Error rate'i kontrol et
   - Latency'yi ölç

3. **Optimize:**
   - Gerekirse scaling yap
   - Cache ekle
   - Database optimize et

---

**Hazırlayan:** AI Assistant  
**Tarih:** 2024  
**Durum:** ✅ Production için hazır

