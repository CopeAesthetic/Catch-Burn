<!-- PROTOTYPE - NOT FOR PRODUCTION -->
<!-- Question: Can Godot 4.7 Forward+ build the Retro Rendering frame and hold the 3:1 shade gap? -->
<!-- Date: 2026-11-30 -->

# Steam Deck frame-time test

**Status:** ready to run. **AC-31, the Deck tint cost and the Deck GPU-timer check are all NOT ASSESSED until the owner runs this on a Steam Deck.** No Deck was available when the test was built. Nothing below has run on one yet.

## What it answers

| # | Question | Source | Pass line |
|---|---|---|---|
| 1 | **AC-31**: at 1280×800 on a home-pond-like scene at Dusk, with YAK LOCKED (vibrance 1.0 plus blur), CRT on and vertex wobble on, profiled for 60 s | `design/gdd/retro-rendering.md`, Acceptance Criteria | 99th-percentile frame ≤ **16.67 ms**, **and** post pass + upscale + CRT average ≤ **1.0 ms** of GPU time, in the same run. If it fails, apply rule 17 (step 7) |
| 2 | Per-object tint cost (rule 18): 500 cubes with the instance-uniform tint against `land_notint.gdshader`, as GPU time | REPORT.md, "Per-object tint cost" | No threshold in the GDD: record the number |
| 3 | Does `RenderingServer.viewport_get_measured_render_time_gpu` return real numbers on the Deck's Vulkan driver? It returns 0 on macOS Metal | REPORT.md, AC-31 row | `gpu_timers_return_numbers YES` |
| 4 | ADR-0001 acceptance conditions 1–3 (Deck part): the AC-31 run with **every world mesh on the tint-capable shader**, **128 shade wedges drawn inside the water shader**, and "upscale + CRT" timed **with the HUD hidden**. ADR Risks also asks to profile **sky radiance** while the clock moves | `docs/architecture/adr-0001-rendering-pipeline.md`, Status and Risks | Same AC-31 lines as #1, from this run. The sky line has no threshold: record it |

One run of the `--perf` mode answers all of them in about 3 minutes.

## What the perf run does

`main.gd`'s `run_perf()`, started with `-- --perf`:

1. Forces the output to 1280×800 (internal 432×270) and sets 20:30 (mid-Dusk, between `dusk_start_hour` 19 and `night_start_hour` 21). It also sets Brightness 1.0, vibrance 1.0, the YAK blur at full strength, CRT on, wobble on and dither on.
2. Adds 4 Ember omni lights in view, standing in for the home pond's woodstove, beer sign, shack window and lighter. This is rule 3's `max_local_lights`, so rule 17's second step (4 → 2) has something to cut.
3. Applies ADR-0001's production choices to the scene (the `info` lines record each one):
   - **Shade inside the water shader** (`shaders/water_shade.gdshader`, Decision §5). The water plane tests each fragment against the wedge list with a point-in-quad test, replacing the prototype's overlay mesh. The list holds **128 wedges** (`max_casters`): the 6 trees plus 122 synthetic casters spread across the view. The casters have no meshes, so this measures the shade cost, not 122 more trees.
   - **Every world mesh on the tint-capable land shader**, with `tint_colour` and `tint_w` 0 set on each, as production's tint route would. The water plane is the one exception.
   - **`Sky.radiance_size` at its minimum** (32).
4. Saves one frame as `_frame.png`, as proof of the setup, with the debug HUD showing. Then it **hides the HUD** and warms up for 10 s while shaders compile.
5. Samples **every frame for 60 s**, HUD hidden. For each frame it records the wall-clock frame time and the GPU time of the five viewports:

   | Viewport | What it draws | Counted as |
   |---|---|---|
   | world | the 3D world at 432×270, including the water-shader shade | world |
   | blur | YAK blur, horizontal pass | **post + upscale + CRT** |
   | post | YAK blur vertical pass, Brightness, vibrance, dither | **post + upscale + CRT** |
   | out | nearest upscale to 1280×800 and CRT (the HUD is hidden here) | **post + upscale + CRT** |
   | root | copies `out` to the window | reported, not counted. This is a prototype-only extra copy that a production build would not have. It is still inside the wall-clock frame time |

6. Adds 15 s with the HUD shown, for reference (`hud_on_…` rows).
7. Adds 15 s with the clock moving from 19:00 to 21:00, which changes the sky uniforms every frame (`sky_clock_…` rows). It compares world GPU time with the static AC-31 sample.
8. Runs the tint test: 10 s each of no cubes, 500 `land_notint` cubes, 500 tinted cubes (`tint_w` 0.25), then the two cube runs again. It records world-viewport GPU time, plus the median and p99 frame-time difference.
9. Writes the files and quits by itself.

Flags (after the `--`):

| Flag | Default | Use |
|---|---|---|
| `--perf` | — | Starts the run |
| `--out=<dir>` | next to the binary | Where the files go |
| `--taps=4` | 8 | Rule 17 step 1: `yak_blur_taps` 8 → 4 |
| `--lights=2` | 4 | Rule 17 step 2: `max_local_lights` 4 → 2 |
| `--secs=<n>` | 60 | Length of the AC-31 sample. Keep 60 for the AC |
| `--wedges=<n>` | 128 | Shade wedges in the water shader (0–128). Keep 128 for ADR-0001 |

`--water-shade` also works with `--capture`. It re-runs AC-12 and the other captures with the water-shader shade and writes them to `retro-shade-2026-11-30/water-shade/`, so the overlay-mesh evidence stays as it is. That is ADR-0001 condition 3's Mac part. It is not part of the Deck test.

## You need

- The Mac with Godot 4.7.2 at `/Applications/Godot.app`.
- A Steam Deck (LCD or OLED: note which), plugged into power.
- One way to move a file: a USB stick formatted **exFAT** with a USB-C adapter or hub for the Deck, or the Mac and the Deck on the same Wi-Fi.

---

## Step 1: Install the export templates (Mac, once)

> `docs/engine-reference/godot/` says **nothing** about export templates, export presets, Linux export or the Steam Deck. Its only related line is the `--export-debug <preset>` flag in `current-best-practices.md`. The steps below come from the Godot 4.7.2 binary itself and the official release page. The binary holds the mirror-list URL, the `.tpz` format and the template file names. The release page has the file and its SHA-512.

**Check first.** Templates for this editor live in:

```text
~/Library/Application Support/Godot/export_templates/4.7.2.stable/
```

If that folder holds `linux_release.x86_64` and a `version.txt` that reads `4.7.2.stable`, skip to step 2. **On the owner's Mac this was done on 2026-11-30.**

**Way A, in the editor (easiest):**

1. Open the Godot editor and any project, for example this prototype.
2. Menu **Editor → Manage Export Templates…**
3. Leave the mirror on **Official Releases mirror** and click **Download and Install**. It is about 1.3 GB.

**Way B, by hand:**

1. Download `Godot_v4.7.2-stable_export_templates.tpz` (1,281,349,702 bytes) and `SHA512-SUMS.txt` from <https://github.com/godotengine/godot/releases/tag/4.7.2-stable>.
2. Check it. The two hashes must match:

   ```bash
   grep export_templates SHA512-SUMS.txt
   ```

   ```bash
   shasum -a 512 Godot_v4.7.2-stable_export_templates.tpz
   ```

3. A `.tpz` is a zip with a `templates/` folder inside. Unpack it into the versioned folder:

   ```bash
   unzip -q Godot_v4.7.2-stable_export_templates.tpz -d /tmp/godot-tpz
   ```

   ```bash
   mkdir -p ~/Library/Application\ Support/Godot/export_templates/4.7.2.stable && mv /tmp/godot-tpz/templates/* ~/Library/Application\ Support/Godot/export_templates/4.7.2.stable/
   ```

The folder name must equal the contents of `version.txt` (`4.7.2.stable`). If it does not, the editor reports the templates as missing.

## Step 2: Export the Linux build (Mac)

The preset is `prototypes/retro-shade-concept/export_presets.cfg`. It is named **Linux**, targets x86_64, embeds the PCK so the build is **one file**, and writes to `build/linux/`, which is gitignored.

```bash
cd "/Users/copeaesthetic/Claude Repo/Catch-Burn/prototypes/retro-shade-concept" && mkdir -p build/linux
```

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Linux" build/linux/retro-shade.x86_64
```

Check it is a Linux x86-64 program:

```bash
file build/linux/retro-shade.x86_64
```

You should see `ELF 64-bit LSB executable, x86-64`. In the editor, the same export is **Project → Export… → Linux → Export Project**, with **Export With Debug** unticked.

## Step 3: Get it onto the Deck

1. On the Deck, switch to **Desktop Mode**: press the **Steam** button, then **Power → Switch to Desktop**.
2. Make a folder for it. In Dolphin (the file manager), go to your home folder (`/home/deck`) and create the folder `retro-shade`. In Konsole, the same is `mkdir -p ~/retro-shade`.
3. Copy `retro-shade.x86_64` into `~/retro-shade/`. Pick one way:

   **USB stick (exFAT).** Copy the file onto the stick on the Mac, then plug the stick into the Deck through the USB-C adapter or hub. Dolphin lists it under **Devices**, mounted at `/run/media/deck/<stick name>/`. Copy the file into `~/retro-shade/`.

   **Network (scp over SSH).** On the Deck, in Konsole:

   ```bash
   passwd
   ```

   Run that only if you have never set a password for the `deck` user. Then start SSH and get the Deck's address:

   ```bash
   sudo systemctl start sshd
   ```

   ```bash
   ip -4 addr show | grep inet
   ```

   On the Mac, using the Deck's `192.168.x.x` address:

   ```bash
   scp "/Users/copeaesthetic/Claude Repo/Catch-Burn/prototypes/retro-shade-concept/build/linux/retro-shade.x86_64" deck@<deck-ip>:~/retro-shade/
   ```

   Afterwards, stop SSH on the Deck with `sudo systemctl stop sshd`.

   **SD card.** This works only with a card formatted **exFAT** on the Mac. A card the Deck formatted itself is ext4, which macOS cannot write. On the Deck it mounts under `/run/media/deck/<card name>/`. Copy the file into `~/retro-shade/` from there. Do not run it from the card.

4. Make it executable. Copying usually drops the permission. In Konsole:

   ```bash
   chmod +x ~/retro-shade/retro-shade.x86_64
   ```

   In Dolphin, the same is right-click → **Properties → Permissions → Is executable**.

## Step 4: Quick check from Konsole (Desktop Mode)

This proves the build starts and the GPU timers work. It takes about 3 minutes. Don't touch the Deck while it runs: the camera is fixed on purpose, and it quits by itself.

```bash
cd ~/retro-shade && ./retro-shade.x86_64 --fullscreen -- --perf --out=$HOME/retro-shade
```

The last lines it prints are the results, ending in `PERF DONE -> /home/deck/retro-shade/perf_….tsv`. If `gpu_timers_return_numbers` says **YES**, question 3 is answered. Desktop Mode runs under KDE rather than Steam's compositor, so keep this run as supporting evidence. Use step 5's Game Mode run for AC-31.

## Step 5: The AC-31 run (Game Mode, as a player would run it)

1. Still in Desktop Mode, open **Steam** and go to **Games → Add a Non-Steam Game to My Library… → Browse…**. Set the file type to **All Files**, pick `/home/deck/retro-shade/retro-shade.x86_64`, then **Add Selected Programs**.
2. In the library, right-click it, then **Properties…**. Under **Launch Options**, enter:

   ```text
   --fullscreen -- --perf --out=/home/deck/retro-shade
   ```

3. Go back to Game Mode with the **Return to Gaming Mode** icon on the desktop.
4. Before launching, open the **Quick Access** menu (the **…** button), then **Performance**:
   - Set **Framerate Limit** to **Off** or **Disable Frame Limit**. With a limit on, frame times pin at 16.7 ms and the p99 reads as a false fail.
   - Leave the TDP and GPU clock at their defaults. Players run with defaults.
   - The Performance Overlay may stay on. It costs almost nothing, but note it if you use it.
5. Launch it from the library and wait about 3 minutes until it returns to the library by itself.
6. Write down the Deck model (LCD or OLED), the SteamOS version (**Settings → System**) and that it was plugged in.

## Step 6: Bring the results back

The run writes three files to `/home/deck/retro-shade/`. The time stamp and settings are in each name, so re-runs never overwrite each other:

| File | What it holds |
|---|---|
| `perf_<date>-<time>_taps8_lights4.tsv` | Device info, the stats table and the `result` lines. This is the evidence |
| `perf_…_frames.tsv` | Every frame's wall-clock and per-viewport GPU times, for later analysis |
| `perf_…_frame.png` | The frame that was profiled, as proof of the Dusk, YAK and CRT setup |

Copy all of them into the repo at `production/qa/evidence/retro-shade-2026-11-30/`, next to the Mac `results.tsv`. Use the stick, or `scp` from the Mac:

```bash
scp "deck@<deck-ip>:~/retro-shade/perf_*" "/Users/copeaesthetic/Claude Repo/Catch-Burn/production/qa/evidence/retro-shade-2026-11-30/"
```

Add a line to `REPORT.md`'s AC-31 row with the Deck model, the SteamOS version and the mode (Game or Desktop).

## Step 7: Read the result, and the rule 17 fallback

Open the `.tsv`. The `result` lines at the bottom answer the questions:

```text
result  gpu_timers_return_numbers             YES   (world viewport: 0 of 4210 samples are 0, mean 2.140 ms)
result  ac31_frame_p99_le_16.67ms             PASS  (p99 12.800 ms over 4210 frames, 60.0 s)
result  ac31_post_upscale_crt_mean_le_1.0ms   PASS  (mean 0.610 ms = blur + post + out GPU)
result  sky_clock_world_gpu_vs_static         +0.020 ms  (moving clock … vs AC-31 static …)
result  tint_cost_500_cubes_world_gpu         +0.030 ms  (tint … vs land_notint …; no cubes …)
result  tint_cost_500_cubes_frame             median +0.010 ms, p99 +0.050 ms  (tint minus land_notint …)
```

*(The numbers above show the format. They are not real Deck numbers.)*

**Pass:** AC-31 passes only when **both** `ac31_…` lines say **PASS** in the **same** file, from a Game Mode run at 1280×800 with the frame limit off. The `info window` line should read `1280x800`. For ADR-0001, the same file's `info shade` line should read `128 wedges sent`, and `info tint` should list every visible world mesh except the water plane.

**Fail:** either `ac31_…` line says **FAIL**. Then apply rule 17 in order, re-running step 5 each time. Change only the launch options:

1. **Blur taps 8 → 4.** Launch options:

   ```text
   --fullscreen -- --perf --taps=4 --out=/home/deck/retro-shade
   ```

   If both lines PASS, AC-31 passes with `yak_blur_taps` 4 on the Deck. Record that.

2. **Still failing: also cut local lights 4 → 2.** Launch options:

   ```text
   --fullscreen -- --perf --taps=4 --lights=2 --out=/home/deck/retro-shade
   ```

   If both lines PASS, AC-31 passes with taps 4 and `max_local_lights` 2 on the Deck.

3. **Still failing after both steps:** rule 17 has no third step. The 270 lines, dither, fog and the shade gap never change. Stop and bring back every file. The stats rows show where the time goes:
   - `ac31_world_gpu` high means the 3D scene is the cost, not the post chain. The 128-wedge water-shader test is inside it. A re-run with `--wedges=0` shows how much of it the shade costs. That run is a diagnostic only, never the AC run.
   - `ac31_post_upscale_crt_gpu` over 1.0 means the post chain is.
   - `ac31_root_gpu` is the prototype's extra window copy. If it is large, part of the miss is a prototype artefact that production would not have.
   - The frame time can also miss on the CPU side, with GPU times low. That points at script or driver cost, not rendering.

   That becomes a finding for the rendering ADR, not a pass.

`gpu_timers_return_numbers NO` makes the 1.0 ms line read `NOT MEASURED`. The frame-time line is still valid. See Troubleshooting.

The **tint cost** has no pass line in the GDD. Copy both `tint_cost_…` lines into REPORT.md's "Per-object tint cost" row: the world-GPU delta, and the median and p99 frame deltas that ADR-0001 condition 2 asks for. The GDD's AC-33 is a logic test of the tint math, not a performance test.

The **sky radiance** line has no threshold either. A large positive `sky_clock_world_gpu_vs_static` means sky-uniform updates still re-render radiance at size 32 (ADR-0001 Risks). Record it for the ADR session.

The **ADR-0001 conditions 1–2** are met by the same Game Mode file that passes AC-31, with the tint rows recorded. Condition 3's Deck part is the `info shade` line (128 wedges) in that file. Its Mac part (AC-12 with `--capture --water-shade`) and condition 4 (off-axis fog) are separate Mac runs. When the evidence is in, the ADR session runs `/architecture-decision accept ADR-0001`.

---

## Fallback: a Linux or Windows PC with a Vulkan GPU

**This is not the Deck and cannot pass AC-31.** A desktop GPU is several times faster than the Deck's. Use it only to:

- confirm the GPU timers return numbers on Vulkan (question 3, for desktop Vulkan only);
- see the split between world and post costs and the tint delta in relative terms.

No export is needed. Install Godot 4.7.2 for that OS from <https://godotengine.org/download/archive/4.7.2-stable/>, copy the `prototypes/retro-shade-concept/` folder over, and run it from the editor binary:

- **Linux:**

  ```bash
  ./Godot_v4.7.2-stable_linux.x86_64 --path retro-shade-concept --fullscreen -- --perf --out=$HOME/retro-shade-perf
  ```

- **Windows (PowerShell).** Vulkan is the Windows default through 4.7.2, per `docs/engine-reference/godot/modules/rendering.md`. The `--rendering-driver vulkan` flag below just makes that explicit:

  ```text
  .\Godot_v4.7.2-stable_win64_console.exe --path retro-shade-concept --rendering-driver vulkan --fullscreen -- --perf --out=C:\retro-shade-perf
  ```

Set the display to 1280×800, or check the `info window` line, and turn any driver frame cap or vsync override off. Bring the files back to the same evidence folder, and add **"PC, not Deck"** and the GPU name to the REPORT.md note.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `Permission denied` | `chmod +x ~/retro-shade/retro-shade.x86_64` (step 3.4) |
| The Game Mode launch returns to the library at once | Run step 4 from Konsole to see the error |
| No `.tsv` appears | Check the `--out` folder exists. The first printed line names the exact path |
| Many frames at exactly 16.6–16.7 ms and a p99 just over 16.67 | A frame limiter is on. Turn it off (step 5.4) and re-run |
| `info window` is not `1280x800` | Add `--fullscreen`. The frame is still rendered at 1280×800, but the window copy is scaled |
| `gpu_timers_return_numbers NO` on the Deck | Export a debug build and re-run it: `--export-debug "Linux" build/linux/retro-shade-debug.x86_64`. If it is still NO, the 1.0 ms line stays NOT ASSESSED. Bring the files back: this is itself the answer to question 3 |

## Verified and not verified (2026-11-30)

| Item | State |
|---|---|
| `--perf` runs end to end and writes the `.tsv`, `_frames.tsv` and `_frame.png`, including the ADR-0001 additions | **Verified on the Mac** (Metal, 5 s sample). It logged `128 wedges sent, 128 with a corner in view`, `56 visible world meshes on land.gdshader with instance uniforms set; 1 others (water plane)` and `radiance_size 0` (= 32). As expected, Metal's GPU timers read 0 and the run reports `NO` / `NOT MEASURED`, not a pass. Mac frame times jumped between about 0.9 and 8.6 ms with window presentation, so they mean nothing for AC-31 |
| The profiled frame is Dusk, with YAK blur, vibrance 1.0, CRT, Ember lights and the water-shader wedges | **Verified** by eye on the Mac `_frame.png`. The wedge union is hard-edged |
| Water-shader shade keeps AC-12's C ≥ 3.0 | **Checked on the Mac as a correctness check, not as evidence.** `--capture --water-shade` wrote to the scratchpad, not `production/qa/evidence/`. The strict 6–14 m patch gave **30 of 30 PASS**, worst C **3.065**, the same as the overlay-mesh evidence. The 25 m one-row patch reads 2.988 as before, the known geometry limit. AC-2 read back exactly. The official condition 3 evidence is the ADR session's run into the evidence folder |
| Export templates installed; Linux export produces an x86-64 ELF | **Verified** (re-exported 2026-12-01 with the ADR-0001 additions: 73.6 MB, `water_shade.gdshader` packed). The 4.7.2 templates were downloaded from the GitHub release, checked against its `SHA512-SUMS.txt` (match) and installed to `~/Library/Application Support/Godot/export_templates/4.7.2.stable/` on this Mac, so step 1 is already done here. Step 2's command exported `build/linux/retro-shade.x86_64`: 73.6 MB, `ELF 64-bit LSB executable, x86-64`, PCK embedded. `git check-ignore` confirms `build/` is ignored |
| The build runs on SteamOS; GPU timers on RADV/Vulkan; Game Mode launch options | **Not verified**: no Deck |
| AC-31, the Deck tint cost and the Deck GPU-timer check | **NOT ASSESSED** until the owner runs steps 3–7 |
