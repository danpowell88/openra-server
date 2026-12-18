# openra-server

[OpenRA](https://www.openra.net/) dedicated server image, built on GitHub Actions from the official
**release-20250330** source. One image runs any of the bundled mods: `MOD=ra` (Red Alert, default),
`cnc` (Tiberian Dawn) or `d2k` (Dune 2000). OpenRA targets .NET 6, which is end of life, so the image
runs it on the .NET 8 runtime (`DOTNET_ROLL_FORWARD=Major`).

Image: `ghcr.io/danpowell88/openra-server:latest` (rebuilt on push and weekly).

```sh
docker run -d --name openra-ra -p 1234:1234/tcp -v /path/to/openra:/data \
  -e NAME="My Red Alert server" ghcr.io/danpowell88/openra-server:latest
```

Runs as a non-root user and works with `--read-only --tmpfs /tmp --cap-drop=ALL` (`/data` writable).

| Variable | Default | OpenRA setting |
|---|---|---|
| `MOD` | ra | `Game.Mod` (ra, cnc, d2k) |
| `NAME` | OpenRA Dedicated Server | `Server.Name` |
| `MAP` | | `Server.Map` (map hash; empty = mod default) |
| `PORT` | 1234 | `Server.ListenPort` (TCP) |
| `ADVERTISE` | True | `Server.AdvertiseOnline` (public server list) |
| `PASSWORD` | | `Server.Password` |
| `RECORD_REPLAYS` | False | `Server.RecordReplays` |
| `REQUIRE_AUTH` | False | `Server.RequireAuthentication` (OpenRA forum account) |
| `ENABLE_SINGLEPLAYER` | False | `Server.EnableSingleplayer` (allow starting a game with only bots) |
| `ENABLE_GEOIP` | True | `Server.EnableGeoIP` |
| `EXTRA_ARGS` | | more `Key=Value` settings, see the OpenRA dedicated-server wiki |

The game content (original C&C assets) is only needed by players, not by the server.
