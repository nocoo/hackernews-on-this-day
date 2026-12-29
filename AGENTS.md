# Hacker News On This Day

Bilingual Vite/React site with Node HTTP API and DuckDB querying a mounted Hacker News Parquet archive (MIT code; separately licensed dataset).
Docs: [README](README.md) · [Data](data/README.md) · [Retrospective](Retrospective.md)

## Commands & Pitfalls

- `bun run check` runs `bun fmt --check --no-script`, `bun lint --no-script --max-warnings=0`, and `bun check --no-script` (configured in `bunfig.toml`); run `bun run format:write` / `bun run lint:fix` to auto-fix.
- Run `bun run hooks:install` for Git hooks (`.githooks/`); browser tests require Playwright Chromium or `CHROME_PATH`.
- `bun run test:integration` and `bun run test:browser` build and run owned isolated servers; `bun run test:deployment` verifies release scripts.
- `bun run test:container` builds a unique image with a read-only fixture and cleans up; pass `BUN_CONFIG_REGISTRY` to forward `NPM_REGISTRY`.

## Invariants

- Root `package.json` is authoritative version (derived by site and `/api/live`); keep `CHANGELOG.md` and release tags synchronized. `/api/live` follows `system1-live` (`application/json; charset=utf-8`, `Cache-Control: no-store`, `X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`).
- Keep `data/` and `results/` out of Git and Docker contexts (only `data/README.md` is tracked); tests must use generated fixtures, never the dev archive.
- Present snapshot scores, not historical front-page rankings; keep user-generated titles untranslated; dates and ranking are UTC.
- Preserve prototype visuals/motion, reduced-motion support, auto language detection + direct toggle, and views/viewmodels/API client separation.
- `pipeline.yml` runs `quality` before `deploy` (`deploy-docker.yml` D1–D5) on `main` push or `workflow_dispatch` (`deploy: true`); PRs never deploy.
- Production runs on jp4 (`deploy/compose.yaml`, `127.0.0.1:17065`, `https://hntoday.hexly.ai`); never alter prod directly without authorization.

## Quality Exceptions

Follows `system1-quality` ([quality-slots.yml](.github/workflows/quality-slots.yml), invoked by [pipeline.yml](.github/workflows/pipeline.yml)).

- `L2 Runtime`: `N/A` (Node/DuckDB covered in `L3`); `P1 Package` verifies the Docker image via `bun run test:container` in `Z1`.
- `L1` enforces aggregate >=90% lines and >=90% functions via `base-ci` `bun-test` (`lcov_gate.ts`) on `src/calendar.ts`, `src/i18n.ts`, `server/api.ts`, and `server/archive.ts` (`scripts/**` CLI scripts are excluded via `bunfig.toml`). `bun test --coverage` LCOV emits no `BRF/BRH` branch records, so the former >=85% branch threshold is not enforced.
- `bun lint` lacks Biome's `css/*`, `html/*`, and `performance/noDelete` rules (secret scanning is handled by `gitleaks` in G1); `src/style.css` and `package.json` are excluded in `[fmt].ignorePatterns`. `S2` also runs `scripts/quality/check-tests.ts` for Python/`.mjs` and `skipIf`/`todo`/`fixme`/`runIf` guards.

## Resources & Isolation

| Lane | Endpoint / State | Boundary |
| --- | --- | --- |
| Dev | `127.0.0.1:7065` (`https://hntoday.dev.hexly.ai`), local `data/` | Daily archive; preserve server, never mount in tests |
| Tests | Browser `:27065`, ephemeral loopback (L3/Docker), temp fixtures | Owned synthetic Parquet & processes; auto-cleaned |
| Prod | `https://hntoday.hexly.ai` (`:17065`, `/data:ro`) | Deployed via `pipeline.yml`; read-only unless authorized |
