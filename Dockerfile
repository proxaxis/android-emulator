FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive
ENV XDG_RUNTIME_DIR=/tmp/xdg-runtime
ENV WAYLAND_DISPLAY=wayland-0

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    weston \
    android-tools-adb \
    dbus \
    procps \
    && curl -fsSL https://repo.waydro.id | bash -s resolute \
    && apt-get update \
    && apt-get install -y --no-install-recommends waydroid \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
