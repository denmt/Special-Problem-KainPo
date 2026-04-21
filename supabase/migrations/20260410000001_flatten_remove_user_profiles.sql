-- ─────────────────────────────────────────────────────────────────────────────
-- Full schema refactor: eliminate user_profiles
--
-- Before: auth.users → user_profiles → patients / rnds  (double-hop for identity)
-- After:  auth.users → patients (user_id)
--         auth.users → rnds     (user_id)
--
-- All biometrics and identity columns now live directly on patients / rnds.
-- Role is stored in auth.users.raw_user_meta_data->>'role' (set at signup).
-- No data migration needed — test data is cleared before this runs.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── 1. Drop all tables that depended on user_profiles (most-dependent first) ─

DROP TABLE IF EXISTS public.daily_food_logs    CASCADE;
DROP TABLE IF EXISTS public.daily_meal_checks  CASCADE;
DROP TABLE IF EXISTS public.daily_totals       CASCADE;
DROP TABLE IF EXISTS public.meal_plan_items    CASCADE;
DROP TABLE IF EXISTS public.meal_plans         CASCADE;
DROP TABLE IF EXISTS public.prescriptions      CASCADE;
DROP TABLE IF EXISTS public.connection_requests CASCADE;
DROP TABLE IF EXISTS public.patients           CASCADE;
DROP TABLE IF EXISTS public.rnds               CASCADE;
DROP TABLE IF EXISTS public.user_profiles      CASCADE;

-- Drop the user_role enum (no longer used — role lives in auth metadata)
DROP TYPE IF EXISTS public.user_role CASCADE;

-- ── 2. Recreate rnds (user_id directly to auth.users) ────────────────────────

CREATE TABLE public.rnds (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id        UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    first_name     TEXT NOT NULL DEFAULT '',
    last_name      TEXT NOT NULL DEFAULT '',
    license_number TEXT NOT NULL UNIQUE,
    clinic_name    TEXT,
    created_at     TIMESTAMPTZ DEFAULT NOW(),
    updated_at     TIMESTAMPTZ DEFAULT NOW()
);

-- ── 3. Recreate patients (user_id directly, all biometrics here) ─────────────

CREATE TABLE public.patients (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id              UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
    rnd_id               UUID REFERENCES public.rnds(id) ON DELETE SET NULL,
    first_name           TEXT NOT NULL DEFAULT '',
    last_name            TEXT NOT NULL DEFAULT '',
    date_of_birth        DATE,
    gender               TEXT CHECK (gender IN ('male', 'female')),
    height_cm            NUMERIC,
    weight_kg            NUMERIC,
    bmi                  NUMERIC,
    bmi_category         TEXT CHECK (bmi_category IN ('Underweight', 'Normal', 'Overweight', 'Obese')),
    food_allergies       TEXT[] DEFAULT ARRAY[]::TEXT[],
    dietary_preferences  TEXT[] DEFAULT ARRAY[]::TEXT[],
    activity_level       TEXT CHECK (activity_level IN ('bedrest', 'sedentary', 'light', 'moderate', 'very_active')),
    created_at           TIMESTAMPTZ DEFAULT NOW(),
    updated_at           TIMESTAMPTZ DEFAULT NOW()
);

-- ── 4. Recreate connection_requests (patient_id → patients.id) ───────────────

CREATE TABLE public.connection_requests (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    rnd_id     UUID NOT NULL REFERENCES public.rnds(id)     ON DELETE CASCADE,
    status     public.connection_status DEFAULT 'pending',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (patient_id, rnd_id)
);

-- ── 5. Recreate prescriptions ─────────────────────────────────────────────────

CREATE TABLE public.prescriptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id      UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    rnd_id          UUID NOT NULL REFERENCES public.rnds(id)     ON DELETE CASCADE,
    target_calories INTEGER NOT NULL,
    carbs_g         NUMERIC NOT NULL,
    protein_g       NUMERIC NOT NULL,
    fats_g          NUMERIC NOT NULL,
    valid_until     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ── 6. Recreate meal_plans ───────────────────────────────────────────────────

CREATE TABLE public.meal_plans (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id      UUID NOT NULL REFERENCES public.patients(id)     ON DELETE CASCADE,
    prescription_id UUID          REFERENCES public.prescriptions(id) ON DELETE SET NULL,
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ── 7. Recreate meal_plan_items ──────────────────────────────────────────────

CREATE TABLE public.meal_plan_items (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    meal_plan_id UUID NOT NULL REFERENCES public.meal_plans(id)    ON DELETE CASCADE,
    day_of_week  INTEGER CHECK (day_of_week BETWEEN 1 AND 7),
    meal_type    public.meal_time NOT NULL,
    recipe_id    UUID REFERENCES public.recipes(id)        ON DELETE CASCADE,
    food_exchange_id UUID REFERENCES public.food_exchanges(id) ON DELETE CASCADE,
    CONSTRAINT recipe_or_exchange CHECK (
        (recipe_id IS NOT NULL AND food_exchange_id IS NULL) OR
        (recipe_id IS NULL    AND food_exchange_id IS NOT NULL)
    ),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── 8. Recreate daily log tables (patient_id replaces profile_id) ────────────

CREATE TABLE public.daily_food_logs (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id       UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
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
    created_at       TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE public.daily_meal_checks (
    patient_id UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    log_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    meal_time  TEXT NOT NULL,
    PRIMARY KEY (patient_id, log_date, meal_time)
);

CREATE TABLE public.daily_totals (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id    UUID NOT NULL REFERENCES public.patients(id) ON DELETE CASCADE,
    log_date      DATE NOT NULL DEFAULT CURRENT_DATE,
    water_glasses INTEGER NOT NULL DEFAULT 0,
    milk_servings NUMERIC NOT NULL DEFAULT 0,
    UNIQUE (patient_id, log_date)
);

-- ── 9. Enable RLS on all new tables ─────────────────────────────────────────

ALTER TABLE public.rnds               ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patients            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.connection_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prescriptions       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plans          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_plan_items     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_food_logs     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_meal_checks   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_totals        ENABLE ROW LEVEL SECURITY;

-- ── 10. RLS Policies ─────────────────────────────────────────────────────────

-- patients: full self-management + RND read access
CREATE POLICY "patients_all_own"
    ON public.patients FOR ALL
    USING (auth.uid() = user_id);

CREATE POLICY "rnds_read_connected_patients"
    ON public.patients FOR SELECT
    USING (rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid()));

-- rnds: self-management + any authenticated user can search (for ConnectRndModal)
CREATE POLICY "rnds_all_own"
    ON public.rnds FOR ALL
    USING (auth.uid() = user_id);

CREATE POLICY "rnds_authenticated_search"
    ON public.rnds FOR SELECT
    USING (auth.uid() IS NOT NULL);

-- connection_requests: patients manage their own, RNDs manage theirs
CREATE POLICY "patients_manage_requests"
    ON public.connection_requests FOR ALL
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

CREATE POLICY "rnds_manage_requests"
    ON public.connection_requests FOR ALL
    USING (rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid()));

-- prescriptions
CREATE POLICY "patients_read_prescriptions"
    ON public.prescriptions FOR SELECT
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

CREATE POLICY "rnds_manage_prescriptions"
    ON public.prescriptions FOR ALL
    USING (rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid()));

-- meal_plans
CREATE POLICY "patients_manage_meal_plans"
    ON public.meal_plans FOR ALL
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

CREATE POLICY "rnds_read_patient_meal_plans"
    ON public.meal_plans FOR SELECT
    USING (patient_id IN (
        SELECT p.id FROM public.patients p
        WHERE p.rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
    ));

-- meal_plan_items
CREATE POLICY "patients_manage_plan_items"
    ON public.meal_plan_items FOR ALL
    USING (meal_plan_id IN (
        SELECT mp.id FROM public.meal_plans mp
        WHERE mp.patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid())
    ));

CREATE POLICY "rnds_read_plan_items"
    ON public.meal_plan_items FOR SELECT
    USING (meal_plan_id IN (
        SELECT mp.id FROM public.meal_plans mp
        JOIN public.patients p ON p.id = mp.patient_id
        WHERE p.rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid())
    ));

-- daily_food_logs
CREATE POLICY "patients_manage_food_logs"
    ON public.daily_food_logs FOR ALL
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

-- daily_meal_checks
CREATE POLICY "patients_manage_meal_checks"
    ON public.daily_meal_checks FOR ALL
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

-- daily_totals
CREATE POLICY "patients_manage_daily_totals"
    ON public.daily_totals FOR ALL
    USING (patient_id IN (SELECT id FROM public.patients WHERE user_id = auth.uid()));

-- ── 11. Update handle_new_user trigger ───────────────────────────────────────
-- For patients: create a minimal row immediately so RLS works from first login.
-- For RNDs:     the app creates the rnds row after signup (needs license_number).

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  IF COALESCE(NEW.raw_user_meta_data->>'role', 'patient') = 'patient' THEN
    INSERT INTO public.patients (user_id, first_name, last_name)
    VALUES (
      NEW.id,
      COALESCE(NEW.raw_user_meta_data->>'first_name', ''),
      COALESCE(NEW.raw_user_meta_data->>'last_name', '')
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
