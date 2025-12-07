# 🔧 Supabase Tablo Kurulumu - Hızlı Rehber

## ⚠️ HATA: `user_profiles` Tablosu Bulunamadı

Uygulama çalışıyor ama Supabase'de tablo yok. Şu adımları takip et:

---

## 📋 ADIM ADIM KURULUM

### 1️⃣ Supabase Dashboard'a Git

1. https://yiqrgdlinvwlsriiukzr.supabase.co adresine git
2. Login yap
3. Sol menüden **"SQL Editor"** seçeneğine tıkla

### 2️⃣ SQL Script'i Çalıştır

1. **"New query"** butonuna tıkla
2. `create_user_profiles_table.sql` dosyasındaki SQL'i kopyala
3. SQL Editor'e yapıştır
4. **"Run"** butonuna tıkla (veya F5)

### 3️⃣ Kontrol Et

1. Sol menüden **"Table Editor"** seçeneğine tıkla
2. `user_profiles` tablosunu görmelisin
3. Eğer görünmüyorsa, sayfayı yenile (F5)

### 4️⃣ Uygulamayı Test Et

1. Uygulamaya dön
2. Profile oluşturmayı tekrar dene
3. Artık çalışmalı! ✅

---

## 🚀 Hızlı SQL (Kopyala-Yapıştır)

Eğer `create_user_profiles_table.sql` dosyasını bulamazsan, aşağıdaki SQL'i kullan:

```sql
-- Create user_profiles table
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    full_name TEXT NOT NULL,
    username TEXT UNIQUE NOT NULL,
    bio TEXT,
    avatar_url TEXT,
    profile_visibility TEXT DEFAULT 'public',
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Enable RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can view profiles"
ON public.user_profiles FOR SELECT TO authenticated USING (true);

CREATE POLICY "Users can update own profile"
ON public.user_profiles FOR UPDATE TO authenticated
USING (auth.uid() = id) WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
ON public.user_profiles FOR INSERT TO authenticated
WITH CHECK (auth.uid() = id);
```

---

## ✅ Başarı Kontrolü

Tablo oluşturulduktan sonra:
- ✅ `user_profiles` tablosu görünmeli
- ✅ Profile oluşturma çalışmalı
- ✅ Hata mesajı kaybolmalı

---

## 💡 Not

Eğer hala hata alırsan:
1. Supabase Dashboard'da tabloyu kontrol et
2. SQL Editor'de hata var mı kontrol et
3. Uygulamayı yeniden başlat

