-- ─────────────────────────────────────────────────────────────────────────────
-- RND Patient Notes
-- Private clinical journal for the RND — patients cannot see these.
-- Used to record targets, M&E observations, and follow-up reminders.
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.rnd_patient_notes (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID        NOT NULL REFERENCES public.patients(id)  ON DELETE CASCADE,
    rnd_id     UUID        NOT NULL REFERENCES public.rnds(id)      ON DELETE CASCADE,
    content    TEXT        NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.rnd_patient_notes ENABLE ROW LEVEL SECURITY;

-- Only the RND who wrote the notes can access them — patients cannot read these
CREATE POLICY "rnds_manage_own_notes"
    ON public.rnd_patient_notes FOR ALL
    USING (rnd_id IN (SELECT id FROM public.rnds WHERE user_id = auth.uid()));

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS rnd_patient_notes_updated_at ON public.rnd_patient_notes;
CREATE TRIGGER rnd_patient_notes_updated_at
    BEFORE UPDATE ON public.rnd_patient_notes
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
