FROM oven/bun:1.5.0-slim@sha256:87bb0c95059d336a4f0eeb75385e4035a6027e7323ac0d91587c2fa83e44123d AS build
WORKDIR /app
COPY package.json bun.lock ./
ARG NPM_REGISTRY
RUN if [ -n "$NPM_REGISTRY" ]; then BUN_CONFIG_REGISTRY="$NPM_REGISTRY" bun install --frozen-lockfile --ignore-scripts; else bun install --frozen-lockfile --ignore-scripts; fi
COPY index.html tsconfig.json vite.config.ts vite.server.config.ts bunfig.toml ./
COPY src ./src
COPY server ./server
COPY public ./public
RUN bun run vite build \
    && bun build --compile --aot --trim \
      --aot-allow-code-from-disk \
      --external @duckdb/node-bindings \
      --no-compile-autoload-dotenv \
      --no-compile-autoload-bunfig \
      server/main.ts \
      --outfile /app/hntoday \
    && mkdir -p /tmp/duckdb/node_modules/@duckdb \
    && cp -a node_modules/@duckdb/node-bindings* /tmp/duckdb/node_modules/@duckdb/ \
    && if [ -d node_modules/detect-libc ]; then cp -a node_modules/detect-libc /tmp/duckdb/node_modules/; fi

FROM gcr.io/distroless/cc-debian13:nonroot@sha256:147226966a55b5d45e282d5c504872f2b0abcc2ef2a3a7eba44f8e175f872bdd AS runtime
WORKDIR /app
ENV NODE_ENV=production \
    PORT=7065 \
    DATA_DIR=/data \
    STATIC_DIR=/app/dist
COPY --from=build /app/hntoday /app/hntoday
COPY --from=build /app/dist /app/dist
COPY --from=build /tmp/duckdb/node_modules /app/node_modules
USER 65532:65532
EXPOSE 7065
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD ["/app/hntoday", "--healthcheck"]
ENTRYPOINT ["/app/hntoday"]
