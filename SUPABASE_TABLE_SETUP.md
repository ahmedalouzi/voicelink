# 🔧 Supabase Tablo Kurulumu

## ⚠️ Önemli: `user_profiles` Tablosu Eksik

Uygulama şu anda `user_profiles` tablosunu otomatik oluşturmaya çalışıyor, ancak Supabase'de tablo yoksa hata verebilir.

## ✅ Çözüm 1: Kod Otomatik Oluşturuyor (Önerilen)

Kod artık otomatik olarak profile oluşturuyor. Eğer hala hata alıyorsan, Supabase'de tabloyu manuel oluştur.

## 🔧 Çözüm 2: Supabase Dashboard'da Tablo Oluştur

### Adım 1: Supabase Dashboard'a Git
1. https://yiqrgdlinvwlsriiukzr.supabase.co adresine git
2. SQL Editor'ü aç

### Adım 2: Tabloyu Oluştur

Aşağıdaki SQL'i çalıştır:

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

-- Policy: Users can view all profiles
CREATE POLICY "Users can view profiles"
ON public.user_profiles
FOR SELECT
TO authenticated
USING (true);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
ON public.user_profiles
FOR UPDATE
TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

-- Policy: Users can insert their own profile
CREATE POLICY "Users can insert own profile"
ON public.user_profiles
FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = id);
```

### Adım 3: user_languages Tablosu (Opsiyonel)

Eğer dil özelliklerini kullanacaksan:

```sql
CREATE TABLE IF NOT EXISTS public.user_languages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    language_code TEXT NOT NULL,
    language_name TEXT NOT NULL,
    proficiency TEXT DEFAULT 'intermediate',
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, language_code)
);

ALTER TABLE public.user_languages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can manage own languages"
ON public.user_languages
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());
```

## ✅ Test Et

Tablo oluşturulduktan sonra:
1. Uygulamayı yeniden başlat
2. Profile oluşturmayı tekrar dene
3. Artık çalışmalı! 🎉

