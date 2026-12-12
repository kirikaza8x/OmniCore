# SQL practice set (tracks SQ1-SQ9 in ../../core-skills-plan.md)

Own dataset on purpose: OmniCore's tables are small and few. Here you get 10k customers, 150k orders, ~375k order items, 200k events with planted traps (NULL emails, customers who never ordered, unsold products, no FK indexes).
**Status: untested.** Written without a Postgres server. If `seed.sql` or an answer errors, paste the error to the mentor; that is a bug in the set, not in you.

## Setup (your machine, compose Postgres running: `docker compose --profile ... up -d postgres` as you usually do)
```bash
docker exec -i omnicore-postgres psql -U omnicore -d postgres -c "CREATE DATABASE practice_sql"
docker exec -i omnicore-postgres psql -U omnicore -d practice_sql < docs/learning/labs/sql/seed.sql
docker exec -it omnicore-postgres psql -U omnicore -d practice_sql      # then: SET search_path = practice;
```
The last query of the seed prints row counts (expect customers 10000, products 210, orders 150000, events 200000, order_items roughly 375000). Any Postgres works; do not seed into an OmniCore service database.

## How it works
1. Pick the next unanswered question in [questions.md](questions.md). Write the query yourself, run it, paste the query and the output (trimmed) into `docs/learning/notes/sql-practice.md` under the question number. No AI help for the answer; reading docs is fine.
2. **Do not open [answers.sql](answers.sql) before you answered.** It is the mentor's key; it contains no expected numbers, because the mentor runs your query and the key on the same data and compares.
3. Mentor session: cold redo of a changed version of 2-3 of your questions (different filter, different column), then the trap questions. Partial pass = level stays.
4. Commit your notes file as you go. Short slots are fine: one question is a session.

Levels: SQ1-SQ5 from Q1-Q24, SQ7-SQ8 from Q25-Q32, SQ6 from Q33, SQ9 from Q34-Q37. Level 2 needs your own answers plus explanation; level 3 needs the oral/cold redo without notes.
