# 🔧 Python Servisleri Çalışmıyor - Çözüm

## ❌ Sorun

MSYS2 Python ortamında `pydantic-core` derleme gerektiriyor ve başarısız oluyor.

## ✅ Çözüm

### Seçenek 1: Pre-built Wheel Kullan (Önerilen)

```bash
# Her servis için:
cd backend-tts  # veya backend-translation, backend-stt
.\venv\bin\python.exe -m pip install --only-binary :all: -r requirements.txt
```

### Seçenek 2: Standart Python Kullan

MSYS2 Python yerine standart Python kullanın:

1. **Python'u indirin:** https://www.python.org/downloads/
2. **Virtual environment oluşturun:**
   ```bash
   python -m venv venv
   venv\Scripts\activate
   pip install -r requirements.txt
   ```

### Seçenek 3: Paketleri Tek Tek Kur

```bash
cd backend-tts
.\venv\bin\python.exe -m pip install fastapi uvicorn websockets python-dotenv openai python-multipart aiofiles
.\venv\bin\python.exe -m pip install pydantic --only-binary :all:
```

## 🚀 Hızlı Test

Servis çalışıyor mu kontrol et:

```bash
.\venv\bin\python.exe -c "import fastapi; print('OK')"
.\venv\bin\python.exe main.py
```

---

**Not:** Eğer hala çalışmıyorsa, standart Python kullanmanız önerilir.



