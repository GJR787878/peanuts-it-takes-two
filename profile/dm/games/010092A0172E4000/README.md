# It Takes Two — 010092A0172E4000

Peanuts Native profile for *It Takes Two*, Switch 1.0.2 (`v131072`), ported from
`GJR787878/nx2android-it-takes-two`.

## Status

Provisional, but the parts that can be checked off-machine are checked. No phone
run yet: `mem_used`, the frame-rate numbers and Tier A/B logs are still missing.

## Checked against the real dump

Done on the 1.0.2 XCI with `dm/peanuts/import` (nximport_cli) and the repo's own tools:

| what | value | how |
|---|---|---|
| modules | `main` 75,012,367 B, `subsdk0` 3,385,425 B, `sdk` 5,991,244 B | `nximport_cli cat` of `update/131072/exefs/*` |
| build IDs | `main=c4067e8cb3258656d8e9b448ee31aa38`, `subsdk0=d0f13015e5badf2243d60a2bc9b978dd`, `sdk=3644a6760469451cabc99f00c540acc2` | `dm/tools/nso.py` `build_id` |
| address space | `main.npdm` META+0xc bits 1-3 = 3 → **39-bit** | enables `address_space 39` |
| system resource | META+0x14 = `0x05000000` (80 MB) | matches `sys_resource` |
| RomFS | `Nuts/Content/Paks/Nuts-Switch.pak`, 10.73 GB, pak **version 11**, 236,434 files, Oodle + Zlib, not encrypted | `uepak.py list` over the direct RomFS view |
| global shaders | `Engine/GlobalShaderCache-GLSL_SWITCH.bin` **inside the pak**, 11,417,157 B raw, Oodle, 44 blocks | pak index |
| material shaders | inline in 56,216 `.uexp` entries of the same pak | pak index |

## Shader tables

`shader_split.py` ran against the dump through the zero-copy NSP-direct view
(`nsp-direct.tsv:romfs`, libnximport) and produced:

```
shaders: 32118 (compute 2171, geometry 81, pixel 24779, vertex 5087)
sources: game 29531, global 1565, engine 1022
variation pairs 5087
```

`sources global` proves the profile's `shader_groups GlobalShaderCache=global` row
matches: the global cache inside the pak is found and split.

The tables in this folder (`shader_map.tsv` 32,119 keys, `shader_facts.tsv`,
`shader_pairs.tsv`, `pso_pairs.tsv`, empty `shader_map.tsv.conflicts.tsv`) came from a
split whose Oodle streams the **ooz** worker decoded: a first split for a title has no
map for the game's own decoder to be checked against, so `ooz_split.begin` would refuse
ooz on a phone. A device Prepare re-splits with the game's own decoder and its `ooz_check`
compares against this map, so these tables are the thing that check runs on.

## Build

```
- defaults (recommended): upload the dump to the phone, add the game, Build
- from a PC:    ./gradlew apk -PnxGames=010092A0172E4000 -PnxPackStage=<stage>
```

The stage comes from `android/ondevice/build.sh <work> all` plus
`dm/peanuts/pack_worker/build.sh <work>/stage <work>/py/prefix/include/python3.14`.

## Open

- `mem_used` at the 64 MB default: raise it only if `nnMain` returns at once.
- `fps_target 60`: needs the rewriter to find Unreal's `t.MaxFPS` in IT2's `main`;
  check the `frame step: game time … of real time` log line.
- `pso_manifest.tsv` (a prewarm seed) needs a device run.
- Tier A/B logs are missing, so this is not a reviewed profile.
