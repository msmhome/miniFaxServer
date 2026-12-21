#!/bin/sh
set -e

# Read KEY from /app/.env if it isn't already set in the container environment.
from_env_file() {
  eval "current=\${$1:-}"
  if [ -z "$current" ] && [ -f /app/.env ]; then
    value=$(grep -E "^$1=" /app/.env | tail -n 1 | cut -d= -f2- | tr -d "\"' \r")
    [ -n "$value" ] && export "$1=$value"
  fi
  return 0
}

from_env_file CLOUDFLARED_ENABLED
from_env_file TUNNEL_TOKEN

case "$(echo "${CLOUDFLARED_ENABLED:-false}" | tr '[:upper:]' '[:lower:]')" in
  true|1|yes)
    if [ -z "$TUNNEL_TOKEN" ]; then
      echo "CLOUDFLARED_ENABLED is true but TUNNEL_TOKEN is not set" >&2
      exit 1
    fi
    echo "Starting bundled cloudflared ($(cloudflared --version 2>&1 | head -n 1))"
    # TUNNEL_TOKEN is read from the environment, so it never shows up in ps output
    cloudflared --no-autoupdate tunnel run &
    ;;
  *)
    if [ -n "$TUNNEL_TOKEN" ]; then
      echo "TUNNEL_TOKEN is set but CLOUDFLARED_ENABLED is not true; bundled cloudflared will NOT start." >&2
      echo "Set CLOUDFLARED_ENABLED=true to use it, or remove TUNNEL_TOKEN if you run cloudflared separately." >&2
    else
      echo "Bundled cloudflared disabled (CLOUDFLARED_ENABLED is not true)"
    fi
    ;;
esac

# Start python server
exec python server.py
