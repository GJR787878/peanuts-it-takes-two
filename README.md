# It Takes Two for Peanuts Native

It Takes Two (`010092A0172E4000`, Switch 1.0.2 / v131072) as a Peanuts Native profile: a converted
`game.tsv`, the catalog rows, and a CI build that produces a Peanuts launcher APK carrying
`libnxhost_010092A0172E4000.so`.

**Status: provisional.** The profile is converted from the working
[nx2android port](https://github.com/GJR787878/nx2android-it-takes-two) and has not run on a
Peanuts device yet. Read [docs/OPEN.md](docs/OPEN.md) before expecting the game to boot.

## What is here

| Path | What |
|---|---|
| `profile/dm/games/010092A0172E4000/game.tsv` | the profile, in Peanuts' key set |
| `profile/dm/games/010092A0172E4000/README.md` | the game note Peanuts asks for (Status / Tested on / Builds / Open) |
| `profile/peanuts/games.tsv.row` | the catalog row, for a pull request |
| `profile/peanuts/kits/games/010092A0172E4000.tsv` | the kit change log |
| `scripts/apply-profile.sh` | clones Peanuts at a pinned commit and drops the profile in |
| `scripts/build-apk.sh` | builds the APK locally, with the on-device packer stage |
| `.github/workflows/build-apk.yml` | the same build in CI, APK as an artifact |
| `docs/CONVERSION.md` | what transfers from nx2android and nx2Arm, and what does not |
| `docs/RUN.md` | install, Prepare, play, and what each failure means |
| `docs/OPEN.md` | the unverified list |
| `tools/npdm_check.py` | reads `main.npdm` for the address-space type and system resource size |

## Why the APK has to be rebuilt

Peanuts is not a tool with an external profile package. The games it can build are compiled into
the APK: one `libnxhost_<title ID>.so` per game, built from `android/host` with that game's profile
inside. `nxGames` decides the list, and `gradle` refuses a title ID with no `dm/games/<title ID>/game.tsv`.
So a profile that is not in the tree at build time cannot be used at run time.

```sh
./scripts/apply-profile.sh ~/src/peanuts-native
cd ~/src/peanuts-native/android/app
./gradlew assembleDebug -PnxGames=010092A0172E4000 -PnxPackStage="$HOME/nxstage/stage"
```

`-PnxPackStage` is not optional: without it the build stops ("The APK carries the on-device
packer"). `scripts/build-apk.sh` builds that stage first with `android/ondevice/build.sh`.

## What still has to happen on a device

The APK only carries the host and the packer. The game itself is packed on the phone from your own
dump (keys, firmware, base NSP/XCI + update), which takes 5-40 minutes. See
[docs/RUN.md](docs/RUN.md). No game data, keys or firmware are in this repository.

## License

The patch and profile files here are GPL-3.0-or-later, matching
[igawa6/peanuts-native](https://github.com/igawa6/peanuts-native) (which is GPL-3.0-or-later over an
MIT engine, `seedds/nxnative`). An APK built from it is GPL-3.0-or-later as a whole. See
[NOTICE.md](NOTICE.md).
