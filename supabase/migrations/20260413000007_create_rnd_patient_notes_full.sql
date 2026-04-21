-- ─────────────────────────────────────────────────────────────────────────────
-- Create rnd_patient_notes with all columns (title, doc_type, tags).
-- Safe to run even if the table already exists (uses IF NOT EXISTS / ADD COLUMN IF NOT EXISTS).
-- ─────────────────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.rnd_patient_notes (
    id         UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID        NOT NULL REFERENCES public.patients(id)  ON DELETE CASCADE,
    rnd_id     UUID        NOT NULL REFERENCES public.rnds(id)      ON DELETE CASCADE,
    content    TEXT        NOT NULL,
    title      TEXT,
    doc_type   TEXT        NOT NULL DEFAULT 'note',
    tags       TEXT[]      NOT NULL DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Add columns in case the table existed without them (prior partial migrations)
ALTER TABLE public.rnd_patient_notes ADD COLUMN IF NOT EXISTS title    TEXT;
ALTER TABLE public.rnd_patient_notes ADD COLUMN IF NOT EXISTS doc_type TEXT NOT NULL DEFAULT 'note';
ALTER TABLE public.rnd_patient_notes ADD COLUMN IF NOT EXISTS tags     TEXT[] NOT NULL DEFAULT '{}';

ALTER TABLE public.rnd_patient_notes ENABLE ROW LEVEL SECURITY;

-- Only the RND who wrote the notes can access them — patients cannot read these
DROP POLICY IF EXISTS "rnds_manage_own_notes" ON public.rnd_patient_notes;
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
