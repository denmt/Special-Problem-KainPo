-- ─────────────────────────────────────────────────────────────────────────────
-- Fix: Infinite RLS recursion between patients ↔ connection_requests
--
-- Problem:
--   "rnds_read_connected_patients" on patients  → reads connection_requests
--   "patients_manage_requests"   on connection_requests → reads patients
--   → infinite loop → PostgREST 500
--
-- Fix:
--   Create a SECURITY DEFINER function to check RND↔patient connections.
--   SECURITY DEFINER bypasses RLS on connection_requests, breaking the cycle.
--   Also drop any stale policies that reference the old profile_id column.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Helper function (bypasses RLS on connection_requests) ────────────────────

CREATE OR REPLACE FUNCTION public.rnd_has_connection_to_patient(p_patient_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM   public.connection_requests cr
    JOIN   public.rnds r ON r.id = cr.rnd_id
    WHERE  cr.patient_id = p_patient_id
      AND  r.user_id = auth.uid()
  );
$$;

-- ── Drop ALL existing policies on patients (old and new) ─────────────────────

DROP POLICY IF EXISTS "patients_all_own"              ON public.patients;
DROP POLICY IF EXISTS "patients_own_record"            ON public.patients;
DROP POLICY IF EXISTS "rnds_read_connected_patients"   ON public.patients;
DROP POLICY IF EXISTS "rnds_update_patient_rnd_id"     ON public.patients;
DROP POLICY IF EXISTS "rnds_link_patient"              ON public.patients;

-- ── Recreate patients policies ───────────────────────────────────────────────

-- Patients can do everything on their own row
CREATE POLICY "patients_all_own"
    ON public.patients FOR ALL
    USING (auth.uid() = user_id);

-- RNDs can read ANY patient they have a connection request with (pending or accepted)
-- Uses SECURITY DEFINER function → no recursion
CREATE POLICY "rnds_read_connected_patients"
    ON public.patients FOR SELECT
    USING (public.rnd_has_connection_to_patient(id));

-- RNDs can update (set rnd_id on) patients with accepted requests
CREATE POLICY "rnds_update_patient_rnd_id"
    ON public.patients FOR UPDATE
    USING  (public.rnd_has_connection_to_patient(id))
    WITH CHECK (true);

-- ── Drop ALL existing policies on rnds ───────────────────────────────────────

DROP POLICY IF EXISTS "rnds_all_own"               ON public.rnds;
DROP POLICY IF EXISTS "rnds_manage_own"             ON public.rnds;
DROP POLICY IF EXISTS "rnds_authenticated_search"   ON public.rnds;

-- ── Recreate rnds policies ───────────────────────────────────────────────────

CREATE POLICY "rnds_all_own"
    ON public.rnds FOR ALL
    USING (auth.uid() = user_id);

CREATE POLICY "rnds_authenticated_search"
    ON public.rnds FOR SELECT
    USING (auth.uid() IS NOT NULL);

-- ── Drop ALL existing policies on connection_requests ────────────────────────

DROP POLICY IF EXISTS "patients_manage_requests"         ON public.connection_requests;
DROP POLICY IF EXISTS "rnds_manage_requests"             ON public.connection_requests;
DROP POLICY IF EXISTS "rnds_read_connection_requests"    ON public.connection_requests;
DROP POLICY IF EXISTS "rnds_update_connection_requests"  ON public.connection_requests;

-- ── Recreate connection_requests policies ────────────────────────────────────

-- Patients manage their own connection requests
CREATE POLICY "patients_manage_requests"
    ON public.connection_requests FOR ALL
    USING (patient_id IN (
        SELECT id FROM public.patients WHERE user_id = auth.uid()
    ));

-- RNDs manage connection requests addressed to them
CREATE POLICY "rnds_manage_requests"
    ON public.connection_requests FOR ALL
    USING (rnd_id IN (
        SELECT id FROM public.rnds WHERE user_id = auth.uid()
    ));

-- ── Drop stale policies that reference removed tables / columns ───────────────

-- These reference profile_id or user_profiles which no longer exist
DROP POLICY IF EXISTS "users_read_any_profile"     ON public.user_profiles;
DROP POLICY IF EXISTS "users_insert_own_profile"   ON public.user_profiles;
DROP POLICY IF EXISTS "own_food_logs_insert"        ON public.daily_food_logs;
DROP POLICY IF EXISTS "own_food_logs_delete"        ON public.daily_food_logs;
DROP POLICY IF EXISTS "own_meal_checks_insert"      ON public.daily_meal_checks;
DROP POLICY IF EXISTS "own_meal_checks_delete"      ON public.daily_meal_checks;
DROP POLICY IF EXISTS "own_daily_totals_insert"     ON public.daily_totals;
DROP POLICY IF EXISTS "own_daily_totals_update"     ON public.daily_totals;
DROP POLICY IF EXISTS "patients_read_prescriptions" ON public.prescriptions;
DROP POLICY IF EXISTS "rnds_manage_prescriptions"   ON public.prescriptions;
DROP POLICY IF EXISTS "patients_manage_own_meal_plans"  ON public.meal_plans;
DROP POLICY IF EXISTS "rnds_read_patient_meal_plans"    ON public.meal_plans;
DROP POLICY IF EXISTS "patients_manage_own_plan_items"  ON public.meal_plan_items;
DROP POLICY IF EXISTS "rnds_read_patient_plan_items"    ON public.meal_plan_items;

-- ── Recreate clean policies for the other tables ─────────────────────────────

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
