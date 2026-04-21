-- ─────────────────────────────────────────────────────────────────────────────
-- Allow RNDs to write rnd_id onto a patient's row after accepting a request.
--
-- Problem:
--   When the RND accepts a connection request the app runs:
--     UPDATE patients SET rnd_id = $rndId WHERE id = $patientId
--   This fails silently because no UPDATE policy existed for RNDs on patients.
--   Result: patients.rnd_id stays NULL → profile shows "No RND Connected".
--
-- Fix:
--   1. Ensure the SECURITY DEFINER helper exists (breaks RLS recursion).
--   2. Add an UPDATE policy that lets an RND write to any patient row where
--      a connection_request (any status) links them — checked via the helper
--      function to avoid the circular reference between patients ↔ connection_requests.
-- ─────────────────────────────────────────────────────────────────────────────

-- ── 1. (Re)create the SECURITY DEFINER helper ────────────────────────────────
--    Safe to run even if it already exists — OR REPLACE is idempotent.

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
      AND  r.user_id     = auth.uid()
  );
$$;

-- ── 2. Drop then recreate the UPDATE policy on patients ───────────────────────

DROP POLICY IF EXISTS "rnds_update_patient_rnd_id" ON public.patients;
DROP POLICY IF EXISTS "rnds_link_patient"           ON public.patients;

CREATE POLICY "rnds_update_patient_rnd_id"
    ON public.patients
    FOR UPDATE
    USING     (public.rnd_has_connection_to_patient(id))
    WITH CHECK (true);
