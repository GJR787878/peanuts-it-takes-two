# What had to change, and what did not

The port of *It Takes Two* is a profile plus a build. The nx2android port
(`GJR787878/nx2android-it-takes-two`) carries nothing that Peanuts Native imports:
Peanuts has no way to load an external profile, and its pack is built on the phone
from the player's own dump, not shipped inside the APK.

## Changed in the peanuts-native tree

| Path | Why |
|---|---|
| `dm/games/010092A0172E4000/game.tsv` | the profile itself. `android/app/build.gradle` refuses a build whose `-PnxGames` title has no `game.tsv` |
| `peanuts/games.tsv` (one row) | the name the app and the README table show; search only, the build does not need it |
| `peanuts/kits/games/010092A0172E4000.tsv` | kit notes and version line; a game without one gets `1.0.0` |

Generated on the device by Prepare, never committed: `shader_map.tsv`,
`shader_pairs.tsv`, `pso_pairs.tsv` (`scripts/pack_android.py` runs
`dm/gfx/tools/shader_split.py`), and `c1_full.tsv` / `cb_extent.tsv` from
`dmsh_build.py`.

## Carried over from the nx2android port

Only measurements and identities:

- build ID `v131072` = 1.0.2, `main=c4067e8cb3258656d8e9b448ee31aa38`,
  `subsdk0=d0f13015e5badf2243d60a2bc9b978dd`, `sdk=3644a6760469451cabc99f00c540acc2`
- the memory partition (`mem_reserve` / `mem_alias` / `mem_stack` / `app_pool` / `sys_resource`)
- the 30 → 60 fps result the `fps_target` row rests on (p50 16.6–16.7 ms, GPU p50 10.2–11.1 ms)

## Not carried over, and why

| nx2android | Peanuts Native |
|---|---|
| `android.tsv` (frame limiter, resolution tables) | `fps_target` and `hle_fpslock.c`, which writes Unreal's own `t.MaxFPS` / `rhi.SyncInterval` by name |
| profiles zip, DLC unlock files | the app reads the player's own dump and DLC; nothing is injected |
| `porter/ue_inline.py` (`FShaderMapResourceCode`) | `shader_split.py`'s `ue_inline_shaders` already reads inline shaders: UE 4.18 zlib, UE 4.27 LZ4, and `oodle_inline=True` for the `{u64 raw, u32 comp, Oodle}` records of v6 paks |
| the 259 MB ported APK with its pack | Peanuts builds the pack on the device |

## The keys the profile still needs

- `address_space 39` is commented out until `main.npdm` META+0xc says type 3.
- `mem_used` stays at the 64 MB default until a run shows the rewritten modules exceed it.
- `fps_target 60` is provisional: the rewriter must find `t.MaxFPS` in IT2's `main`,
  otherwise the host keeps the game's own present interval and the cap does not apply.

See `docs/OPEN.md` for what a first device run has to answer.
