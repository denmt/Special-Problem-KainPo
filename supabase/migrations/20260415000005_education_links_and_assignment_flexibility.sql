-- Support link-based education materials, video uploads, and future assignment/unassignment.

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'education-materials',
  'education-materials',
  false,
  10485760,
  ARRAY[
    'application/pdf',
    'image/png',
    'image/jpeg',
    'image/webp',
    'video/mp4',
    'video/webm',
    'video/quicktime',
    'video/x-msvideo',
    'video/3gpp',
    'video/3gpp2',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/msword'
  ]
)
ON CONFLICT (id) DO UPDATE
SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

ALTER TABLE public.education_materials
  ADD COLUMN IF NOT EXISTS material_kind TEXT NOT NULL DEFAULT 'file';

ALTER TABLE public.education_materials
  ADD COLUMN IF NOT EXISTS source_url TEXT;

ALTER TABLE public.education_materials
  ALTER COLUMN file_path DROP NOT NULL;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'education_materials_kind_check'
  ) THEN
    ALTER TABLE public.education_materials
      ADD CONSTRAINT education_materials_kind_check
      CHECK (material_kind IN ('file', 'link'));
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'education_materials_file_link_check'
  ) THEN
    ALTER TABLE public.education_materials
      ADD CONSTRAINT education_materials_file_link_check
      CHECK (
        (material_kind = 'file' AND file_path IS NOT NULL)
        OR (material_kind = 'link' AND source_url IS NOT NULL)
      );
  END IF;
END $$;
