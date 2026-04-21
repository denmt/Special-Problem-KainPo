-- Nutrition Education Articles table
CREATE TABLE public.nutrition_articles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    description TEXT,
    content TEXT,
    category TEXT NOT NULL DEFAULT 'General Nutrition',
    content_type TEXT NOT NULL DEFAULT 'article' CHECK (content_type IN ('article', 'infographic', 'video')),
    source TEXT NOT NULL,
    source_url TEXT,
    read_time TEXT,
    tags TEXT[] DEFAULT ARRAY[]::TEXT[],
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE public.nutrition_articles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Nutrition articles are publicly readable"
    ON public.nutrition_articles
    FOR SELECT
    USING (auth.role() = 'authenticated');

CREATE INDEX idx_nutrition_articles_category ON public.nutrition_articles (category);
