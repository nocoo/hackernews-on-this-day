# Changelog

## [0.2.4] - 2026-12-29

- Align `/api/live` response headers with `system1-live` (`X-Content-Type-Options: nosniff`, `X-Robots-Tag: noindex`).

## [0.2.3] - 2026-12-27

- Replace the Node 24 runtime container with a Bun 1.5 AOT binary (`/app/hntoday`) plus external `@duckdb/node-bindings` on `gcr.io/distroless/cc-debian13:nonroot`, eliminating `/tmp` addon extraction and reducing runtime memory and image size.
- Add `server/main.ts` (`--version`, `--healthcheck`) and `SIGINT`/`SIGTERM` graceful shutdown, and update `Dockerfile`, `deploy/compose.yaml`, `scripts/container-smoke.ts`, and `pipeline.yml` verification commands.

## [0.2.2] - 2026-12-19

- Migrate linting, formatting, typechecking, and tests to Bun 1.5.0 (`bunfig.toml`, `@types/bun`, `packageManager`), replacing Biome, Vitest, and TypeScript 7.
- Pin Bun 1.5.0 in `.mise.toml`, `Dockerfile`, and CI workflows, and bump `nocoo/base-ci` to v2026.28.

## [0.2.1] - 2026-12-19

- Upgrade Node.js to 26.15.1 (CVE-2026-143945), pin Docker runtime image to node:24.24.0-bookworm-slim digest, and bump base-ci to v2026.27.

## [0.2.0] - 2026-11-12

- Explore the highest-scored Hacker News stories for each historical date using the local Parquet archive.
- Switch the interface between Chinese and English while preserving original story text.
- Add isolated unit, HTTP, browser and container tests with base-ci quality gates.
- Prepare a verified Docker deployment using an independently mounted archive.
