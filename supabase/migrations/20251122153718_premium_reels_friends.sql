-- Location: supabase/migrations/20251122153718_premium_reels_friends.sql
-- Schema Analysis: Existing tables - user_profiles, user_stories
-- Integration Type: Extension - Adding friends, reels, reactions functionality
-- Dependencies: user_profiles table

-- 1. Create ENUM types for new functionality
CREATE TYPE public.friendship_status AS ENUM ('pending', 'accepted', 'blocked');
CREATE TYPE public.reel_privacy AS ENUM ('public', 'friends', 'close_friends', 'private');
CREATE TYPE public.reaction_type AS ENUM ('like', 'love', 'fire', 'clap', 'laugh', 'wow');

-- 2. Create storage bucket for reels (video content)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'reels-content',
    'reels-content',
    false,
    104857600, -- 100MB for videos
    ARRAY['video/mp4', 'video/quicktime', 'video/webm', 'image/jpeg', 'image/png']
);

-- 3. Storage RLS policies for reels content
CREATE POLICY "users_upload_own_reels" ON storage.objects
FOR INSERT TO authenticated
WITH CHECK (
    bucket_id = 'reels-content' AND
    owner = auth.uid()
);

CREATE POLICY "users_view_reels" ON storage.objects
FOR SELECT TO authenticated
USING (bucket_id = 'reels-content');

CREATE POLICY "users_delete_own_reels" ON storage.objects
FOR DELETE TO authenticated
USING (
    bucket_id = 'reels-content' AND
    owner = auth.uid()
);

-- 4. Create friends/connections table
CREATE TABLE public.friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    friend_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    status public.friendship_status DEFAULT 'pending'::public.friendship_status,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    accepted_at TIMESTAMPTZ,
    CONSTRAINT no_self_friendship CHECK (user_id != friend_id)
);

-- 5. Create premium reels table (extends user_stories)
CREATE TABLE public.premium_reels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    video_url TEXT NOT NULL,
    thumbnail_url TEXT,
    title TEXT NOT NULL,
    description TEXT,
    duration INTEGER, -- in seconds
    privacy public.reel_privacy DEFAULT 'friends'::public.reel_privacy,
    view_count INTEGER DEFAULT 0,
    is_premium BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ DEFAULT (CURRENT_TIMESTAMP + INTERVAL '7 days')
);

-- 6. Create reel reactions table
CREATE TABLE public.reel_reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reel_id UUID NOT NULL REFERENCES public.premium_reels(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    reaction_type public.reaction_type NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(reel_id, user_id, reaction_type)
);

-- 7. Create reel comments table
CREATE TABLE public.reel_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reel_id UUID NOT NULL REFERENCES public.premium_reels(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    comment TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 8. Create indexes for performance
CREATE INDEX idx_friendships_user_id ON public.friendships(user_id);
CREATE INDEX idx_friendships_friend_id ON public.friendships(friend_id);
CREATE INDEX idx_friendships_status ON public.friendships(status);
CREATE INDEX idx_premium_reels_user_id ON public.premium_reels(user_id);
CREATE INDEX idx_premium_reels_created_at ON public.premium_reels(created_at);
CREATE INDEX idx_premium_reels_privacy ON public.premium_reels(privacy);
CREATE INDEX idx_reel_reactions_reel_id ON public.reel_reactions(reel_id);
CREATE INDEX idx_reel_reactions_user_id ON public.reel_reactions(user_id);
CREATE INDEX idx_reel_comments_reel_id ON public.reel_comments(reel_id);

-- 9. Enable RLS
ALTER TABLE public.friendships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.premium_reels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reel_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reel_comments ENABLE ROW LEVEL SECURITY;

-- 10. RLS Policies for friendships
CREATE POLICY "users_manage_own_friendships"
ON public.friendships
FOR ALL
TO authenticated
USING (user_id = auth.uid() OR friend_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- 11. RLS Policies for premium reels
CREATE POLICY "users_manage_own_reels"
ON public.premium_reels
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "users_view_friends_reels"
ON public.premium_reels
FOR SELECT
TO authenticated
USING (
    privacy = 'public'::public.reel_privacy OR
    user_id = auth.uid() OR
    (privacy = 'friends'::public.reel_privacy AND EXISTS (
        SELECT 1 FROM public.friendships f
        WHERE (f.user_id = auth.uid() AND f.friend_id = premium_reels.user_id)
           OR (f.friend_id = auth.uid() AND f.user_id = premium_reels.user_id)
        AND f.status = 'accepted'::public.friendship_status
    ))
);

-- 12. RLS Policies for reactions
CREATE POLICY "users_manage_own_reactions"
ON public.reel_reactions
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "users_view_all_reactions"
ON public.reel_reactions
FOR SELECT
TO authenticated
USING (true);

-- 13. RLS Policies for comments
CREATE POLICY "users_manage_own_comments"
ON public.reel_comments
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "users_view_all_comments"
ON public.reel_comments
FOR SELECT
TO authenticated
USING (true);

-- 14. Create function to get friend's reels
CREATE OR REPLACE FUNCTION public.get_friend_reels(friend_user_id UUID)
RETURNS TABLE(
    id UUID,
    user_id UUID,
    video_url TEXT,
    thumbnail_url TEXT,
    title TEXT,
    description TEXT,
    duration INTEGER,
    view_count INTEGER,
    reaction_count BIGINT,
    comment_count BIGINT,
    created_at TIMESTAMPTZ
)
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
    SELECT 
        pr.id,
        pr.user_id,
        pr.video_url,
        pr.thumbnail_url,
        pr.title,
        pr.description,
        pr.duration,
        pr.view_count,
        COUNT(DISTINCT rr.id) as reaction_count,
        COUNT(DISTINCT rc.id) as comment_count,
        pr.created_at
    FROM public.premium_reels pr
    LEFT JOIN public.reel_reactions rr ON pr.id = rr.reel_id
    LEFT JOIN public.reel_comments rc ON pr.id = rc.reel_id
    WHERE pr.user_id = friend_user_id
    AND pr.expires_at > CURRENT_TIMESTAMP
    AND (
        pr.privacy = 'public'::public.reel_privacy OR
        EXISTS (
            SELECT 1 FROM public.friendships f
            WHERE (f.user_id = auth.uid() AND f.friend_id = pr.user_id)
               OR (f.friend_id = auth.uid() AND f.user_id = pr.user_id)
            AND f.status = 'accepted'::public.friendship_status
        )
    )
    GROUP BY pr.id
    ORDER BY pr.created_at DESC;
$$;

-- 15. Mock data for friendships and reels
DO $$
DECLARE
    user1_id UUID;
    user2_id UUID;
    friendship_id UUID := gen_random_uuid();
    reel1_id UUID := gen_random_uuid();
    reel2_id UUID := gen_random_uuid();
BEGIN
    -- Get existing users
    SELECT id INTO user1_id FROM public.user_profiles LIMIT 1 OFFSET 0;
    SELECT id INTO user2_id FROM public.user_profiles LIMIT 1 OFFSET 1;

    IF user1_id IS NOT NULL AND user2_id IS NOT NULL THEN
        -- Create friendship
        INSERT INTO public.friendships (id, user_id, friend_id, status, accepted_at)
        VALUES (friendship_id, user1_id, user2_id, 'accepted'::public.friendship_status, CURRENT_TIMESTAMP);

        -- Create premium reels
        INSERT INTO public.premium_reels (id, user_id, video_url, thumbnail_url, title, description, duration, privacy, view_count)
        VALUES 
            (reel1_id, user1_id, 
             'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba', 
             'https://images.unsplash.com/photo-1682687220742-aba13b6e50ba',
             'Luxury Travel Experience', 
             'Exploring premium destinations around the world', 
             45, 
             'friends'::public.reel_privacy, 
             156),
            (reel2_id, user2_id, 
             'https://images.unsplash.com/photo-1682687221038-404670f09439',
             'https://images.unsplash.com/photo-1682687221038-404670f09439',
             'Premium Lifestyle Moments', 
             'Sharing luxury lifestyle and fashion', 
             38, 
             'public'::public.reel_privacy, 
             234);

        -- Create reactions
        INSERT INTO public.reel_reactions (reel_id, user_id, reaction_type)
        VALUES 
            (reel1_id, user2_id, 'love'::public.reaction_type),
            (reel2_id, user1_id, 'fire'::public.reaction_type);

        -- Create comments
        INSERT INTO public.reel_comments (reel_id, user_id, comment)
        VALUES 
            (reel1_id, user2_id, 'Amazing content! Love the premium quality'),
            (reel2_id, user1_id, 'This is absolutely stunning!');
    END IF;
END $$;