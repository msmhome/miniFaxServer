# cloudflared pinned to a release; Dependabot opens a PR on new releases
FROM cloudflare/cloudflared:2026.12.2 AS cloudflared

FROM python:3.15-slim-trixie

ENV PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app

COPY --from=cloudflared /usr/local/bin/cloudflared /usr/local/bin/cloudflared

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY server.py .
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
