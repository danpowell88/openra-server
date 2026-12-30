# OpenRA dedicated server (Red Alert / Tiberian Dawn / Dune 2000 - pick with MOD), built from the official
# release source. OpenRA targets .NET 6 (end of life), so it runs on the patched .NET 8 runtime (roll-forward).
ARG OPENRA_VERSION=release-20250330
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
ARG OPENRA_VERSION
ARG OPENRA_SHA256=496a3d0b457dd8d5f53807e740e984278167292882e0ec3566d5add2d3fdf05f
RUN apt-get update && apt-get install -y --no-install-recommends make bzip2 curl ca-certificates && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /src.tar.bz2 "https://github.com/OpenRA/OpenRA/releases/download/${OPENRA_VERSION}/OpenRA-${OPENRA_VERSION}-source.tar.bz2" && \
    sha256sum /src.tar.bz2 && if [ -n "$OPENRA_SHA256" ]; then echo "$OPENRA_SHA256  /src.tar.bz2" | sha256sum -c -; fi && \
    mkdir /src && tar -xjf /src.tar.bz2 -C /src && ls /src
WORKDIR /src
RUN D=$(dirname "$(find /src -maxdepth 2 -name Makefile | head -n1)") && cd "$D" && \
    make TARGETPLATFORM=linux-x64 RUNTIME=net6 && \
    mkdir /out && cp -r bin mods glsl global\ mix\ database.dat VERSION AUTHORS COPYING /out/ && \
    cat VERSION && du -sh /out/*

FROM mcr.microsoft.com/dotnet/runtime:8.0
LABEL org.opencontainers.image.title="OpenRA dedicated server" \
      org.opencontainers.image.source="https://github.com/danpowell88/openra-server"
# The .NET base image can lag behind Debian security updates.
RUN apt-get update && apt-get -y upgrade && rm -rf /var/lib/apt/lists/*
COPY --from=build /out /opt/openra
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh && useradd -r -u 10001 -m -d /data -s /usr/sbin/nologin openra
ENV DOTNET_ROLL_FORWARD=Major \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    MOD=ra \
    NAME="OpenRA Dedicated Server" \
    MAP="" \
    PORT=1234 \
    ADVERTISE=True \
    PASSWORD="" \
    RECORD_REPLAYS=False \
    REQUIRE_AUTH=False \
    ENABLE_SINGLEPLAYER=False \
    ENABLE_GEOIP=True \
    EXTRA_ARGS=""
# /data: OpenRA support dir (settings, logs, replays, downloaded maps).
VOLUME ["/data"]
USER openra
WORKDIR /opt/openra
EXPOSE 1234/tcp
ENTRYPOINT ["/opt/entrypoint.sh"]
