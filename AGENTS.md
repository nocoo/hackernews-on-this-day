# Hacker News On This Day

Bilingual Vite/React site with Node HTTP API and DuckDB querying a mounted Hacker News Parquet archive (MIT code; separately licensed dataset).
Docs: [README](README.md) · [Data](data/README.md) · [Retrospective](Retrospective.md)

## Commands & Pitfalls

- Run `bun run hooks:install` for Git hooks (`.githooks/`); browser tests require Playwright Chromium or `CHROME_PATH`.
- `bun run test:integration` and `bun run test:browser` build and run owned isolated servers; `bun run test:deployment` verifies release scripts.
- `bun run test:container` builds a unique image with a read-only fixture and cleans up; pass `BUN_CONFIG_REGISTRY` to forward `NPM_REGISTRY`.

## Invariants

- Root `package.json` is authoritative version (derived by site and `/api/live`); keep `CHANGELOG.md` and release tags synchronized.
- Keep `data/` and `results/` out of Git and Docker contexts (only `data/README.md` is tracked); tests must use generated fixtures, never the dev archive.
- Present snapshot scores, not historical front-page rankings; keep user-generated titles untranslated; dates and ranking are UTC.
- Preserve prototype visuals/motion, reduced-motion support, auto language detection + direct toggle, and views/viewmodels/API client separation.
- `pipeline.yml` runs `quality` before `deploy` (`deploy-docker.yml` D1–D5) on `main` push or `workflow_dispatch` (`deploy: true`); PRs never deploy.
- Confirm host/port before changing prod (`deploy/compose.yaml`, `127.0.0.1:17065`, planned `https://hntoday.hexly.ai`); never alter prod without authorization.

## Quality Exceptions

Follows `system1-quality` ([quality-slots.yml](.github/workflows/quality-slots.yml), invoked by [pipeline.yml](.github/workflows/pipeline.yml)).

- `L2 Runtime`: `N/A` (Node/DuckDB covered in `L3`); `P1 Package` verifies the Docker image via `bun run test:container` in `Z1`.
- `L1` enforces >=90% lines/statements/functions and >=85% branches only on `src/calendar.ts`, `src/i18n.ts`, `server/api.ts`, and `server/archive.ts`.

## Resources & Isolation

| Lane | Endpoint / State | Boundary |
| --- | --- | --- |
| Dev | `127.0.0.1:7065` (`https://hntoday.dev.hexly.ai`), local `data/` | Daily archive; preserve server, never mount in tests |
| Tests | Browser `:27065`, ephemeral loopback (L3/Docker), temp fixtures | Owned synthetic Parquet & processes; auto-cleaned |
| Prod | Planned `https://hntoday.hexly.ai` (`:17065`, `/data:ro`) | Not yet deployed; explicit authorization required |
