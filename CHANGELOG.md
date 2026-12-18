# Changelog

## [0.2.1] - 2026-12-19

- Upgrade Node.js to 26.15.1 (CVE-2026-143945), pin Docker runtime image to node:24.24.0-bookworm-slim digest, and bump base-ci to v2026.27.

## [0.2.0] - 2026-11-12

- Explore the highest-scored Hacker News stories for each historical date using the local Parquet archive.
- Switch the interface between Chinese and English while preserving original story text.
- Add isolated unit, HTTP, browser and container tests with base-ci quality gates.
- Prepare a verified Docker deployment using an independently mounted archive.
