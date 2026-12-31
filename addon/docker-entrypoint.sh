#!/bin/sh
set -eu

: "${PORT:=7000}"
: "${HOST:=0.0.0.0}"
: "${STATIC_DIR:=static}"
: "${DATABASE_URI:?DATABASE_URI manquant (postgres://user:pass@host:5432/db)}"

if [ -z "${MONGODB_URI:-}" ]; then
  echo "torrentio-addon: MONGODB_URI absent, cache de store desactive" >&2
fi
if [ -z "${REDIS_URL:-}" ]; then
  echo "torrentio-addon: REDIS_URL absent, rate limiting desactive" >&2
fi
if [ -z "${METRICS_PASSWORD:-}" ]; then
  echo "torrentio-addon: /metrics non protege, ne l'expose pas publiquement" >&2
fi

export PORT HOST STATIC_DIR DATABASE_URI
export MONGODB_URI="${MONGODB_URI:-}"
export MONGODB_DATABASE="${MONGODB_DATABASE:-torrentio_cache}"
export REDIS_URL="${REDIS_URL:-}"
export METRICS_USER="${METRICS_USER:-metrics}"
export METRICS_PASSWORD="${METRICS_PASSWORD:-}"
export TORBOX_API_URL="${TORBOX_API_URL:-}"
export HIGHWAY_API_BASE="${HIGHWAY_API_BASE:-}"
export RUST_LOG="${RUST_LOG:-info,torrentio_addon=info}"

# Attente tolérante de Postgres (le compose gère déjà l'ordre, ceci couvre les redémarrages à chaud)
if [ "${WAIT_FOR_DB:-1}" = "1" ]; then
  i=0
  while [ "$i" -lt 30 ]; do
    if nc -z "${DB_HOST:-postgres}" "${DB_PORT:-5432}" 2>/dev/null; then
      break
    fi
    i=$((i + 1))
    sleep 1
  done
fi

exec /usr/local/bin/torrentio-addon
