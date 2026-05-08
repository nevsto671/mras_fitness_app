insert into storage.buckets (id, name, public) values
  ('progress-photos', 'progress-photos', false),  -- PRIVATE — signed URLs only
  ('exercise-videos', 'exercise-videos', true),   -- public CDN for exercise demos
  ('message-media',  'message-media',  false);    -- PRIVATE — signed URLs only

-- Storage RLS: clients can upload own progress photos
create policy "progress_photos_upload" on storage.objects for insert with check (
  bucket_id = 'progress-photos'
  and auth.uid()::text = (storage.foldername(name))[1]
);

create policy "progress_photos_read" on storage.objects for select using (
  bucket_id = 'progress-photos'
  and auth.uid()::text = (storage.foldername(name))[1]
);
