-- OmniCore DEV seed: Auth database (omnicore_auth_db). DEV/LEARNING ONLY, never production.
-- UNTESTED: written from the EF model snapshot without a Postgres server. If it errors, paste the error to the mentor.
-- Run AFTER Auth has started once (migrations + RoleSeeder + default tenant exist). Safe to re-run (ON CONFLICT DO NOTHING).
-- Seeded accounts have an unusable password hash: nobody can log in as them. For a real login use ADMIN_* env vars or POST /api/v1/auth/register.
-- Account ids are md5('omnicore-seed-acct-'||n)::uuid; the same ids are used in user.sql so Auth and User line up.
SET search_path = auth;

-- roles exist already (RoleSeeder); this only fills gaps, matched by unique name
INSERT INTO roles (id, name, description)
SELECT md5('seed-role-' || n)::uuid, n, d
FROM (VALUES ('User','Standard user with basic access permissions.'),
             ('Admin','Administrator with elevated management permissions.'),
             ('SuperAdmin','Super administrator with full system permissions.')) v(n, d)
ON CONFLICT (name) DO NOTHING;

-- 20,000 accounts: ~5% inactive, 2% soft-deleted, ~90% email confirmed
INSERT INTO accounts (id, username, email, password_hash, is_active, is_deleted, deleted_at_utc, is_email_confirmed, created_at, created_by)
SELECT md5('omnicore-seed-acct-' || g)::uuid,
       'seeduser' || g,
       'seeduser' || g || '@seed.example.test',
       'SEED-NOT-A-REAL-HASH',
       (g % 20 <> 0),
       (g % 50 = 0),
       CASE WHEN g % 50 = 0 THEN timestamp '2026-12-01' - (g % 60) * interval '1 day' END,
       (g % 10 <> 0),
       timestamp '2026-12-01' - (g % 365) * interval '1 day' - (g % 24) * interval '1 hour',
       'seed'
FROM generate_series(1, 20000) g
ON CONFLICT DO NOTHING;

-- every seeded account gets role User; every 1000th also gets Admin
INSERT INTO account_roles (account_id, role_id, assigned_at_utc)
SELECT md5('omnicore-seed-acct-' || g)::uuid, r.id, timestamp '2026-12-01'
FROM generate_series(1, 20000) g JOIN roles r ON r.name = 'User'
ON CONFLICT DO NOTHING;
INSERT INTO account_roles (account_id, role_id, assigned_at_utc)
SELECT md5('omnicore-seed-acct-' || g)::uuid, r.id, timestamp '2026-12-01'
FROM generate_series(1000, 20000, 1000) g JOIN roles r ON r.name = 'Admin'
ON CONFLICT DO NOTHING;

-- two extra tenants (ADR 0001); the default tenant 7e4a0001-0000-4000-8000-000000000001 is created by Auth itself
INSERT INTO tenants (id, slug, name, is_active, created_at_utc) VALUES
  ('7e4a0002-0000-4000-8000-000000000002', 'seed-acme',   'Seed Acme',   true, timestamp '2026-01-01'),
  ('7e4a0003-0000-4000-8000-000000000003', 'seed-globex', 'Seed Globex', true, timestamp '2026-01-01')
ON CONFLICT DO NOTHING;

-- everyone is a Member of the default tenant (only if it exists), every 500th is its TenantAdmin
INSERT INTO tenant_memberships (tenant_id, account_id, joined_at_utc, role)
SELECT t.id, md5('omnicore-seed-acct-' || g)::uuid, timestamp '2026-06-01',
       CASE WHEN g % 500 = 0 THEN 'TenantAdmin' ELSE 'Member' END
FROM generate_series(1, 20000) g JOIN tenants t ON t.id = '7e4a0001-0000-4000-8000-000000000001'
ON CONFLICT DO NOTHING;
-- about 30% of accounts also belong to one of the seed tenants
INSERT INTO tenant_memberships (tenant_id, account_id, joined_at_utc, role)
SELECT CASE WHEN g % 2 = 0 THEN '7e4a0002-0000-4000-8000-000000000002'::uuid ELSE '7e4a0003-0000-4000-8000-000000000003'::uuid END,
       md5('omnicore-seed-acct-' || g)::uuid, timestamp '2026-07-01',
       CASE WHEN g % 300 = 0 THEN 'TenantOwner' ELSE 'Member' END
FROM generate_series(1, 20000) g WHERE g % 10 < 3
ON CONFLICT DO NOTHING;

-- 40,000 refresh tokens. Hashes include gen_random_uuid(), so they match no real token (nobody can use them).
INSERT INTO refresh_tokens (id, account_id, token_hash, created_at_utc, expires_at_utc, is_revoked)
SELECT md5('omnicore-seed-rt-' || g)::uuid,
       md5('omnicore-seed-acct-' || (1 + g % 20000))::uuid,
       encode(sha256(convert_to('seed-rt-' || g || gen_random_uuid()::text, 'UTF8')), 'hex'),
       timestamp '2026-12-01' - (g % 60) * interval '1 day',
       timestamp '2026-12-01' - (g % 60) * interval '1 day' + interval '30 days',
       (g % 10 < 3)
FROM generate_series(1, 40000) g
ON CONFLICT DO NOTHING;

-- 100,000 audit rows. Nothing writes this table yet (repo-check AD6), so these event names are SAMPLES, not the app's.
INSERT INTO security_audit_logs (id, account_id, event_type, ip_address, user_agent, metadata_json, created_at_utc)
SELECT md5('omnicore-seed-audit-' || g)::uuid,
       CASE WHEN g % 20 = 0 THEN NULL ELSE md5('omnicore-seed-acct-' || (1 + g % 20000))::uuid END,
       (ARRAY['LoginSucceeded','LoginFailed','PasswordChanged','RoleChanged','TokenReuseDetected'])[1 + g % 5],
       '192.0.2.' || (1 + g % 250),
       'seed-agent/1.0',
       '{}',
       timestamp '2026-12-01' - (g % 90) * interval '1 day' - (g % 1440) * interval '1 minute'
FROM generate_series(1, 100000) g
ON CONFLICT DO NOTHING;

ANALYZE;
SELECT 'accounts' t, count(*) FROM accounts UNION ALL SELECT 'account_roles', count(*) FROM account_roles
UNION ALL SELECT 'tenant_memberships', count(*) FROM tenant_memberships UNION ALL SELECT 'refresh_tokens', count(*) FROM refresh_tokens
UNION ALL SELECT 'security_audit_logs', count(*) FROM security_audit_logs;
