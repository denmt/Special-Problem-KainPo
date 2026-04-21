-- Add verified flag to rnds table
-- RNDs are manually verified by admin after submitting license info
ALTER TABLE public.rnds
  ADD COLUMN IF NOT EXISTS is_verified BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS verified_at TIMESTAMP WITH TIME ZONE;
