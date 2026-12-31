# syntax=docker/dockerfile:1.7

# ---------- build ----------
FROM rust:1-alpine AS build

RUN apk add --no-cache musl-dev build-base cmake perl

WORKDIR /src

# rust-toolchain.toml de ce dossier pinne le toolchain : rustup l'installe ici.
COPY rust-toolchain.toml ./
# Wildcard volontaire : ce projet n'a pas de Cargo.lock versionne. Le glob
# copie Cargo.toml et, s'il existe un jour, le lockfile.
COPY Cargo.* ./
COPY src src

RUN cargo build --release \
 && strip target/release/torrentio-catalogs

# ---------- runtime ----------
FROM alpine:3

RUN apk add --no-cache ca-certificates tzdata \
 && addgroup -g 10001 -S app \
 && adduser -u 10001 -S -G app app

WORKDIR /home/app

# HOST force en IPv4 : le defaut du binaire est `::`, qui casse sur un reseau
# bridge Docker sans IPv6.
ENV MIMALLOC_ALLOW_THP=0 \
    PORT=7000 \
    HOST=0.0.0.0

COPY --from=build --chown=app:app /src/target/release/torrentio-catalogs /usr/local/bin/torrentio-catalogs
COPY --chown=app:app docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh

USER app

EXPOSE 7000

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD wget -q --spider "http://127.0.0.1:${PORT}/manifest.json" || exit 1

ENTRYPOINT ["docker-entrypoint.sh"]
