# GodotSteam — Version Reference (third-party GDExtension)

| Field | Value |
|-------|-------|
| **Plugin** | GodotSteam GDExtension 4.24 (`godotsteam-4.24-gdextension-plugin-4.4.zip`) |
| **Steamworks SDK** | 1.65 (the `s165` in the release's build names) |
| **Source** | Official release `v4.24-gde` on Codeberg (`codeberg.org/godotsteam/godotsteam`), published 2026-11-07; the Godot Asset Library entry "GodotSteam GDExtension 4.4+" (asset 2445) points to the same repository |
| **SHA-256 of the zip** | `d4358888959a03f4df0c71aafbcdca8f34b8cb9d4522aa5c8454f0e9e3debbf7` |
| **Licence** | MIT (GodotSteam); the Steamworks redistributables (`libsteam_api.dylib`, `steam_api64.dll`, `libsteam_api.so`) are Valve's, shipped under the Steamworks SDK terms |
| **Minimum Godot** | 4.4 (`compatibility_minimum` in `godotsteam.gdextension`) |
| **Installed** | 2026-12-21 at `res://addons/godotsteam/`, trimmed to macOS universal, Windows x86_64 and Linux x86_64 (Steam Deck). Android, arm64 Linux and 32-bit builds were removed, with their lines in the `.gdextension` file |
| **Editor plugin** | `plugin.cfg` is GodotSteam's self-updater (it calls the Asset Library and can replace `addons/godotsteam`). **Not enabled** in `project.godot`: the extension loads without it. Update by hand: download, check the hash, replace the folder, note it here |
| **Verified against** | Godot 4.7.2.stable.official, macOS (Apple Silicon), headless and windowed, 2026-12-21 |

## What was verified on 4.7.2 (ADR-0015 Engine Compatibility, NOT SOURCEABLE items)

Probe: a `SceneTree` script run with `--headless` that reads `ClassDB` and calls the singleton.

| Item | Result | How |
|------|--------|-----|
| 1. Loads in 4.7.2 (macOS editor) | **Yes.** `Engine.has_singleton("Steam")` true; `Steam.get_godotsteam_version()` returns `4.24` | Probe. Windows and the export templates are **not yet checked**; macOS export signing/notarisation with `libsteam_api.dylib` is **not yet checked** (the GodotSteam dylibs are ad-hoc signed; Valve's dylib is signed by Valve, team `MXGJJ98X76`) |
| 2. `steamInitEx` and the Steam ID | **Partly.** `steamInitEx(480, false)` returns a Dictionary `{status, verbal}`; with the Steam client not running it returns `status 1, "Could not determine Steam client install directory."` **in 1 ms** (no hang), so solo play is never blocked. A signed-in init and the 64-bit ID as `int` are **not yet checked** (needs the client running and signed in) | Probe |
| 3. A Steam `MultiplayerPeer` | **Class present.** `SteamMultiplayerPeer` extends `MultiplayerPeerExtension`, methods: `create_host`, `create_client`, `host_with_lobby`, `connect_to_lobby`, `add_peer`, `get_peer`, `get_peer_id_for_steam_id`, `get_steam_id_for_peer_id`, `set_server_relay`, `set_no_delay`, `set_no_nagle`. Working with `SceneMultiplayer` RPCs is **not yet checked** | `ClassDB.class_get_method_list` |
| 4. Lobbies (create, invite, join) | Not yet checked (needs two Steam accounts) | — |
| 5. Unforgeable guest Steam ID | Not yet checked (`getAuthSessionTicket` / `beginAuthSession` exist) | — |
| 6. Steam Deck detection | **No Deck query in 4.24** (no method containing "deck" on `Steam`). Use the `SteamDeck` environment variable (`"1"` on a Deck), read by `SteamPlatform.is_steam_deck()` | Probe |
| 7. Relay round-trip time | Not yet checked | — |
| 8. Overlay Exit Game kill time | Not yet checked | — |

## API used by the project (all through `src/multiplayer/steam_platform.gd`)

| Call | Returns | Notes |
|------|---------|-------|
| `Steam.steamInitEx(app_id: int, embed_callbacks: bool)` | `Dictionary {status: int, verbal: String}`; status 0 = OK | Passing the app id means no `steam_appid.txt` is needed for development. `embed_callbacks` false: Main calls `run_callbacks()` each frame |
| `Steam.run_callbacks()` | — | Once a frame while Steam is up |
| `Steam.getSteamID()` | `int` (64-bit) | 0 means no user; stored and sent as a decimal `String` (ADR-0008) |
| `Steam.getPersonaName()` | `String` | The display name in co-op |
| `Steam.steamShutdown()` | — | At process quit |
| `Steam.isSteamRunning()` | `bool` | Not used yet |

Calls not used yet but present: `createLobby`, `joinLobby`, `getAuthSessionTicket`, `beginAuthSession`, `getCurrentGameLanguage`, `getAppID`, `isSubscribed`, `initRelayNetworkAccess`.

## Rules for this project

- Only `SteamPlatform` and `NetTransport` (and, through them, `NetSession`) touch GodotSteam (ADR-0015 Implementation Guidelines).
- The development app id is **480** (Valve's Spacewar) until the store app id exists: `SteamPlatform.DEV_APP_ID`.
- Tests never start Steam: Main skips `start()` when the save root is not the player's (`SaveLoad.default_root`), and unit tests pass a fake singleton.
- Do not mix the GDExtension with a GodotSteam **module** build (a precompiled editor); export with the normal Godot templates.
