-- Location: supabase/migrations/20251119194823_user_stories.sql
-- Schema Analysis: Existing schema has user_profiles, call_history tables
-- Integration Type: Addition - New stories feature
-- Dependencies: user_profiles table

-- ============================================================================
-- USER STORIES MODULE
-- ============================================================================

-- 1. Create story status enum
CREATE TYPE public.story_status AS ENUM ('active', 'expired', 'deleted');

-- 2. Create user_stories table
CREATE TABLE public.user_stories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    media_url TEXT NOT NULL,
    media_type TEXT NOT NULL CHECK (media_type IN ('image', 'video')),
    caption TEXT,
    status public.story_status DEFAULT 'active'::public.story_status,
    views_count INTEGER DEFAULT 0,
    expires_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Create story_views table to track who viewed each story
CREATE TABLE public.story_views (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    story_id UUID REFERENCES public.user_stories(id) ON DELETE CASCADE NOT NULL,
    viewer_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE NOT NULL,
    viewed_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(story_id, viewer_id)
);

-- 4. Create indexes for performance
CREATE INDEX idx_user_stories_user_id ON public.user_stories(user_id);
CREATE INDEX idx_user_stories_status ON public.user_stories(status);
CREATE INDEX idx_user_stories_expires_at ON public.user_stories(expires_at);
CREATE INDEX idx_user_stories_created_at ON public.user_stories(created_at DESC);
CREATE INDEX idx_story_views_story_id ON public.story_views(story_id);
CREATE INDEX idx_story_views_viewer_id ON public.story_views(viewer_id);

-- 5. Enable RLS
ALTER TABLE public.user_stories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.story_views ENABLE ROW LEVEL SECURITY;

-- 6. RLS Policies for user_stories

-- Pattern 2: Simple user ownership for creating/managing own stories
CREATE POLICY "users_manage_own_stories"
ON public.user_stories
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Pattern 4: Public read access for active, non-expired stories
CREATE POLICY "users_view_active_stories"
ON public.user_stories
FOR SELECT
TO authenticated
USING (
    status = 'active'::public.story_status 
    AND expires_at > CURRENT_TIMESTAMP
);

-- 7. RLS Policies for story_views

-- Users can view their own story views
CREATE POLICY "users_view_own_story_views"
ON public.story_views
FOR SELECT
TO authenticated
USING (viewer_id = auth.uid());

-- Users can create views for any active story
CREATE POLICY "users_create_story_views"
ON public.story_views
FOR INSERT
TO authenticated
WITH CHECK (viewer_id = auth.uid());

-- 8. Function to auto-expire stories
CREATE OR REPLACE FUNCTION public.expire_old_stories()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    UPDATE public.user_stories
    SET status = 'expired'::public.story_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE status = 'active'::public.story_status
    AND expires_at <= CURRENT_TIMESTAMP;
END;
$$;

-- 9. Function to increment story views count
CREATE OR REPLACE FUNCTION public.increment_story_views()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    UPDATE public.user_stories
    SET views_count = views_count + 1,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.story_id;
    RETURN NEW;
END;
$$;

-- 10. Trigger to auto-increment views when someone views a story
CREATE TRIGGER trigger_increment_story_views
AFTER INSERT ON public.story_views
FOR EACH ROW
EXECUTE FUNCTION public.increment_story_views();

-- 11. Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.update_story_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- 12. Trigger for auto-updating updated_at
CREATE TRIGGER trigger_update_user_stories_timestamp
BEFORE UPDATE ON public.user_stories
FOR EACH ROW
EXECUTE FUNCTION public.update_story_timestamp();

-- 13. Mock data for stories
DO $$
DECLARE
    existing_user_ids UUID[];
    user_id1 UUID;
    user_id2 UUID;
    story_id1 UUID := gen_random_uuid();
    story_id2 UUID := gen_random_uuid();
    story_id3 UUID := gen_random_uuid();
BEGIN
    -- Get existing user IDs
    SELECT ARRAY_AGG(id) INTO existing_user_ids FROM public.user_profiles LIMIT 2;
    
    IF array_length(existing_user_ids, 1) >= 2 THEN
        user_id1 := existing_user_ids[1];
        user_id2 := existing_user_ids[2];
        
        -- Create sample stories (24 hour expiration)
        INSERT INTO public.user_stories (id, user_id, media_url, media_type, caption, expires_at)
        VALUES
            (story_id1, user_id1, 'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba', 'image', 'Enjoying the sunset today!', CURRENT_TIMESTAMP + INTERVAL '24 hours'),
            (story_id2, user_id1, 'https://images.unsplash.com/photo-1682687221038-404cb8830901', 'image', 'Coffee time', CURRENT_TIMESTAMP + INTERVAL '24 hours'),
            (story_id3, user_id2, 'https://images.unsplash.com/photo-1682687220063-4742bd7fd538', 'image', 'Great day at the beach!', CURRENT_TIMESTAMP + INTERVAL '24 hours');
        
        -- Create sample views
        INSERT INTO public.story_views (story_id, viewer_id)
        VALUES
            (story_id1, user_id2),
            (story_id3, user_id1);
    ELSE
        RAISE NOTICE 'Not enough users found. Create users first before adding stories.';
    END IF;
END $$;