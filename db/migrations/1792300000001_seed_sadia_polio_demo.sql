-- Up Migration

-- One-time field demo for the existing synthetic geography. Fresh databases
-- and databases without this exact seeded account and area have no changes.
DO $$
DECLARE
  demo_area uuid;
  demo_admin uuid;
  today date := (now() AT TIME ZONE 'Asia/Karachi')::date;
  demo_round constant uuid := '745e2637-915a-4dc6-939e-7f02f7efcd1a';
  demo_home constant uuid := '6d8c4af5-a830-4094-9d47-667be111cf12';
BEGIN
  SELECT a.id, admin.id INTO demo_area, demo_admin
  FROM lhw_profiles p
  JOIN users worker ON worker.id = p.user_id AND worker.deleted_at IS NULL
  JOIN areas a ON a.id = p.area_id AND a.deleted_at IS NULL
  JOIN union_councils uc ON uc.id = a.union_council_id AND uc.deleted_at IS NULL
  JOIN tehsils t ON t.id = uc.tehsil_id AND t.deleted_at IS NULL
  JOIN districts d ON d.id = t.district_id AND d.deleted_at IS NULL
  JOIN users admin ON admin.username = 'syn.admin' AND admin.role = 'admin' AND admin.deleted_at IS NULL
  WHERE worker.username = 'syn.lhw.001' AND worker.role = 'lhw'
    AND p.lhw_code = 'SYN-RWP-001' AND a.name = 'Area 0101-1'
    AND uc.name = 'UC-0101' AND t.name = 'Rawalpindi Tehsil 1' AND d.name = 'Rawalpindi [syn]';

  IF NOT FOUND THEN RETURN; END IF;

  INSERT INTO campaigns (id, round_id, area_id, created_by, name, starts_on, ends_on)
  VALUES (demo_round, demo_round, demo_area, demo_admin, 'Synthetic OPV Demo - Area 0101-1', today, today + 13)
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO households (id, area_id, created_by, household_number, village)
  VALUES (demo_home, demo_area, demo_admin, 'SYN-POLIO-DEMO', 'Synthetic OPV Demo')
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO children (id, area_id, created_by, household_id, name, sex, date_of_birth)
  VALUES
    ('338d0891-b4dc-48e8-ae55-0b9e00cbe507', demo_area, demo_admin, demo_home, 'Demo Amina', 'female', today - 365),
    ('87aa5a22-332b-4872-8200-caa5a123708a', demo_area, demo_admin, demo_home, 'Demo Maryam', 'female', today - 730),
    ('f4bf6923-88f1-4864-8d16-c25c79a75d5a', demo_area, demo_admin, demo_home, 'Demo Ali', 'male', today - 1095)
  ON CONFLICT (id) DO NOTHING;
END;
$$;

-- Down Migration

-- Keep demo records and any field visits recorded against them when rolling
-- back. The round ends on its configured date.
SELECT 1;
