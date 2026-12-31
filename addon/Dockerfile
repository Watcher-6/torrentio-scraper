# syntax=docker/dockerfile:1.7

# ---------- build ----------
FROM rust:1-alpine AS build

RUN apk add --no-cache musl-dev build-base cmake perl

WORKDIR /src

# Le toolchain épinglé par rust-toolchain.toml est installé par rustup ici.
COPY rust-toolchain.toml ./
COPY Cargo.toml Cargo.lock ./
COPY crates crates

RUN cargo build --release --locked -p torrentio-addon \
 && strip target/release/torrentio-addon

# ---------- runtime ----------
FROM alpine:3

RUN apk add --no-cache ca-certificates tzdata \
 && addgroup -g 10001 -S app \
 && adduser -u 10001 -S -G app app

WORKDIR /home/app

ENV MIMALLOC_ALLOW_THP=0 \
    PORT=7000 \
    HOST=0.0.0.0 \
    STATIC_DIR=static

COPY --from=build --chown=app:app /src/target/release/torrentio-addon /usr/local/bin/torrentio-addon
COPY --chown=app:app static static
COPY --chown=app:app docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER app

EXPOSE 7000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD wget -q --spider "http://127.0.0.1:${PORT}/manifest.json" || exit 1

ENTRYPOINT ["docker-entrypoint.sh"]
