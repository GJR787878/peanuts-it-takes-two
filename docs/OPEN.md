# Open items before this is more than provisional

Everything here needs the game's own dump and a phone; none of it can be settled
from the repository alone.

1. **`address_space 39`.** Read `main.npdm` META+0xc, bits 1-3: `39` (type 3) means the
   row must be uncommented, because Unreal's `nninitStartup` reserves a 62 GB region
   that only the console's 64 GB alias region holds.
2. **Shader split.** `Nuts/Content/Paks/Nuts-Switch.pak` holds the material shaders
   inline in its cooked packages. `shader_split.py` `ue_inline_shaders(oodle_inline=True)`
   covers that record layout, but IT2's pak version, its encryption and the names inside
   `Engine/GlobalShaderCache-*.bin` are unverified. If the split comes out short, the fix
   is a profile key (`shader_groups`), not engine code, unless the pak index turns out to be
   AES-encrypted in a way `uepak.py` does not read.
3. **`mem_used`.** Raise it only if `nnMain` returns at once (the `mem_used` note in
   `dm/games/README.md`, the Age of Calamity case).
4. **`fps_target 60`.** The row assumes the rewriter finds Unreal's `t.MaxFPS` in IT2's
   `main`. Check the log line `frame step: game time … of real time`; 60 that runs at double
   speed means the limit was not written.
5. **sRGB / present path.** The nx2android port's fallback never actually reached
   `present_one()`. Nothing was changed here: decide from a device log, not in advance.
6. **Tier A/B logs.** Upstream `CONTRIBUTING.md` asks for both before a profile is reviewed;
   without them this stays a provisional profile under `dm/games/010092A0172E4000/`.
