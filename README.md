# Floor 404

**First-person liminal walking simulator** built with **Godot 4.7**. Tagline: **Reality Not Found.** No monsters, weapons, visible player body, or persistent HUD. The tension comes from an ordinary office after everyone else has gone, then from records and rooms that stop agreeing with each other.

The older subtitle "The Null Pointer" is a retired working title. A luminous Ground Floor ending is also retired. The ending is intentionally undecided. Narrative direction lives in `docs/`. Panel, elevator, and save behavior that is already in the scenes stays as implemented until a change is explicitly approved.

> **v0.10.0** starts on Floor 4. The 49 readable entries include 22 on Floor 3, 19 on Floor 4 and eight on Floor 5. Five optional records on Floor 5 tell the story of [the second copy](docs/FLOOR_5_NARRATIVE.md). Each working eight-wire board repairs one elevator and autosaves. Floor 5's up car remains out of service. The S5 card unlocks the switchback stair to Floor 6. Restoring power on Floor 6 opens the lift to Visitor Services on Floor 7. Floors 3 through 10 are playable.

[System requirements](#system-requirements) · [Windows x64 builds, installation and updates](#windows-x64-playtest-builds)

## System requirements

These are **estimated requirements** for the Windows playtest. Both configurations require a 64-bit processor and operating system.

| | Minimum | Recommended |
|---|---|---|
| OS | Windows 10 64-bit | Windows 10 or 11 64-bit |
| Processor | Intel Core i5-7200U or equivalent | Intel Core i5-8400 or AMD Ryzen 5 2600 |
| Memory | 8 GB RAM | 16 GB RAM |
| Graphics | NVIDIA GeForce GTX 950M or equivalent | NVIDIA GeForce GTX 1660 or AMD Radeon RX 5600 XT |
| DirectX | Version 12 | Version 12 |
| Storage | 1 GB available space | 1 GB available space on SSD |
| Input | Keyboard and mouse | Keyboard and mouse |
| Graphics preset | Low at 1280 × 720 | High at 1920 × 1080 |

**Performance reference.** In a [fixed corridor view on Floor 4](docs/DEVELOPMENT_ROADMAP.md), the GTX 950M at 1080p with VSync off measured 17–22 FPS on High, about 31 FPS on Medium and about 39 FPS on Low. Performance varies by room and viewing direction. High is the default. On older laptops, try **Graphics → Medium** or **Low** in the main menu.

## Documentation map — read before implementing

| File | Purpose |
|---|---|
| [`docs/GAME_VISION.md`](docs/GAME_VISION.md) | Current tone, pillars, and ending restraint |
| [`docs/STORY_AND_LORE.md`](docs/STORY_AND_LORE.md) | Current narrative direction. Ambiguity is intentional |
| [`docs/ENVIRONMENTAL_STORYTELLING.md`](docs/ENVIRONMENTAL_STORYTELLING.md) | Notes, terminals, wall text, and the pilot target |
| [`docs/BUILDING_DESIGN.md`](docs/BUILDING_DESIGN.md) | Future floor targets. Do not rebuild a finished floor to match a target count |
| [`docs/PUZZLE_DESIGN.md`](docs/PUZZLE_DESIGN.md) | Future puzzle variety. The existing eight-wire panel stays |
| [`docs/DEVELOPMENT_ROADMAP.md`](docs/DEVELOPMENT_ROADMAP.md) | Verified progress and the next slice of work |
| [`gameplay_progression.md`](gameplay_progression.md) | Implemented panel, elevator, and save rules, plus what is still unbuilt |
| [`level_design_logic.md`](level_design_logic.md) | 4 m grid and the floors that exist |
| [`architecture_design_patterns.md`](architecture_design_patterns.md) | Godot services, including the story catalog |
| `README.md` | Entry point, toolchain, and how to run the current build |

## Toolchain

| Tool | Purpose | Version referenced in existing project documentation |
|---|---|---|
| Godot | Engine and scene editor | 4.7.2, Forward+ |
| Blender | Modular geometry, props | 5.2 LTS |
| BlenderKit / Blendkit | Catalog and imported props | Blender addon 3.21.3; Godot addon 0.7.2 |
| GIMP | Textures and decals | Current stable |
| Audacity | Sound editing | Current stable |
| VS Code / Cursor | Optional GDScript editing | Workspace: `floor404.code-workspace` |

Versions are those recorded in the existing README, not freshly validated installations.

## Project structure (existing and planned)

```text
floor-404/
  README.md
  gameplay_progression.md
  level_design_logic.md
  architecture_design_patterns.md
  docs/                         # Current creative direction
  godot_project/
    project.godot               # Main scene: scenes/title.tscn
    scenes/
      title.tscn
      office_level.tscn         # Floor 4
      floors/floor_03.tscn
      floors/floor_05.tscn      # Floor 5, corporate wing and service wing
      floors/floor_06.tscn      # Technical Services
      floors/floor_07.tscn      # Visitor Services
      player.tscn
      ui/electrical_panel_ui.tscn
      modular/
    scripts/
      game_state.gd             # Autoload
      save_manager.gd           # Autoload
      floor_registry.gd         # Autoload
      floor_transition.gd       # Autoload
      electrical_panel.gd
      electrical_panel_ui.gd
      story/                    # Catalog, reader, Floor 4 placements
```

Godot's `.godot/` cache should not be committed.

## Opening and running the current prototype

1. Open Godot's Project Manager and import `godot_project/project.godot`.
2. The main scene is `scenes/title.tscn`.
3. Press **F5**. New Game loads Floor 4. Continue loads `user://savegame.json` when that file exists.
4. Controls: **WASD** move, **Mouse** look, **E** interact, **Esc** pause during exploration (**Cancel** resumes, **Exit to Menu** saves progress and returns to the title, **Quit** closes the game from the title), **F11** or **Alt+Enter** toggle fullscreen. No jump or crouch. Looking at a note, terminal, or wall line shows `E — Read`.
5. `scripts/office_level.gd` builds Floor 4. `scripts/floor_03_level.gd` builds Floor 3. `scripts/floor_05_level.gd` builds Floor 5. Do not regenerate Floor 3 or Floor 4 to match a target room count.

## What exists vs. what must change

| Feature | Current build | Still ahead |
|---|---|---|
| Floor 4 office | Playable. Story entries are added after the builder finishes | Keep the layout |
| Floor 3 labyrinth | Built in code. 85 rooms. Open ten distinct room doors to access the electrical rooms. 22 story notes and its own quiet ambience layer | Do not regenerate it |
| Floor 5 | 55 rooms. Open ten distinct room doors on this floor to access the electrical rooms. Down car still uses the eight-wire panel. Up car is out of service. An S5 card opens the maintenance stair, which leads to Floor 6 | Return freely through the stair door |
| Floor 6 | [Technical Services](docs/FLOOR_6_DESIGN.md) has 45 furnished rooms, ringing phones and CRT instructions for the cooling and transfer puzzle | Restore the lift to Floor 7 |
| Floor 7 | [Visitor Services](docs/FLOOR_7_DESIGN.md) includes reception, three pairs of controlled rooms and a badge return sequence | The closing call unlocks Floor 8 |
| Floor 8 | Records and filing | Closing the job unlocks Personnel |
| Floor 9 | Personnel and witness review | Answer the final call to reach Staff Recreation |
| Floor 10 | Staff Recreation and Change Ends | The result saves. Floor 11 remains unavailable |
| Movement and E ray | In `player.gd` | — |
| Eight-wire panel | In the cabinet UI. Correct seats stay until Esc. Completion autosaves | In-editor playtest of every wire case is still worth doing |
| Elevator travel | A repaired button loads the destination scene | Floor 4's two shafts still share one "car is here" lamp |
| Save / Continue | `user://savegame.json`, version 1, plus optional `discovered_entries`, `world_flags` and `opened_doors` | — |
| Floors 1–2, 8–15, basements | Registry ids only. Travel is refused | Build one floor at a time |
| Ending | Not built. The old white-light Ground Floor ending is not the current story | Decide later |
| Journal UI | Discovery ids are saved for it | Do not build the journal yet |

Floor 4's door script can still move the "car is here" lamp between its two shafts. That leftover is separate from the travel button, which loads Floor 3 or Floor 5 after the matching panel is repaired.

## Modular kit (existing convention)

**4 × 4 meters is the required structural grid**, not a suggestion. Godot uses 1 unit = 1 meter. Existing examples:

| Asset | Dimensions / rule |
|---|---|
| `floor_4x4.tscn` | 4×4 m, thickness 0.2 m, walking surface local Y=0 |
| `wall_4x3.tscn` | 4 m wide, 3 m tall, thickness 0.2 m |
| `door_frame.tscn` | 4 m module, 1.2×2.4 m opening |
| Structural placement | Origins at module cell corners, positions in multiples of 4 m on X/Z |

The Godot modular kit includes carpet, concrete, ceiling, walls, windows, and light-panel scenes. The office uses imported `.glb` assets including `carpet_4x4.glb`, `wall_4x3.glb`, `door_frame.glb`, and `door_leaf.glb`. Keep existing origins when replacing meshes.

## Existing gameplay scripts (documented inventory)

| Script | Role |
|---|---|
| `scripts/office_level.gd` | Runtime office floor construction |
| `scripts/player.gd` | Character movement, camera, footsteps, interaction ray |
| `scripts/elevator_doors.gd` | Sliding cabin doors |
| `scripts/elevator_panel.gd` | Loads the registered destination floor when the elevator id is set and repaired. An empty id still hops between two cabins |
| `scripts/interactable.gd` | Interaction base |
| `scripts/door.gd` | Hinged/sliding doors, locks, audio |
| `scripts/checkpoint_zone.gd` | Temporary last safe transform |
| `scripts/hazard_zone.gd` | Fade/respawn |
| `scripts/ui/fade_overlay.gd` | Fullscreen fade |

Current README documentation described hazard fade-out around 0.1 s and fade-in around 0.15 s; actual timing should be checked in the scripts before making it a hard requirement.

## Blender → Godot workflow

1. Use Metric units (scale 1.0); model in meters.
2. Keep structural pivots aligned with the existing 4 m grid. Blender is Z-up; Godot is Y-up; verify the glTF conversion.
3. Apply rotation/scale (`Ctrl+A`) before export.
4. Export glTF 2.0 Binary (`.glb`) and import into the Godot project; preserve original modular pivots.
5. For props, prefer ~1K textures when appropriate for the original lower-end GPU target; profile before increasing resolution.
6. Add and validate collisions for imported models; don't assume downloaded props include gameplay collision.

Existing Blendkit props described in the original project include office and wooden chairs, folding chairs, tables, CRT, keyboard, tower, cooler, fridge, extinguisher, ladder, plants, shelves, copier, cabinet, and camera. Their precise on-disk paths should be verified in the project before editing.

## GIMP and Audacity

- GIMP: keep editable `.xcf` sources outside the Godot project; export PNG textures for walls, grime, signage, windows, and floor materials.
- Audacity: keep editable source projects outside Godot. HVAC, fluorescent hum, rain, thunder, and door clips are still outstanding. Walking already plays `audio/step_sound.mp3` (Pixabay id 14903, walking hits only).
- Surface names described for a later footstep pass: `carpet`, `tile`, `marble`, `concrete`, `water`, `metal`. The floors are not in those groups, so every step uses the one hard-floor recording.

## Save system — implemented

- New Game clears progression and starts on Floor 4.
- Finishing an eight-wire panel activates its mapped elevator and writes the save.
- Continue uses the saved `current_floor` and its `ContinueSpawn` marker. Older saves can fall back to `last_activation_floor`.
- Version 1 accepts optional `world_flags` for the S5 card and stair unlock. Legacy activation of the condemned up car cannot restore service.
- Wrong wires leave earlier correct seats in place while the board is open. Esc discards an unfinished board. Partial wires are not written.
- Reading a story entry appends its id to `discovered_entries` and writes the same save. That write does not change the Continue floor, repaired panels, or an open puzzle board.
- A save from before `discovered_entries` existed still loads. Unknown story ids are ignored.
- Reading the same entry again does not store a second copy.

The registry still describes a Basement 2 master panel and a ground-floor trip. Those scenes are not built, and the old white-light ending is not the current narrative plan.

## Regression tests on Windows

Use an imported Godot 4.7.2 checkout. From the repository root, run the first command for headless checks or the second for the same suite with six windowed screenshots.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File godot_project/tests/run.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File godot_project/tests/run.ps1 -Capture -TimeoutSeconds 300
```

The launcher defaults to the local Godot installation. Pass `-Godot 'C:\path\to\Godot.exe'` for another location. Use the engine executable directly so the timeout controls the engine process. The default limit is 180 seconds, with a 45-second transition watchdog and a 3,000-frame cap.

Run through the launcher. It redirects child-process `APPDATA` to a new temporary directory and compares live save SHA-256 digests before and after. The test scene refuses to write unless Godot resolves the expected isolated path and no save exists there. Failed runs leave their temporary logs for diagnosis. A successful run prints `REGRESSION PASS` and exits with code zero.

`-Capture` replaces the six PNGs in [final_acceptance](docs/screenshots/phase4b/final_acceptance/). Both modes use dummy audio. The tests drive the player capsule and call interaction methods directly. Manual input, discoverability and listening still need playtesting.

Extend [regression.gd](godot_project/tests/regression.gd) with floor-specific checks. Keep transition observers outside the departing scene. Update the catalog baseline only when new entries are approved.

## What to build next

1. Walk the Floor 3 notes and listen to Floor 3 and Floor 4 in a window. The rendered close-ups are not a substitute for pressing E on each note.
2. Walk both Floor 4 wire boards and one elevator trip, and the two Floor 3 boards the same way.
3. Take the S5 card, climb to Floor 6, interact with the fire door and return through the black door under the EXIT sign. Check Continue on each side.
4. Answer a desk phone on Floor 6, read both CRT records and finish the transfer. Ride to Floor 7 and check Continue before and after the badge return. Verify that returning to Floor 6 works.
5. Build later floors one at a time. Give them their own puzzles. Do not copy the wire board onto every floor. Recorded ambience, licensed music, and a subjective mix are still outstanding and do not block that work.

Do not mark a feature implemented until it has been tested in Godot. A headless scene load is not a playtest.

## Windows x64 playtest builds

**v0.10.0** starts in fullscreen on Windows. Press **F11** or **Alt+Enter** to switch between fullscreen and windowed mode at the title screen or during play. Players need only the installer or the portable ZIP.

Choose **Graphics** in the left menu above Quit before starting a session. High (default), Medium and Low render the 3D world at 100%, 80% and 65% of each display dimension respectively. Medium and Low also reduce shadow resolution and filtering. Menus retain full resolution. The choice persists in `user://graphics.cfg` independently of game progress.

### Build the next version

Run these commands in PowerShell. Adjust the checkout path if necessary.

```powershell
Set-Location 'C:\projects\floor-404'
powershell -NoProfile -File .\packaging\windows\build.ps1 -Version 0.10.0
```

Use three numeric components (`major.minor.patch`). **Reusing a version replaces its files.** Omitting `-Version` defaults to `0.10.0`. Choose a new number to preserve previous builds. Before packaging, run the [Windows regression tests](#regression-tests-on-windows) and review the release notes generated by [build.ps1](packaging/windows/build.ps1). The version changes automatically, but the changelog description is written in the script.

### Build prerequisites

| Tool | Expected location |
|---|---|
| Godot 4.7.2 stable console executable | `C:\Gamedev\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe` |
| Matching Windows x64 release template | `%APPDATA%\Godot\export_templates\4.7.2.stable\windows_release_x86_64.exe` |
| Inno Setup 7 compiler | `%LOCALAPPDATA%\Programs\Inno Setup 7\ISCC.exe` |

Pass `-Godot` and `-Compiler` with full executable paths if the tools are installed elsewhere. Install the matching templates under the Windows account running the build.

The script stages a clean copy in `.cache\windows\build-<id>`, excludes editor plugins and tests, generates the 404 icon, exports with the [Windows preset](godot_project/export_presets.cfg) and compiles the [installer](packaging/windows/Floor404.iss). If a step fails, inspect the logs in the staging directory printed at startup. Staging copies can be removed after the process exits.

### Find and verify the packages

Wait for the final `Release` message and a zero exit code. The example produces these local files, excluded from Git.

```text
releases\v0.10.0\
    Floor404_Setup_v0.10.0.exe
    Floor404_Portable_v0.10.0.zip
    README.txt
    CHANGELOG.txt
    SHA256SUMS.txt
```

From the repository root, set `$version` to the build you want to check. This example verifies all four files listed in the v0.10.0 manifest.

```powershell
$version = '0.10.0'
$folder = ".\releases\v$version"
Get-Content -LiteralPath "$folder\SHA256SUMS.txt" -ErrorAction Stop | ForEach-Object {
    $expected, $file = $_ -split '  ', 2
    $actual = Get-FileHash -LiteralPath "$folder\$file" -Algorithm SHA256 -ErrorAction Stop
    if ($actual.Hash -ne $expected) { throw "Checksum mismatch for $file" }
    Write-Output "OK  $file"
}
```

### Install, play and update

- **Installer** — Run the Setup EXE. It installs for the current user under `%LOCALAPPDATA%\Programs\Floor 404` by default. The desktop shortcut is optional. For an update, close the game and run the new installer under the same Windows account.
- **Portable** — Extract the entire ZIP into a new folder. Keep `Floor404.exe` and `Floor404.pck` together. Launch `Floor404.exe` for Forward+ with Direct3D 12.
- **Compatibility** — If the standard renderer fails, use **Floor 404 - Compatibility** in Start or run `Compatibility.cmd` in the extracted folder. This requires OpenGL 3.3 support.
- **Save protection** — The editor, installed game and portable build share `%APPDATA%\Godot\app_userdata\Floor 404\savegame.json` under the same account. **New Game replaces progress.** Use Continue to resume. Close the game and back up the save folder before testing upgrades. Uninstalling leaves saves in place.

### Validation and distribution

Version 0.6.0 passed installation, payload comparison, startup in both graphics modes and uninstallation on Windows 10 build 19045 with a GTX 950M. A full exported playthrough, an in-place upgrade and Windows 11 hardware testing remain outstanding. The packages are unsigned. Review third-party asset permissions and code signing before public distribution.
