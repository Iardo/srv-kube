FROM ghcr.io/moghtech/komodo-periphery@sha256:639e019751642518a0fbdc2720e5f39789e76aa495a499852b9585ffacf71149

# Stack "pre_deploy" commands run inside this container, and
# "utils/task/task-caddyfile-build.sh" needs python3 to rebuild the caddyfile.
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 \
    && rm -rf /var/lib/apt/lists/*
