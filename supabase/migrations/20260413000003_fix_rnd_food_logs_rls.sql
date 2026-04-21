-- Fix RND read access to daily_food_logs.
--
-- Old policy used rnd_has_connection_to_patient() which checks connection_requests.
-- New policy also allows access via patients.rnd_id (the permanent link set after
-- accepting a connection), so RNDs don't lose access if connection_requests are cleaned up.

DROP POLICY IF EXISTS "rnds_read_patient_food_logs" ON public.daily_food_logs;

CREATE POLICY "rnds_read_patient_food_logs"
    ON public.daily_food_logs
    FOR SELECT
    USING (
        patient_id IN (
            -- Via permanent rnd_id link (set when connection is accepted)
            SELECT p.id
            FROM   public.patients p
            JOIN   public.rnds r ON r.id = p.rnd_id
            WHERE  r.user_id = auth.uid()

            UNION

            -- Via connection_requests (pending or accepted)
            SELECT p.id
            FROM   public.patients p
            WHERE  public.rnd_has_connection_to_patient(p.id)
        )
    );
