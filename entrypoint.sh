#!/bin/sh
# Run the OpenRA dedicated server (arguments as in OpenRA's launch-dedicated.sh).
set -eu
cd /opt/openra
# shellcheck disable=SC2086  # EXTRA_ARGS: more Key=Value settings, word-split on purpose
exec dotnet bin/OpenRA.Server.dll Engine.EngineDir=".." Engine.SupportDir=/data/ Game.Mod="$MOD" \
  Server.Name="$NAME" Server.Map="$MAP" Server.ListenPort="$PORT" Server.AdvertiseOnline="$ADVERTISE" \
  Server.EnableSingleplayer="$ENABLE_SINGLEPLAYER" Server.Password="$PASSWORD" \
  Server.RecordReplays="$RECORD_REPLAYS" Server.RequireAuthentication="$REQUIRE_AUTH" \
  Server.EnableGeoIP="$ENABLE_GEOIP" $EXTRA_ARGS
