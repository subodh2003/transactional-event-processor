#!/bin/sh
set -eu

if [ -z "${DATABASE_URL:-}" ]; then
  echo "DATABASE_URL is required" >&2
  exit 1
fi

attempt=1
max_attempts=12

while [ "$attempt" -le "$max_attempts" ]; do
  if alembic -c /app/alembic.ini upgrade head; then
    exec uvicorn app:app --host 0.0.0.0 --port "${PORT:-8000}"
  fi

  if [ "$attempt" -eq "$max_attempts" ]; then
    echo "Database migrations failed after $max_attempts attempts." >&2
    exit 1
  fi

  echo "Database not ready; retrying migrations in 5 seconds (attempt $attempt/$max_attempts)." >&2
  sleep 5
  attempt=$((attempt + 1))
done
