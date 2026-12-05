-- Up Migration

ALTER TABLE lhw_profiles ADD COLUMN full_name_ur text
  CHECK (full_name_ur IS NULL OR char_length(btrim(full_name_ur)) BETWEEN 2 AND 100);

UPDATE lhw_profiles p
SET full_name_ur = 'سعدیہ خان'
FROM users u
WHERE p.user_id = u.id AND p.deleted_at IS NULL AND u.deleted_at IS NULL
  AND u.role = 'lhw' AND u.username = 'syn.lhw.001'
  AND u.full_name = 'Sadia Khan' AND p.lhw_code = 'SYN-RWP-001';

-- Down Migration

ALTER TABLE lhw_profiles DROP COLUMN full_name_ur;
