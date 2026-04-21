-- ─────────────────────────────────────────────────────────────────────────────
-- Fix RLS: RNDs need to read patients they have ANY connection request with
-- (not just accepted ones where rnd_id is already set), and update rnd_id.
-- ─────────────────────────────────────────────────────────────────────────────

-- 1. Allow RNDs to read any patient they have a connection request with
--    (pending OR accepted) — needed to show names in pending requests list
DROP POLICY IF EXISTS "rnds_read_connected_patients" ON public.patients;

CREATE POLICY "rnds_read_connected_patients"
    ON public.patients FOR SELECT
    USING (
        id IN (
            SELECT cr.patient_id
            FROM public.connection_requests cr
            INNER JOIN public.rnds r ON r.id = cr.rnd_id
            WHERE r.user_id = auth.uid()
        )
    );

-- 2. Allow RNDs to set rnd_id on patients whose accepted request they own
CREATE POLICY "rnds_update_patient_rnd_id"
    ON public.patients FOR UPDATE
    USING (
        id IN (
            SELECT cr.patient_id
            FROM public.connection_requests cr
            INNER JOIN public.rnds r ON r.id = cr.rnd_id
            WHERE r.user_id = auth.uid()
              AND cr.status = 'accepted'
        )
    )
    WITH CHECK (true);
