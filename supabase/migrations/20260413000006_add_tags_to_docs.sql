-- Add NCP assessment domain tags to the documentation table.
-- Multi-select: an entry can belong to multiple NCP domains simultaneously.
ALTER TABLE public.rnd_patient_notes
  ADD COLUMN IF NOT EXISTS tags TEXT[] NOT NULL DEFAULT '{}';
