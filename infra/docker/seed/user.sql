-- OmniCore DEV seed: User database (omnicore_user_db). DEV/LEARNING ONLY. UNTESTED (see auth.sql).
-- Run AFTER User has started once (migrations applied). Same account ids as auth.sql, so profile.id = account.id as in production.
-- Safe to re-run (ON CONFLICT DO NOTHING).
SET search_path = users;

INSERT INTO user_profiles (id, username, email, first_name, last_name, display_name, phone_number, bio, is_active, is_deleted, deleted_at_utc, created_at, created_by)
SELECT md5('omnicore-seed-acct-' || g)::uuid,
       'seeduser' || g,
       'seeduser' || g || '@seed.example.test',
       (ARRAY['An','Binh','Chi','Dung','Hoa','Khanh','Linh','Minh','Nam','Phuong'])[1 + g % 10],
       (ARRAY['Nguyen','Tran','Le','Pham','Hoang','Vu','Dang','Bui'])[1 + g % 8],
       (ARRAY['An','Binh','Chi','Dung','Hoa','Khanh','Linh','Minh','Nam','Phuong'])[1 + g % 10] || ' ' ||
       (ARRAY['Nguyen','Tran','Le','Pham','Hoang','Vu','Dang','Bui'])[1 + g % 8],
       '+8490' || lpad((g % 10000000)::text, 7, '0'),
       CASE WHEN g % 3 = 0 THEN 'Seed profile number ' || g END,
       (g % 20 <> 0),
       (g % 50 = 0),
       CASE WHEN g % 50 = 0 THEN timestamp '2026-12-01' - (g % 60) * interval '1 day' END,
       timestamp '2026-12-01' - (g % 365) * interval '1 day' - (g % 24) * interval '1 hour',
       'seed'
FROM generate_series(1, 20000) g
ON CONFLICT DO NOTHING;

INSERT INTO user_settings (id, user_id, theme, language, email_notifications_enabled, push_notifications_enabled)
SELECT md5('omnicore-seed-settings-' || g)::uuid, md5('omnicore-seed-acct-' || g)::uuid,
       (ARRAY['Light','Dark','System'])[1 + g % 3],
       (ARRAY['en-US','vi-VN','en','vi'])[1 + g % 4],
       (g % 4 <> 0), (g % 3 = 0)
FROM generate_series(1, 20000) g
ON CONFLICT DO NOTHING;

-- one primary address each, every 4th user has a second
INSERT INTO user_addresses (id, user_id, address_line1, address_line2, city, state, country, zip_code, is_primary)
SELECT md5('omnicore-seed-addr-' || g || '-' || k)::uuid, md5('omnicore-seed-acct-' || g)::uuid,
       (1 + g % 300) || ' Seed Street', CASE WHEN g % 7 = 0 THEN 'Apt ' || (1 + g % 40) END,
       (ARRAY['Ho Chi Minh City','Ha Noi','Da Nang','Can Tho','Hai Phong'])[1 + g % 5],
       (ARRAY['HCM','HN','DN','CT','HP'])[1 + g % 5], 'Vietnam',
       (ARRAY['700000','100000','550000','900000','180000'])[1 + g % 5], (k = 1)
FROM generate_series(1, 20000) g CROSS JOIN generate_series(1, 2) k
WHERE k = 1 OR g % 4 = 0
ON CONFLICT DO NOTHING;

-- tenant profiles for ~30% of users in the default tenant (unique per user + tenant)
INSERT INTO tenant_profiles (id, user_id, tenant_id, gamer_tag, joined_at_utc)
SELECT md5('omnicore-seed-tp-' || g)::uuid, md5('omnicore-seed-acct-' || g)::uuid,
       '7e4a0001-0000-4000-8000-000000000001', 'gamer' || g, timestamp '2026-06-01'
FROM generate_series(1, 20000) g WHERE g % 10 < 3
ON CONFLICT DO NOTHING;

ANALYZE;
SELECT 'user_profiles' t, count(*) FROM user_profiles UNION ALL SELECT 'user_settings', count(*) FROM user_settings
UNION ALL SELECT 'user_addresses', count(*) FROM user_addresses UNION ALL SELECT 'tenant_profiles', count(*) FROM tenant_profiles;
