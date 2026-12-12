# Dev seed data for OmniCore (Auth + User databases)

**Dev and learning only. Never run against a shared or production database.** Status: **untested** (written from the EF model snapshots; no Postgres or .NET build was available). If a script errors, fix it and note it in the changelog.

What you get: 20,000 accounts (same ids in Auth and User), roles, 2 extra tenants and memberships, 40,000 refresh tokens, 100,000 audit rows (Auth); profiles, settings, addresses, tenant profiles (User). Enough rows for SQL practice (EXPLAIN, indexes, joins across the realistic schema) without writing data by hand. Notification is not seeded.

Seeded accounts have an unusable password hash and refresh-token hashes that match nothing, so nobody can log in as them. For a login you can use, set `ADMIN_EMAIL`/`ADMIN_USERNAME`/`ADMIN_PASSWORD` in `.env` (first-admin seeder, see `.env.example`) or `POST /api/v1/auth/register` through the gateway.

## Run
1. Start Postgres and the Auth and User services once, so migrations, the role seeder and the default tenant exist.
2. Seed (from the repo root, container name `omnicore-postgres`, user from your `.env`):
```bash
docker exec -i omnicore-postgres psql -U omnicore -d omnicore_auth_db < infra/docker/seed/auth.sql
docker exec -i omnicore-postgres psql -U omnicore -d omnicore_user_db < infra/docker/seed/user.sql
```
Each prints row counts at the end. Re-running is safe (`ON CONFLICT DO NOTHING`; refresh-token hashes are random, so a re-run does not add duplicates because ids are fixed).
3. Reset: `TRUNCATE` the seeded tables, or drop the dev volume (`docker compose down -v` deletes ALL dev data).

## Notes for the learning track
- Practice questions on this schema (a good second step after [../../../docs/learning/labs/sql/](../../../docs/learning/labs/sql/README.md)): latest refresh token per account (window), accounts without any recent audit row, audit events per day, a slow `WHERE username LIKE ...`, which index exists for `account_id` lookups, `EXPLAIN` of the login queries.
- The audit event names are samples; nothing writes that table yet (repo-check AD6).
- The default tenant id `7e4a0001-0000-4000-8000-000000000001` comes from the Auth domain (`Tenant.DefaultId`).
