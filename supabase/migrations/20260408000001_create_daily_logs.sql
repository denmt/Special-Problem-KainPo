-- Extra food logs: FEL items added outside the planned meals
CREATE TABLE public.daily_food_logs (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id       UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    log_date         DATE NOT NULL DEFAULT CURRENT_DATE,
    meal_time        TEXT NOT NULL,
    food_exchange_id UUID REFERENCES public.food_exchanges(id),
    item_name        TEXT NOT NULL,
    group_name       TEXT NOT NULL,
    quantity         NUMERIC NOT NULL DEFAULT 1,
    measure          TEXT NOT NULL,
    calories         INTEGER NOT NULL DEFAULT 0,
    carbs_g          NUMERIC NOT NULL DEFAULT 0,
    protein_g        NUMERIC NOT NULL DEFAULT 0,
    fats_g           NUMERIC NOT NULL DEFAULT 0,
    created_at       TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Meal-plan recipe checks: which planned meals the user ate today
-- Composite PK: one row per (user, date, meal_time)
CREATE TABLE public.daily_meal_checks (
    profile_id UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    log_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    meal_time  TEXT NOT NULL,
    PRIMARY KEY (profile_id, log_date, meal_time)
);

-- Water glasses + milk servings per day
CREATE TABLE public.daily_totals (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id    UUID NOT NULL REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    log_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    water_glasses INTEGER NOT NULL DEFAULT 0,
    milk_servings NUMERIC NOT NULL DEFAULT 0,
    UNIQUE (profile_id, log_date)
);

ALTER TABLE public.daily_food_logs   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_meal_checks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_totals      ENABLE ROW LEVEL SECURITY;

CREATE POLICY "own_food_logs"    ON public.daily_food_logs
    USING (profile_id IN (SELECT id FROM public.user_profiles WHERE user_id = auth.uid()));

CREATE POLICY "own_meal_checks"  ON public.daily_meal_checks
    USING (profile_id IN (SELECT id FROM public.user_profiles WHERE user_id = auth.uid()));

CREATE POLICY "own_daily_totals" ON public.daily_totals
    USING (profile_id IN (SELECT id FROM public.user_profiles WHERE user_id = auth.uid()));
