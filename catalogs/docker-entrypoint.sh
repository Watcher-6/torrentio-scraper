#!/bin/sh
set -eu

# Compatibilite Docker Swarm : secrets montes dans /run/secrets -> variables.
for name in database_uri mongodb_uri redis_url metrics_user metrics_password tmdb_api_key; do
  file="/run/secrets/$name"
  if [ -f "$file" ]; then
    upper=$(echo "$name" | tr 'a-z' 'A-Z')
    value=$(cat "$file")
    export "$upper=$value"
  fi
done

: "${PORT:=7000}"
: "${HOST:=0.0.0.0}"
: "${DATABASE_URI:?DATABASE_URI manquant (postgres://user:pass@host:5432/db)}"

if [ -z "${MONGODB_URI:-}" ]; then
  echo "torrentio-catalogs: MONGODB_URI absent, cache metadata desactive" >&2
fi
if [ -z "${REDIS_URL:-}" ]; then
  echo "torrentio-catalogs: REDIS_URL absent, rate limiting desactive" >&2
fi
if [ -z "${METRICS_PASSWORD:-}" ]; then
  echo "torrentio-catalogs: /metrics non protege, ne l'expose pas publiquement" >&2
fi
if [ -z "${TMDB_API_KEY:-}" ]; then
  echo "torrentio-catalogs: TMDB_API_KEY absente, enrichissement metadata reduit" >&2
fi

export PORT HOST DATABASE_URI
export MONGODB_URI="${MONGODB_URI:-}"
export MONGODB_DATABASE="${MONGODB_DATABASE:-torrentio_catalogs}"
export REDIS_URL="${REDIS_URL:-}"
export METRICS_USER="${METRICS_USER:-metrics}"
export METRICS_PASSWORD="${METRICS_PASSWORD:-}"
export TMDB_API_KEY="${TMDB_API_KEY:-}"
export RUST_LOG="${RUST_LOG:-info,torrentio_catalogs=info}"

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

exec /usr/local/bin/torrentio-catalogs
