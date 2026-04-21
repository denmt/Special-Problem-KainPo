-- ─────────────────────────────────────────────────────────────────────────────
-- Comprehensive RLS policies
-- Covers all tables that had RLS enabled but missing INSERT/UPDATE/DELETE rules.
-- ─────────────────────────────────────────────────────────────────────────────

-- ─── user_profiles ───────────────────────────────────────────────────────────
-- INSERT: users can create their own profile during onboarding / auth trigger
CREATE POLICY "users_insert_own_profile" ON public.user_profiles
    FOR INSERT
    WITH CHECK (user_id = auth.uid());

-- ─── rnds ────────────────────────────────────────────────────────────────────
-- RNDs can insert and update their own record (onboarding + edit-profile)
CREATE POLICY "rnds_manage_own" ON public.rnds
    FOR ALL
    USING (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

-- ─── patients ────────────────────────────────────────────────────────────────
-- Patients can insert, read and update their own record
CREATE POLICY "patients_own_record" ON public.patients
    FOR ALL
    USING (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

-- RNDs can read patients they are connected to (accepted requests)
CREATE POLICY "rnds_read_connected_patients" ON public.patients
    FOR SELECT
    USING (
        profile_id IN (
            SELECT cr.patient_profile_id
            FROM   public.connection_requests cr
            JOIN   public.rnds r              ON r.id         = cr.rnd_id
            JOIN   public.user_profiles up    ON up.id        = r.profile_id
            WHERE  up.user_id = auth.uid()
              AND  cr.status  = 'accepted'
        )
    );

-- ─── prescriptions ───────────────────────────────────────────────────────────
-- Patients can read their own prescriptions
CREATE POLICY "patients_read_prescriptions" ON public.prescriptions
    FOR SELECT
    USING (
        patient_id IN (
            SELECT p.id
            FROM   public.patients p
            JOIN   public.user_profiles up ON up.id = p.profile_id
            WHERE  up.user_id = auth.uid()
        )
    );

-- RNDs can manage (create / read / update) prescriptions for their patients
CREATE POLICY "rnds_manage_prescriptions" ON public.prescriptions
    FOR ALL
    USING (
        rnd_id IN (
            SELECT r.id
            FROM   public.rnds r
            JOIN   public.user_profiles up ON up.id = r.profile_id
            WHERE  up.user_id = auth.uid()
        )
    );

-- ─── recipes ─────────────────────────────────────────────────────────────────
-- All authenticated users can read recipes (reference data)
CREATE POLICY "recipes_authenticated_read" ON public.recipes
    FOR SELECT
    USING (auth.uid() IS NOT NULL);

-- ─── recipe_ingredients ──────────────────────────────────────────────────────
-- All authenticated users can read (reference data)
CREATE POLICY "recipe_ingredients_authenticated_read" ON public.recipe_ingredients
    FOR SELECT
    USING (auth.uid() IS NOT NULL);

-- ─── meal_plans ──────────────────────────────────────────────────────────────
-- Patients can manage their own meal plans (existing SELECT policy stays; this
-- adds INSERT / UPDATE so frontend generation + saving works)
CREATE POLICY "patients_manage_own_meal_plans" ON public.meal_plans
    FOR ALL
    USING (
        patient_id IN (
            SELECT p.id
            FROM   public.patients p
            JOIN   public.user_profiles up ON up.id = p.profile_id
            WHERE  up.user_id = auth.uid()
        )
    );

-- RNDs can read meal plans for their connected patients
CREATE POLICY "rnds_read_patient_meal_plans" ON public.meal_plans
    FOR SELECT
    USING (
        patient_id IN (
            SELECT p.id
            FROM   public.patients p
            JOIN   public.connection_requests cr ON cr.patient_profile_id = p.profile_id
            JOIN   public.rnds r           ON r.id      = cr.rnd_id
            JOIN   public.user_profiles up ON up.id     = r.profile_id
            WHERE  up.user_id = auth.uid()
              AND  cr.status  = 'accepted'
        )
    );

-- ─── meal_plan_items ─────────────────────────────────────────────────────────
-- Patients can manage items in their own plans
-- (existing SELECT policy stays; this adds INSERT/UPDATE/DELETE for swap/save)
CREATE POLICY "patients_manage_own_plan_items" ON public.meal_plan_items
    FOR ALL
    USING (
        meal_plan_id IN (
            SELECT mp.id
            FROM   public.meal_plans mp
            JOIN   public.patients p       ON p.id      = mp.patient_id
            JOIN   public.user_profiles up ON up.id     = p.profile_id
            WHERE  up.user_id = auth.uid()
        )
    );

-- RNDs can read plan items for connected patients
CREATE POLICY "rnds_read_patient_plan_items" ON public.meal_plan_items
    FOR SELECT
    USING (
        meal_plan_id IN (
            SELECT mp.id
            FROM   public.meal_plans mp
            JOIN   public.patients p       ON p.id      = mp.patient_id
            JOIN   public.connection_requests cr ON cr.patient_profile_id = p.profile_id
            JOIN   public.rnds r           ON r.id      = cr.rnd_id
            JOIN   public.user_profiles up ON up.id     = r.profile_id
            WHERE  up.user_id = auth.uid()
              AND  cr.status  = 'accepted'
        )
    );

-- ─── daily_food_logs ─────────────────────────────────────────────────────────
-- The existing USING-only policy covers SELECT; add explicit INSERT + DELETE
CREATE POLICY "own_food_logs_insert" ON public.daily_food_logs
    FOR INSERT
    WITH CHECK (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "own_food_logs_delete" ON public.daily_food_logs
    FOR DELETE
    USING (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

-- ─── daily_meal_checks ───────────────────────────────────────────────────────
CREATE POLICY "own_meal_checks_insert" ON public.daily_meal_checks
    FOR INSERT
    WITH CHECK (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "own_meal_checks_delete" ON public.daily_meal_checks
    FOR DELETE
    USING (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

-- ─── daily_totals ────────────────────────────────────────────────────────────
CREATE POLICY "own_daily_totals_insert" ON public.daily_totals
    FOR INSERT
    WITH CHECK (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );

CREATE POLICY "own_daily_totals_update" ON public.daily_totals
    FOR UPDATE
    USING (
        profile_id IN (
            SELECT id FROM public.user_profiles WHERE user_id = auth.uid()
        )
    );
