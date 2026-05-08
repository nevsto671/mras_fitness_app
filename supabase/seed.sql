-- Seed data for local development
-- Run via: supabase db reset

-- Platform exercises (created_by = null means platform-owned)
insert into exercises (name, muscle_groups, equipment, instructions, is_public) values
  ('Barbell Back Squat',   array['quads','glutes','hamstrings'],  array['barbell','rack'],       'Stand with bar on traps. Descend until hips are below parallel. Drive through heels.', true),
  ('Romanian Deadlift',    array['hamstrings','glutes','lower back'], array['barbell'],          'Hinge at hips with soft knees. Lower bar to mid-shin. Squeeze glutes at top.', true),
  ('Bench Press',          array['chest','triceps','shoulders'],  array['barbell','bench'],      'Unrack bar. Lower to chest with elbows ~75°. Press to lockout.', true),
  ('Pull-Up',              array['lats','biceps','rhomboids'],    array['pull-up bar'],          'Dead hang. Pull until chin clears bar. Full extension at bottom.', true),
  ('Overhead Press',       array['shoulders','triceps'],          array['barbell'],              'Press bar from shoulders to full lockout. Brace core throughout.', true),
  ('Dumbbell Row',         array['lats','rhomboids','biceps'],    array['dumbbell','bench'],     'Brace on bench. Pull dumbbell to hip. Squeeze at top.', true),
  ('Hip Thrust',           array['glutes','hamstrings'],          array['barbell','bench'],      'Upper back on bench. Drive hips up through heel pressure. Lock out at top.', true),
  ('Face Pull',            array['rear delts','rhomboids'],       array['cable machine'],        'Pull to face with elbows high. External rotation at end range.', true),
  ('Leg Press',            array['quads','glutes'],               array['leg press machine'],    'Full depth. Drive through heels. Do not lock knees at top.', true),
  ('Plank',                array['core'],                         array[],                       'Maintain neutral spine. Brace abs. Hold for prescribed duration.', true);
