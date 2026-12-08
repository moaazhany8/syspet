# One small image for the three shell services (collector, brain, guard). The web page uses nginx.
# Debian is used on purpose: its awk/bash/ps/ss behave like Ubuntu, so tests on the host match the container.
FROM debian:12.8-slim
RUN apt-get update \
 && apt-get install -y --no-install-recommends procps iproute2 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY lib/ lib/
COPY collector/ collector/
COPY brain/ brain/
COPY guard/ guard/
COPY scripts/healthcheck.sh scripts/healthcheck.sh
ENV ROOT=/app DATA_DIR=/data
# docker-compose.yml runs the container as your own uid (SYSPET_UID) and picks the script with `command:`
CMD ["bash", "/app/collector/collect.sh"]
