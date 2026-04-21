-- Upgrade rnd_patient_notes into a proper Documentation table.
-- Adds a title and a doc_type so the RND can categorise each entry
-- (e.g. "Initial Consultation", "Monitoring Note", "Diet Assessment", "Follow-up").

ALTER TABLE public.rnd_patient_notes
  ADD COLUMN IF NOT EXISTS title    TEXT,
  ADD COLUMN IF NOT EXISTS doc_type TEXT NOT NULL DEFAULT 'note';
