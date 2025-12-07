-- Location: supabase/migrations/20241029125651_user_profiles_with_auth.sql
-- Schema Analysis: No existing schema detected - creating new database from scratch
-- Integration Type: Auth-enabled user profile system
-- Dependencies: Supabase auth system (auth.users)

-- 1. Types and Core Tables
CREATE TYPE public.user_role AS ENUM ('admin', 'user', 'moderator');
CREATE TYPE public.profile_visibility AS ENUM ('public', 'contacts_only', 'private');
CREATE TYPE public.profile_status AS ENUM ('active', 'inactive', 'suspended', 'pending');
CREATE TYPE public.language_proficiency AS ENUM ('beginner', 'intermediate', 'fluent', 'native');

-- Critical intermediary table for user profiles  
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    username TEXT UNIQUE NOT NULL,
    bio TEXT,
    avatar_url TEXT,
    role public.user_role DEFAULT 'user'::public.user_role,
    profile_visibility public.profile_visibility DEFAULT 'public'::public.profile_visibility,
    status public.profile_status DEFAULT 'active'::public.profile_status,
    date_of_birth DATE,
    location TEXT,
    website_url TEXT,
    is_online BOOLEAN DEFAULT false,
    last_seen TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    call_count INTEGER DEFAULT 0,
    total_call_minutes INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- User language expertise table
CREATE TABLE public.user_languages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    language_code TEXT NOT NULL,
    language_name TEXT NOT NULL,
    proficiency public.language_proficiency NOT NULL,
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, language_code)
);

-- Random matching system for Azar-like functionality
CREATE TABLE public.user_matching_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    preferred_languages TEXT[] DEFAULT ARRAY[]::TEXT[],
    age_range_min INTEGER DEFAULT 18,
    age_range_max INTEGER DEFAULT 99,
    location_radius INTEGER DEFAULT 50, -- in kilometers
    gender_preference TEXT DEFAULT 'any',
    available_for_matching BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id)
);

-- Call history for matching and profile stats
CREATE TABLE public.call_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    caller_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    receiver_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    duration_minutes INTEGER DEFAULT 0,
    translation_quality_rating INTEGER CHECK (translation_quality_rating BETWEEN 1 AND 5),
    caller_rating INTEGER CHECK (caller_rating BETWEEN 1 AND 5),
    receiver_rating INTEGER CHECK (receiver_rating BETWEEN 1 AND 5),
    from_language TEXT,
    to_language TEXT,
    call_ended_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 2. Essential Indexes for Performance
CREATE INDEX idx_user_profiles_username ON public.user_profiles(username);
CREATE INDEX idx_user_profiles_status ON public.user_profiles(status);
CREATE INDEX idx_user_profiles_visibility ON public.user_profiles(profile_visibility);
CREATE INDEX idx_user_profiles_online ON public.user_profiles(is_online);
CREATE INDEX idx_user_languages_user_id ON public.user_languages(user_id);
CREATE INDEX idx_user_languages_language_code ON public.user_languages(language_code);
CREATE INDEX idx_user_matching_preferences_user_id ON public.user_matching_preferences(user_id);
CREATE INDEX idx_user_matching_preferences_available ON public.user_matching_preferences(available_for_matching);
CREATE INDEX idx_call_history_caller_id ON public.call_history(caller_id);
CREATE INDEX idx_call_history_receiver_id ON public.call_history(receiver_id);
CREATE INDEX idx_call_history_created_at ON public.call_history(created_at);

-- 3. Storage Bucket for Profile Images (Public)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'profile-images',
    'profile-images',
    true,
    5242880, -- 5MB limit
    ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/jpg']
);

-- 4. RLS Setup
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_languages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_matching_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.call_history ENABLE ROW LEVEL SECURITY;

-- 5. RLS Policies - Following Pattern 1 for core user tables
-- Pattern 1: Core user table (user_profiles) - Simple only, no functions
CREATE POLICY "users_manage_own_user_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Pattern 4: Public read for profiles with visibility settings
CREATE POLICY "public_can_view_public_profiles"
ON public.user_profiles
FOR SELECT
TO public
USING (
    profile_visibility = 'public'::public.profile_visibility 
    AND status = 'active'::public.profile_status
);

-- Pattern 2: Simple user ownership for user languages
CREATE POLICY "users_manage_own_languages"
ON public.user_languages
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 2: Simple user ownership for matching preferences
CREATE POLICY "users_manage_own_matching_preferences"
ON public.user_matching_preferences
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 2: Users can see their own call history
CREATE POLICY "users_view_own_call_history"
ON public.call_history
FOR SELECT
TO authenticated
USING (caller_id = auth.uid() OR receiver_id = auth.uid());

-- Pattern 2: Users can create call records they participate in
CREATE POLICY "users_create_call_history"
ON public.call_history
FOR INSERT
TO authenticated
WITH CHECK (caller_id = auth.uid() OR receiver_id = auth.uid());

-- RLS Policies for Storage Objects (Profile Images)
CREATE POLICY "public_can_view_profile_images"
ON storage.objects
FOR SELECT
TO public
USING (bucket_id = 'profile-images');

CREATE POLICY "authenticated_users_upload_profile_images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'profile-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
);

CREATE POLICY "users_update_own_profile_images"
ON storage.objects
FOR UPDATE
TO authenticated
USING (bucket_id = 'profile-images' AND owner = auth.uid())
WITH CHECK (bucket_id = 'profile-images' AND owner = auth.uid());

CREATE POLICY "users_delete_own_profile_images"
ON storage.objects
FOR DELETE
TO authenticated
USING (bucket_id = 'profile-images' AND owner = auth.uid());

-- 6. Functions for automatic profile creation and updates
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO public.user_profiles (
    id, 
    email, 
    full_name, 
    username,
    role
  )
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'username', 'user_' || substr(NEW.id::text, 1, 8)),
    COALESCE((NEW.raw_user_meta_data->>'role')::public.user_role, 'user'::public.user_role)
  );
  
  -- Create default matching preferences
  INSERT INTO public.user_matching_preferences (user_id)
  VALUES (NEW.id);
  
  RETURN NEW;
END;
$$;

-- Function to update user's last seen and online status
CREATE OR REPLACE FUNCTION public.update_user_last_seen()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE public.user_profiles
  SET 
    last_seen = CURRENT_TIMESTAMP,
    is_online = true,
    updated_at = CURRENT_TIMESTAMP
  WHERE id = auth.uid();
  
  RETURN NEW;
END;
$$;

-- Function to get random users for matching (Azar-like functionality)
CREATE OR REPLACE FUNCTION public.get_random_matches(
  match_count INTEGER DEFAULT 10
)
RETURNS TABLE(
  user_id UUID,
  username TEXT,
  full_name TEXT,
  avatar_url TEXT,
  location TEXT,
  languages TEXT[],
  is_online BOOLEAN
)
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    up.id,
    up.username,
    up.full_name,
    up.avatar_url,
    up.location,
    ARRAY_AGG(ul.language_name) AS languages,
    up.is_online
  FROM public.user_profiles up
  LEFT JOIN public.user_languages ul ON up.id = ul.user_id
  JOIN public.user_matching_preferences ump ON up.id = ump.user_id
  WHERE 
    up.id != auth.uid()
    AND up.status = 'active'::public.profile_status
    AND up.profile_visibility != 'private'::public.profile_visibility
    AND ump.available_for_matching = true
  GROUP BY up.id, up.username, up.full_name, up.avatar_url, up.location, up.is_online
  ORDER BY RANDOM()
  LIMIT match_count;
END;
$$;

-- Trigger for new user creation
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 7. Mock Data for Testing
DO $$
DECLARE
    user1_id UUID := gen_random_uuid();
    user2_id UUID := gen_random_uuid();
    user3_id UUID := gen_random_uuid();
BEGIN
    -- Create test auth users with required fields
    INSERT INTO auth.users (
        id, instance_id, aud, role, email, encrypted_password, email_confirmed_at,
        created_at, updated_at, raw_user_meta_data, raw_app_meta_data,
        is_sso_user, is_anonymous, confirmation_token, confirmation_sent_at,
        recovery_token, recovery_sent_at, email_change_token_new, email_change,
        email_change_sent_at, email_change_token_current, email_change_confirm_status,
        reauthentication_token, reauthentication_sent_at, phone, phone_change,
        phone_change_token, phone_change_sent_at
    ) VALUES
        (user1_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'alex@callalo.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Alex Johnson", "username": "alex_j"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user2_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'maria@callalo.com', crypt('password123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Maria Rodriguez", "username": "maria_r"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null),
        (user3_id, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated',
         'test@callalo.com', crypt('demo123', gen_salt('bf', 10)), now(), now(), now(),
         '{"full_name": "Demo User", "username": "demo_user"}'::jsonb, '{"provider": "email", "providers": ["email"]}'::jsonb,
         false, false, '', null, '', null, '', '', null, '', 0, '', null, null, '', '', null);

    -- Add language expertise for test users
    INSERT INTO public.user_languages (user_id, language_code, language_name, proficiency, is_primary) VALUES
        (user1_id, 'en', 'English', 'native', true),
        (user1_id, 'es', 'Spanish', 'intermediate', false),
        (user2_id, 'es', 'Spanish', 'native', true),
        (user2_id, 'en', 'English', 'fluent', false),
        (user3_id, 'en', 'English', 'native', true),
        (user3_id, 'fr', 'French', 'beginner', false);

    -- Sample call history
    INSERT INTO public.call_history (caller_id, receiver_id, duration_minutes, translation_quality_rating, caller_rating, receiver_rating, from_language, to_language) VALUES
        (user1_id, user2_id, 15, 4, 5, 4, 'English', 'Spanish'),
        (user2_id, user3_id, 8, 5, 4, 5, 'Spanish', 'English'),
        (user3_id, user1_id, 22, 3, 4, 3, 'English', 'Spanish');

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key error: %', SQLERRM;
    WHEN unique_violation THEN
        RAISE NOTICE 'Unique constraint error: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;