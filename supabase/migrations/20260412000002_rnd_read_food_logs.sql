-- ─────────────────────────────────────────────────────────────────────────────
-- Allow RNDs to read food logs of their connected patients.
--
-- The daily/weekly tabs on the patient record screen call:
--   SELECT * FROM daily_food_logs WHERE patient_id = $id
-- from the RND's session. Without this policy the query returns nothing.
-- ─────────────────────────────────────────────────────────────────────────────

DROP POLICY IF EXISTS "rnds_read_patient_food_logs" ON public.daily_food_logs;

CREATE POLICY "rnds_read_patient_food_logs"
    ON public.daily_food_logs
    FOR SELECT
    USING (
        patient_id IN (
            SELECT p.id
            FROM   public.patients p
            WHERE  public.rnd_has_connection_to_patient(p.id)
        )
    );
