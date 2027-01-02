# Floor 404 — Development Roadmap

## v0.10.0 — Private Windows build

Built the installer and portable ZIP in `releases/v0.10.0`. All 801 regression checks passed. Verified SHA-256 checksums, headless startup from the extracted ZIP and loading floor scenes 03–10 from the exported PCK. Installer execution and interactive playthrough remain untested.

## Additional furnishings on Floors 03–10

The [floor-by-floor preview](screenshots/room_furnishings.png) runs left to right, from 03 to 10. Handled 278 previously furnished spaces with 638 full-scale floor items and 156 tabletop props. The plan in room_furnishing_plan.gd lists wall positions, with no runtime random selection. Only rooms with existing furniture were considered. Technical shelving uses parts stock. Meeting and sorting tables carry books, pens and phones. Regression checks cover scale and collider overlap on all eight floors. [R40 seating](screenshots/f10/r40clear.png) moved four metres along the west wall. Regression checks compare all 41 exercise mats against imported furniture bounds.

## Break room appliances

All floors use 55 × 33 × 40 cm microwaves and 24 × 43 × 50 cm coffee makers (width × height × depth). Regression checks measure the placed meshes to within 1 mm.

## Restroom fixtures

Floors 03 through 10 share a 1.245 m wide vanity with an 82 cm counter and a 90 cm basin rim. Regression checks cover all four Floor 10 restrooms, including WC D in R61 with five stalls, four sinks, mirrors, tiles and an exterior sign.

## Floor 10 — Change Ends

[Staff Recreation](FLOOR_10_DESIGN.md) has a playable 65-room shell. Revision 02 breaks the corridors into 17 sections and gives 36 rooms irregular outlines. Grid checks passed for 640 cells and 129 openings. Both lifts and all puzzle stops remain connected without entering utility rooms. Godot 4.7.2 regression verified 127 clear doorways and 640 reachable cells with doors open. Zone finishes, lighting and door signs are in place. All 65 rooms now have static furniture, including exercise stations, twelve R47 dartboards and two stocked bookcases, twin table tennis courts with four paddles and mesh nets, three double-size first aid cabinets, a 1.20 m trolley, a wheelchair and two beds with matching 2 m privacy screens in R01, a tiled WC C in R51 with five stalls and four mirrored sinks, four foosball tables (three in R46 and one in R63), 21 Cybex 710T treadmills along the walls of R19, 15 X4000 bikes in R20, 40 arcade cabinets across six BlenderKit 1K variants, nine alternating trophies, 12 full-size server racks across eight rooms including Replay and Service, four wall boxes and three static control panels in R64, detergent shelving in R04, R15 and R52, cleaning stations in R05 and R12, nine round tables and three extra counters with refrigerators and two individually lit Blue Wolf pool tables with ten cues in two wall racks. R09 and R16 gained four workstations between them. R09 has three bookcases, R15 has ten cartons, R15 and R16 have ladders, and R23 gained two benches and eight lockers. R06 and R11 each have four showers on the north wall, two in the side alcove and two benches. Both shower rooms use the restroom wall and floor tiles. Exterior door symbols mark [R06 for men](screenshots/f10/men.png) and [R11 for women](screenshots/f10/women.png). Tile returns cover the exposed shower corners. R07 (men) and R10 (women) each have five enclosed stalls and four sinks with mirrors at Floor 04 scale. The west lift landing is clear. All exercise mats in R02, R18, R21, R22 and R40 measure 186 × 64 × 4 cm. R17 and R40 now use 72 adjustable dumbbells across six racks, four per shelf. Each measures 49 cm long with 22 cm plates. R17 also has three new bench presses. Both models use 1K assets. R04 and R52 each have four washers measuring 75 cm wide, 106.25 cm high and 68.75 cm deep. The furnished scene passed clearance and kitchen inventory checks. Change Ends and travel between 09 and 10 passed regression, including incorrect results and Continue. All six interaction rays passed with the five Floor 07 LED displays centred at 1.89 m and the animated R43 submit button. Ten additional LED notices at 1.89 m are independent of Match 17. All seven entrances to R42 and R44 require ten distinct room doors on Floor 10. The count survives Continue. Gallery glazing remains pending.

## Floor 09 planning

R07 has two CRT workstations in the [west alcove](screenshots/f09/west07.png) and [east alcove](screenshots/f09/east07.png), with a snack vending machine beside the water cooler.

All six server banks in R13, R18, R25 and R28 use the original Floor 06 dimensions (2.309 m wide, 2.058 m high, 0.662 m deep). Regression checks cover placement on the floor, dimensions and counts per room.

[Personnel](FLOOR_9_DESIGN.md) has a proposed 50-room layout and a witness identification puzzle. Revision 02 uses 36 irregular rooms and 12 corridor sections. All 480 grid cells connect with 96 doors open. Standalone Godot preview built. All 94 door sweeps and 480 cell centres passed with doors open. First furniture pass in all 50 rooms. With furniture in place, all 94 room doorways passed, all 10 stall doors operated and all 480 cell centres remained reachable with stalls closed. All 483 regression checks passed. The Second Chair is playable. Verified 08 to 09 and back, the six interaction targets, rejection feedback, badge unlock and pending and answered calls on Continue. All 507 checks passed. Answering the R14 phone releases the lift to 10, including on existing saves.

## Status definitions
- **Reported**: described by the project owner, not independently verified here.
- **Verified**: confirmed by inspecting project files. Not the same as an in-engine playtest.
- **Playtest pending**: implemented in code, not exercised in Godot during the 21 Nov 2026 audit.
- **Planned**: agreed design direction, not implemented.

Audit date: 21 Nov 2026. Engine features in `project.godot`: Godot 4.7, Forward Plus, Jolt Physics. Main scene: `res://scenes/title.tscn`.

## Verified implementation

| Area | Status | Evidence |
|---|---|---|
| Title, New Game, Continue | Verified in code. Headless run 23 Nov 2026. Not windowed. | `scripts/title_screen.gd`. New Game resets state, erases `user://savegame.json`, loads `scenes/office_level.tscn`. Continue loads that save and travels to `current_floor` at `ContinueSpawn`. An older save without `current_floor` uses `last_activation_floor`. |
| Save format | Verified in code. Headless run 14 Dec 2026 for the new field. | `scripts/save_manager.gd`, `scripts/game_state.gd`. Schema version 1. Atomic write through `savegame.tmp`. Unknown panel, elevator, story, and `world_flags` ids are dropped. Optional `world_flags` may list `f05_stair_key` and `f05_stair_unlocked`. An older file without that field still loads. Partial wire state is not written. `game_completed` is stored and never set. |
| Floor graph | Verified in code. | `scripts/floor_registry.gd`. IDs `F01`–`F15`, `B1`, `B2`, `G`. Only `F03`, `F04`, and `F05` have scene paths. Other travel attempts log an error and do not change floors. |
| Electrical panel | Verified in code. Headless run 23 Nov 2026. Not windowed. | Eight wires. Pairing is a stable shuffle of `panel_id`. A correct seat stays while the UI is open. A wrong seat does not clear earlier seats. Esc discards an unfinished board. Completion calls `GameState.complete_panel`, turns the wall lamp green, activates the mapped elevator, and writes the save. A finished panel reopens read-only. |
| Floor 4 panels and elevators | Verified in code. | `F04_DOWN_PANEL` / `F04_DOWN` toward Floor 3, `F04_UP_PANEL` / `F04_UP` toward Floor 5. The imported cabinet forwards E to the nearest panel. The 3D node is the status lamp. The puzzle is `scenes/ui/electrical_panel_ui.tscn`. |
| Floor 3 | Verified by generator report from the current script. Arrival and return exercised headless on 23 Nov 2026. Rooms not walked. | `scenes/floors/floor_03.tscn` runs `scripts/floor_03_level.gd`. Report written 18 Nov 2026, after that script's last edit: 85 rooms, 203 hall cells, 506/506 cells reachable, 2 non-panel one-door rooms. Both panels and both elevators are present. Storage and utility ladders use the Blendkit ladder at its native size, the same as Floor 4 (1.84 m tall, 1.15 m deep). |
| Floor 4 layout | Verified by reading the builder. Not a stored room count. | `scenes/office_level.tscn` runs `scripts/office_level.gd`. Static reconstruction of its cell and wall marks: 676 walkable cells (66 in the original south wing, 610 in the expansion), two elevator cars, one long corridor, and about 82 doorway-separated volumes. This is larger than the 65-room design target. Do not rebuild it to match that target. |
| Floor 5 | Built 14 Dec 2026. Headless capsule climb and save checks passed. Not a mouse walk of every room. | `scenes/floors/floor_05.tscn` runs `scripts/floor_05_level.gd`. 55 rooms, all reachable. Down car `F05_DOWN` still uses the eight-wire panel. Up car `F05_UP` stays out of service. The S5 card opens stair S5. The upper landing does not travel. |
| Movement and interaction | Verified in code. | `scripts/player.gd`. WASD, mouse look, E, no jump, no body mesh. Ray length 2.5 m. No general interaction prompt. `E — Read` appears only while the ray is on a story entry. No InputMap `interact` action. |
| Door knobs | Measured in Godot 4.7.2 and shown in a rendered close-up of both door faces. Not walked in play. | `models/blendkit/spherical_handle.glb` is the free Blendkit spherical handle. `scenes/modular/door_frame.tscn` uses it on both faces of the shared door (floors 3, 4, and 5). Stall bars and the red EXIT bars on floors 3 and 4 use the same mesh at the old handle's width. Leaf size, collision, and swing are unchanged. Floor 5's locked EXIT had no handle mesh. |
| Environmental storytelling | Verified by a Godot 4.7.2 load of Floor 4 and rendered close-ups of all ten entries. | `scripts/story/`. Ten catalog ids, reader, prompt, and placements. Two story CRTs are opaque black with green text. The other 57 CRTs keep their original emission. |

## Do not rewrite
- `scripts/office_level.gd` and `scenes/office_level.tscn` geometry, cabinet positions, panel IDs, and spawn markers.
- `scripts/floor_03_level.gd` and `scenes/floors/floor_03.tscn`.
- Panel solution rules, elevator IDs, and the save schema's existing fields.
- `scripts/standard_floor.gd` still contains an unused Floor 3 layout. The live Floor 3 is `floor_03_level.gd`. Leave that unused branch alone unless a cleanup is approved.

## Documentation
`docs/` governs tone, ambiguity, future puzzles, and the ending. The root specs now describe the implemented panel, elevator, and save behavior, and they mark the white-light Ground Floor ending as retired. "The Null Pointer" is a retired working title. The title screen subtitle is "Reality Not Found".

Floor 4 still pairs its two shafts as one shared car for the door indicator. The cabin button loads the destination scene once that panel is repaired. Leave that pairing alone during story work.

`scripts/floor_exit.gd` quits the game, and nothing calls it. Floor 4's red doors are solid props. Floor 3's red EXIT uses `LockedExit` and only beeps.

## Phase 0 — Audit and alignment
Done as a file audit on 21 Nov 2026. The follow-up playtest list is still open.

## Phase 1 — Environmental storytelling pilot
Implemented on 21 Nov 2026. A headless load of Floor 4 and a rendered close-up of each entry passed the same day. A person has looked at the Ellis desk, the security CRT, and the service tag in play. This pass did not walk the eight-wire board or ride an elevator.

Shipped:

- `scripts/story/story_catalog.gd` — ten stable ids.
- `scripts/story/story_readable.gd` — terminal, paper, and wall body. Local +Z faces the reader.
- `scripts/story/story_reader.gd` — Esc to close. Suspends movement.
- `scripts/story/story_prompt.gd` — `E — Read` while the ray is on an entry.
- `scripts/story/floor_04_story.gd` — placements, called at the end of Floor 4 startup.
- `GameState.note_discovery` — optional `discovered_entries` on save version 1. Continue floor unchanged.

Phase 1 put the protagonist desk on the front-middle cubicle at `(2.1, 0, 43.5)`. Phase 2A moved that identity into the private office. The cubicle is an ordinary stall again.

Headless run of a temporary audit scene (removed after the run), Godot 4.7.2:

- An old save dictionary without `discovered_entries` kept `F04_UP_PANEL`, `F04_UP`, and Continue floor `F03`.
- Duplicate and unknown story ids were dropped.
- The first read of an id saved it. The second read did not duplicate it.
- Reload from `user://savegame.json` restored the ids, the panel, and Continue floor `F03`.
- All ten readables were in the built Floor 4. A ray from the readable face hit that readable. None sat within 0.7 m of a panel, cabinet, elevator, or door node origin.
- The nameplate's +Z points south, toward the approach from spawn.

A later run the same day rendered a close-up of every entry with the Forward+ renderer. The words were upright and inside their plates. The meeting-room lines were scaled down so they no longer ran past the plate. The Ellis and security tubes were black, with no desktop picture behind the green text. The other CRT materials still had emission enabled. Pressing E on each entry with a mouse, and walking the wire board, were not part of that run.

## Gameplay regression — 23 Nov 2026
Headless integration run on Godot 4.7.2. A temporary scene drove the live title buttons, cabinet ray, panel UI, elevator travel, and save file, then the scene was removed. No gameplay script or floor layout was changed. The player's existing `user://savegame.json` was copied aside and restored afterward (Continue floor remained `F05`).

Result: 0 failures. This was not a windowed playtest. Nobody looked at the rendered frame, walked with the mouse, or dragged a wire by hand.

Automated checks that passed:

- Project import, every script under `res://scripts`, and every scene, glb, png, and jpg under `res://scenes` and `res://models` loaded. No missing resource and no script error.
- New Game on the title screen starts on Floor 4 with no save. Both panels are incomplete and both elevator lamps are red. Each cabinet opens its own panel.
- On the Floor 4 down board, a wrong socket leaves the board empty. A correct seat stays when the next socket is wrong. Drag seats the next wire without clearing the first. Esc closes an unfinished board and does not write it. Reopening starts empty with the same pairing. Finishing the board turns that lamp green, activates only `F04_DOWN`, and saves the panel, the elevator, and the ten story ids. The up elevator stays inactive. Reopening the finished board is read-only, and Esc leaves the save in place.
- Floor 4 down loads Floor 3 with the player at `FromF04`, on a floor, input restored, and the save floor set to `F03`.
- An unrepaired Floor 3 down does not travel and does not rewrite the save. After `F03_DOWN_PANEL` is solved, the button still stays on Floor 3 because Floor 2 has no scene. The log line `elevator F03_DOWN has no destination scene` is the expected refusal. The save bytes are unchanged.
- Continue from the title loads Floor 3 at `ContinueSpawn` with the panels and all ten story ids.
- Floor 3 up loads Floor 4 at `FromF03`. Floor 4 up then loads Floor 5 at `FromF04`. Both Floor 4 elevators stay active together.
- Solved Floor 5 up stays on Floor 5. The log line `elevator F05_UP has no destination scene` is the expected refusal for Floor 6, and the save is unchanged. Floor 5 down loads Floor 4 at `FromF05`.
- All ten Floor 4 readables have face text, a positive scale, a floor in front of the face, and a ray that hits that readable. Their collision does not overlap a panel, elevator, door, cabinet, or Floor 4 spawn capsule. Opening each one shows the catalog title and body, appends the id once, and does not change the floor or the panels. Reading the first id again does not duplicate it.
- New Game after that progress deletes the save and clears panels and discoveries. The close notification then writes schema version 1 with floor `F04` and empty lists, and that file loads.
- An in-memory save with no `discovered_entries` kept its real panel and elevator. Unknown panel, elevator, and story ids were dropped. A `current_floor` of `F02` fell back to `F04` without dropping the panel.

The only warnings were those three unknown-id drops, produced on purpose by the harness.

## Phase 2A — Protagonist's private office
Implemented 28 Nov 2026. New Game starts inside the office behind the first east door of the south corridor. `ContinueSpawn`, `FromF03`, and `FromF05` are unchanged.

- Cells `(1, 1)`, `(2, 0)`, and `(2, 1)`. The existing corridor door is the entrance. One new wall closes the north side of cell `(2, 1)`, using the same wall mark as the rest of the floor. The elevator lobby stays reachable through the other corridor doors. The down elevator and the down-panel closet stay reachable.
- Spawn `(9.4, 0.05, 1.4)`, yaw `−π/2`, looking east at the desk.
- The desk reuses the conference table, CRT, keyboard, tower, and swivel chair. The south shelf and the folder on it stay. The shared-room chairs that sat on the spawn were removed. This room has no separate filing cabinet.
- `f04_ellis_note` and `f04_ellis_terminal` keep their ids and now sit on this desk. The terminal text is an ordinary end-of-shift checkout. `BUILD 2003.04 — FAILED` is `f04_build_fail`, on the computer at `(26, 26)`.
- The desk nameplate reads `A. ELLIS / SOFTWARE ENGINEERING / DESK 4-12`.

Visual polish, 28 Nov 2026, after the windowed office review:

- The desk uses everyday pieces already in the project: books and a folder on the shelf, a coffee cup taken from `office_workplace.glb`, a pencil cup, a small sticky-note pad, a short plant, and a waste bin. There is no calendar model in the project, so the desk calendar is a small printed card, not a new download.
- The Ellis desk has its own matte dark-wood material. Other conference tables are unchanged.
- New Game looks 10 degrees down. The spawn position is unchanged, and Continue, `FromF03`, and `FromF05` stay level.
- `f04_ellis_terminal` is monospace, left aligned, green on black. The catalog text and id are unchanged. `f04_build_fail` is unchanged.
- A corridor nameplate beside the office door reads `A. ELLIS / SOFTWARE ENGINEERING / 4-12`. It has no collision.
- The northeast corner of the office has the same floor palm used in the other rooms: purple pot, pink stand, native size, at `(10.78, 0, 6.92)`. The small plant on the desk stays.
- The north wall, west of that palm, has another bookshelf with the usual book stacks, at `(8.90, 0, 7.60)`. A wooden chair sits to its right, at `(7.85, 0, 7.54)`, facing into the room.

## Phase 2B — The Disappearance
Implemented 28 Nov 2026. Ellis's office layout, spawn, pitch, nameplate, and the earlier eleven ids are unchanged. The northeast corner palm was added after this pass. Eight new Floor 4 entries use the existing reader. The catalog now has 19 ids.

The new lines are off the office, on reachable desks, and not on one corridor. Sealed rooms east of the office were left empty. `f04_interrupted_log` does not repeat 18:07; that clock stays on Ellis's terminal and on `f04_active_session`. The badge log and the server rack keep their old text. `BUILD 2003.04 — FAILED` stays at `(26, 26)`.

Headless load: 0 failures. Every readable answered a ray from its face. None sits within 0.7 m of a door, panel, or elevator button. An old save dictionary kept its panel, elevator, and known story id, and dropped an unknown id. A dictionary with two of the new ids kept both and the elevator. The player's `user://savegame.json` was not rewritten. The wire board was not dragged again, and the elevators were not ridden; those scripts were not edited.

Phase 2C — Atmospheric Audio and Lighting is in. See `docs/AUDIO_AND_ATMOSPHERE.md`. No recorded audio files exist, so the beds are synthesized and the music drone is a stand-in. Lighting changes are Floor 4 only: less bloom, lower specular on this floor's generated materials, and a slower flicker that no longer includes the private office. The player's save was not rewritten. This was not a windowed listen.

## Phase 2 — Expand and refine
Not started. Do not start it on the strength of the headless run.

1. Floor 3's story set is in. See Phase 3. Do not add another batch unless a later pass asks for it.
2. Measure furnishing cost and navigation on the existing floors before adding props.
3. Redesign Floor 5 only after choosing whether it stays a normal two-panel floor or becomes the broken-elevator / stairwell floor.

## Later phases
Floors 1, 2, 6–15, both basements, and Ground Floor have registry slots and no scenes. Build them one floor at a time, each with its own puzzle idea, after the Floor 4 story pilot is accepted. Keep the ending ambiguous until an ending is explicitly chosen.

## Graphical confirmation still open
The 23 Nov 2026 run did not open a window. Still worth doing by hand before any new floor or story work:

- Look at both Floor 4 wire boards. Correct seats should stay visibly connected, and a wrong plug should not pull them off.
- Walk the ten Floor 4 texts and confirm the words are upright and readable. Confirm a note does not catch the player in a doorway.
- Ride Floor 4 down to Floor 3 and Floor 4 up to Floor 5, and ride both back. Confirm the fade and the landing spot.

## Phase 2C — Atmospheric audio and lighting
Implemented 1 Dec 2026. Floor 4 only.

- Buses: Master, Music (−6 dB), Ambience (−2 dB), SFX (0 dB). The autoload `Atmosphere` holds one music player. `FloorAtmosphere` is a child of Floor 4 and is freed with the scene.
- The music loop is generated: eight seconds of a low drone, eight seconds of silence. Ellis's office keeps that player at −80 dB. There is no licensed music file.
- Building sound is one HVAC loop and one electrical loop, crossfaded across eleven zones, plus eight grouped spatial sources (two cubicle bays, the server racks, both panel closets, both elevators, one far corridor). Story CRT hums are unchanged. No per-desk players.
- Footsteps play the Pixabay recording `step_sound.wav` (id 14903), walking hits only. Doors still have no open/close clips. The locked beep and the panel relay are unchanged.
- Floor 4 glow is lower (intensity 0.26, bloom 0.05, HDR threshold 1.15). Flicker no longer drops a tube to 8%, and the private office is not on the flicker list. Panel lamps and elevator indicators were not edited. Floor 3 and Floor 5 were not edited in this phase. Phase 3 later gave Floor 3 its own lights and ambience.

Headless check, Godot 4.7.2: 0 failures. Office music stayed down, the electrical bed rose in the server room and fell back in the office, a second Floor 4 load did not add a second music player, and Floors 3 and 5 had no Floor 4 atmosphere. Catalog size stayed 19. The Ellis desk was still at `(10.969, 0, 1.527)`. `user://savegame.json` hash matched the copy taken before the run. Rendered frames are in `docs/screenshots/phase2c/`. No windowed listen and no gameplay recording.

Still outstanding, and not a reason to stop later floors: recorded HVAC, fluorescent, fan, and door clips; a licensed music recording in place of the drone; and a subjective mix judged in a window. Walking already uses the approved Pixabay step recording.

## Phase 3 — Floor 3 environmental storytelling
Implemented 8 Dec 2026. The labyrinth was not regenerated. Rooms stayed at 85, halls at 203, and reachability at 506 / 506. Doors, both elevators, both panels, `ContinueSpawn`, `FromF04`, and `FromF02` are the same markers.

Twenty-two new ids, all prefixed `f03_`, use the existing catalog, reader, and discovery list. The nineteen Floor 4 ids and their bodies are unchanged, including `LOCAL TIME: 18:07` and `BUILD 2003.04 — FAILED`. Notes sit on desks, meeting tables, and one break table that were already in the rooms. Stronger lines are farther from all three arrivals. Many rooms have no new text. The list, wording, and measured centers are in `docs/ENVIRONMENTAL_STORYTELLING.md`.

Five of the ordinary desks also got one existing prop on the side opposite the note: a pencil cup, a folder, or a short stack of books. No new models were downloaded. Empty rooms were left empty.

Floor 3 audio is a separate node, `scripts/audio/floor_03_atmosphere.gd`. It claims `"F03"` and releases that id when the scene is freed. The arrival halls hold the stand-in drone at −80 dB. Electrical hum is the two panel closets, not a constant bed. Six spatial sources cover the panels, a mid-floor utility hum, the server bay, one distant vent, and one break-room vent. There is no player per room, and no voice, whisper, or extra footstep. The drone is still not the final score. Zones are written up in `docs/AUDIO_AND_ATMOSPHERE.md`.

Floor 3 glow is intensity 0.16, strength 0.7, bloom 0.03, HDR threshold 1.2. The old flicker that dropped a tube to 8% now dips to 72%. Meeting rooms sit at energy 0.92, offices at 1.12, break rooms at 1.35. Storage and utility tubes stay dimmer. Panel lamps and elevator indicators were not retouched. Floor 4 and Floor 5 scenes were not edited.

Headless check, Godot 4.7.2: 0 failures. All 22 faces answered a ray. None sits within 0.7 m of a door, panel, or elevator button. Text matches the catalog. Scale is not mirrored. Both panel ids and both elevator ids are present. Freeing Floor 3 cleared `active_floor` and the spatial sources. Floor 4 then claimed `"F04"` with its eight sources, the Ellis plant, and the north shelf, and no `f03_` node. A second Floor 3 load still had one music player. The player's `user://savegame.json` hash matched the copy taken before the run. Rendered frames are in `docs/screenshots/phase3/`.

Not done in a window: walking the notes, listening to the mix, riding both Floor 3 elevators, and opening both Floor 3 wire boards.

## Phase 4A — Floor 5 design
Drafted 8 Dec 2026 and approved before Phase 4B. The plate, the stair puzzle, and the save-field decision are in `docs/FLOOR_5_DETOUR.md`.

## Phase 4B — Floor 5 construction
Built 14 Dec 2026. The 22-cell prototype is no longer the live scene. `standard_floor.gd`, Floor 3, and Floor 4 were not edited. The wire puzzle was not edited.

The floor has 55 rooms on 95 cells. All 55 are reachable from the down lobby. Service and corporate bands meet at the south, middle, and north. Eleven rooms are single-neighbor dead ends, including the sealed upper landing. Corporate rooms are carpeted, with the existing desks and CRTs and warmer lights. Service rooms are concrete, with racks, cabinets, and shelves, and cooler lights.

`F05_DOWN` still returns to Floor 4 at the existing `FromF05` marker after the eight-wire repair. `F05_UP` keeps its id and sets `hold_out_of_service`. The north cabinet does not open the wire UI. A save that already activated `F05_UP` still leaves that car red and unmoving.

The stair was rebuilt on 15 Dec 2026 as an enclosed switchback. Twenty risers of 0.17 m, treads of 0.29 m, landings at 1.70 m and 3.40 m. A windowed capsule climbed to the upper door and walked back to the lobby. The lowest measured headroom on that path was 2.50 m. Frames are in `docs/screenshots/phase4b/stairwell_fix/`. A person has not yet walked it with the mouse.

The S5 card hangs on the facilities hook in the maintenance office. Taking it writes `f05_stair_key`. The stair then writes `f05_stair_unlocked` and stays unlocked. A failed save leaves the card in place. New Game clears both flags. The upper door never changes `current_floor` and never marks the game complete. Floor 6 is not built.

Three story ids were added: `f05_car_tag`, `f05_facilities_log`, `f05_stair_plate`. The catalog is 44. The nineteen Floor 4 bodies and the twenty-two Floor 3 bodies are unchanged.

Floor 5 audio claims `"F05"` and releases it when the scene is freed. Four spatial sources. The drone is still a stand-in.

Headless check, Godot 4.7.2: 0 failures. The player capsule climbed to y 3.22 and walked back out of the stair. Rays hit all three new notes. Legacy saves without `world_flags` loaded. An unknown flag was dropped. A blocked temp file left the card on the hook. Floor 4 still had the Ellis plant, the shelf, `FromF05` at `(-18.2, 0.05, 202.0)`, and eight spatial sources. Floor 3 was still 506/506. One music player throughout. The live save hash matched the copy taken before the run.

Rendered frames are in `docs/screenshots/phase4b/`. A person has not yet walked the floor with the mouse, listened to the mix, or ridden the down car in a window. A headless call into `FloorTransition.go_to` from the test harness did not return, so that ride was not repeated there. The registry still sends `F05_DOWN` to Floor 4 at `FromF05` and `F04_UP` to Floor 5 at `FromF04`.

## Phase 4B technical acceptance — 19 Dec 2026

Godot 4.7.2 passed 61 headless checks and 67 windowed checks with zero failed assertions. See the [Windows regression instructions](../README.md#regression-tests-on-windows). The tests used a fresh temporary user directory for each run. The live save SHA-256 matched before and after. No production scripts, story IDs or schema fields changed.

- Loaded Floors 3, 4 and 5, checked their arrival markers for built routes, and verified the 22 / 19 / 3 story catalog counts. Floor 5's builder reported 55 of 55 rooms connected. This graph treats doors as passable. A capsule settled safely at both Floor 5 spawn points.
- Eye-height rays reached the three clues and the card. The stair stayed locked until pickup. Both flags survived disk reload, and the card stayed hidden and the stair open on return. A version 1 save without flags or current floor retained its old up-car activation while the car stayed red and unavailable.
- The player capsule crossed the entrance, climbed both flights, turned on the intermediate landing and returned to the vestibule. Lateral collision probes met the guards on both flights and at the top. The upper door blocked the capsule and left the scene, progression and saved bytes unchanged.
- The down board kept a correct wire after a wrong attempt. All eight correct sockets activated the car and persisted. Both cabin calls worked in sequence, arriving at Floor 4's `FromF05` then Floor 5's `FromF04`. The test activated the Floor 4 return panel through GameState. Floor audio ownership changed and released, and the shared music player survived.
- The earlier missing return is reproducible with a caller attached to the departing scene. Scene replacement frees that caller before the final fade finishes. A persistent observer saw the transition finish and input resume in both modes. The original harness is unavailable for direct comparison. No transition change was needed.
- Reviewed [six player-camera captures](screenshots/phase4b/final_acceptance/) at 1280 × 720 using Direct3D 12 Forward+. The lower flight is dim. The stair and fire-door signs face the player, with small restriction text legible up close.

Some runs reported 12 ObjectDB instances at shutdown. Verbose reruns did not consistently reproduce this, so the cause remains open. The sandbox also denied Windows root certificate store access. The launcher tolerates that specific startup diagnostic for these offline tests.

## Elevator thresholds — 19 Dec 2026

The shared cabin now has two metal sills with a 35 mm recessed joint and two door guides. Walking collision is unchanged. All 61 headless checks passed. A windowed test opened all six elevators on Floors 3–5 and drove the player capsule across each threshold. [Eye-height views](screenshots/phase4b/thresholds/) show both cars per floor. The live save hash stayed unchanged. Godot reported seven texture RIDs and two ObjectDB instances at shutdown.

## S5 upper fire door — 19 Dec 2026

Closed the 19 cm gap behind the frame with a wall return and steel stop. [Views from below and the landing](screenshots/phase4b/door_frame/) checked in Godot. All 61 headless checks passed and the live save hash matched. Room layout, collision and sealed-door behavior are unchanged.

## Floor 5 furniture collision — 19 Dec 2026

Added static boxes from local mesh bounds for freestanding furniture and restroom fixtures. Desktop accessories and wall panels remain clear of interaction rays. No changes to Floors 3 or 4. Godot 4.7.2 passed 67 headless checks with the live save hash unchanged. Player-sized probes hit the tables, office chairs, shelves and copiers on all three floors (247 on F03, 181 on F04, 22 on F05). On F05 a 20 cm grid search from FromF04 with ordinary doors open reached all non-stair room and hall IDs outside the cars, including standing positions within interaction range of the three clues and S5 card. The stair traversal is tested separately. Manual checks of tight turns remain useful.

## Floor 5 doorway clearance — 19 Dec 2026

Room connectivity missed individual obstructions where another entrance was usable. Moved the reception desk, chair and copier, manager workstation, supply shelf, workshop ladder and bin. All 72 modular doorways now pass three player capsule sweeps across the threshold, extending 1.2 m into each side. All 68 headless checks passed. A windowed capsule crossed [reception](screenshots/phase4b/reception/desk.png) to the copier and [back](screenshots/phase4b/reception/return.png). The live save hash matched.

## Floors 3 and 4 doorway clearance — 19 Dec 2026

Adjusted three computer stations, three manager desks and the restroom divider depth on Floor 3. Moved the west meeting chair and two cubicles on Floor 4. Floor 3 retained all 22 story positions. A headless player capsule crossed all ten affected thresholds in both directions. The permanent suite now sweeps three lanes through 152 unlocked modular doorways on Floor 3, 77 on Floor 4 and 72 on Floor 5. One locked Floor 4 door is excluded. All 70 checks passed with the live save hash unchanged. The existing certificate-store and shutdown diagnostics recurred.

## S5 entrance wall

Recessed the stair enclosure behind the modular doorway to remove coplanar faces at z 51.92 and 52.12. Reviewed [four rendered views](screenshots/phase4b/s5_wall/) with the door closed and open. No stippling was visible. All 70 headless checks passed and the live save hash matched.

## Floor 5 down-panel lamp

Centered the status lamp on the wall at 2.10 m, matching Floor 4. Verified the cabinet link, [red](screenshots/phase4b/panel_lamps/F05_DOWN_PANEL.png) and [green](screenshots/phase4b/panel_lamps/F05_repaired.png) states and [side view](screenshots/phase4b/panel_lamps/side.png) in Godot. All 70 headless checks passed. Live save hash unchanged.

## Floor 5 desk and shelf details

Five of six desks have pencil cups and three have books. The facilities log desk stays clear. One meeting table also has both props. Each of four shelving units carries three stacks. A placement probe checked all four footprint corners of all 22 new objects against the supporting meshes and checked separation from other props and the log. Reviewed [rendered examples](screenshots/phase4b/furnishing/). All 70 regression checks passed. Live save hash unchanged.

## Shared lamp audio

Floors 3, 4 and 5 share the four-second ignitor loop through the Ambience bus. The original shallow dips on Floors 3 and 4 drive the same volume range as the deeper Floor 5 outages. Verified 93/93 flickering panels on Floor 3 and 158/158 on Floor 4, with a near/far camera test on each floor. All 87 checks passed. Listening assessment remains pending.

## Floor 5 lighting faults

The 23 intermittent panels now use a four-second mono loop from the locally supplied Pixabay recording 16995. A 150 ms crossfade joins the ends. Verified playback wrapping, proximity gating and all 83 regression checks. In-game listening remains pending.

Seven empty rooms have dead panels and reduced spill from adjacent fixtures. Thirteen of 26 furnished rooms and 10 of 34 corridor panels have independent outages with positional ballast buzz. The Ambience loop grows louder during each dip and stops outside the listener radius. [Player-height comparisons](screenshots/phase4b/f05_faults/) show the dark rooms and both lighting states. All 83 checks passed, including lamp counts, audio start/stop and recovery. Live save unchanged. Listening assessment remains pending.

## Floor 5 ceiling lights

All 90 standard ceiling bays now use the same visible light panel as Floors 3 and 4. Each panel replaces an existing light and retains its height, color, energy and falloff. The stairwell and lift cabins retain separate fixtures. Reviewed [four player-height views](screenshots/phase4b/f05_lights/). All 82 checks passed, including panel coverage, with an unchanged live save hash.

## Floor 5 server racks

Rotated the Parts rack 180 degrees in place. [Player-height views](screenshots/phase4b/f05_racks/) confirm all five racks face into their rooms. All 81 checks passed, including clearance at all 72 doors.

## Filing cabinets

The shared filing cabinet scene adds four opaque white fronts and steel pulls aligned with the imported labels. It replaces three-panel covers on Floors 3 and 4 and the open frame on Floor 5. All 81 checks passed, including 544 fronts across 136 cabinets. [Player-height views](screenshots/phase4b/cabinets/) supersede the earlier locker preview.

## Floor 5 furnishing pass

Of 47 rooms, 26 have full layouts and 14 have sparse layouts. Offices 04 and 07, the gallery, south vestibule, cage, pipe room and valve room remain bare. This count excludes circulation, stair and lift areas, panel closets and the fire alcove. Seven additional computer desks, four TASK boards, five stocked shelves, two copiers and a break table reuse existing assets. [Player-height examples](screenshots/phase4b/f05_rooms/) show both wings.

All 77 checks passed, including open leaf clearance against furniture, 72 doorway sweeps, room access, board lettering, story and S5 interaction rays. The isolated test run preserved the live save hash.

## TASK board lettering

The shared glass board scene sets the writing 1 mm above the face. Regression checks measured the gap on 3 boards on Floor 3 and 10 on Floor 4. All 74 checks passed with the live save hash unchanged. [Player-height views](screenshots/phase4b/boards/) show the lettering and the existing meeting note. Some oblique views are obstructed by furniture or plants.

## Wall-mounted EXIT signs

The three Floor 3 exits and the Floor 4 security door share a metal channel and edge-lit acrylic sign. Verified mounting and lettering in [front and side views](screenshots/phase4b/exit_signs/) at player eye height. All 72 regression checks passed with the live save hash unchanged.

## Floor plans

Floor 4 now has 30 marked connections and one additional corridor door beside the cubicles. The 108 unlocked room doors passed capsule sweeps. One security door remains locked. A 0.2 m flood fill from FromF05 reached all 672 floor-level tiles tested (excluding two lift cars and two raised landings), with interaction rays to the relocated security terminal and server log. The 72-check suite passed with isolated user data. [Windowed views](screenshots/phase4b/f04_links/) cover the records room, shelves, terminal and server entrance.

[Floor 3](../floor_03_layout.png), [Floor 4](../floor_plan.png) and [Floor 5](../floor_05_layout.png) use the player's view facing project north (+Z). Increasing X runs left. Earlier versions showed +X on the right, reversing the player's left and right. Each square spans 4 m. Floor 3 office numbers are map references only.

[Floor 5 layout](../floor_05_layout.png) maps the 95 cells and 72 room doors defined in `floor_05_level.gd`. North is +Z. Door symbols mark openings only. The stairwell is schematic.

## Floor 5 stairwell threshold

Removed 5 cm of overlap beneath the sealed upper door. Added a [view from below](screenshots/phase4b/s5_upper/07_upper_landing_underside.png) to the capture run. The joint looks clean. All 77 windowed checks passed, including landing support and door blocking. Live save hash unchanged.

Trimmed the stairwell slab to meet the vestibule floor and removed the duplicate lobby slab. Both surfaces remain level. [Windowed captures](screenshots/phase4b/s5_floor/) show a clean threshold with the door open and closed. Verified crossing in both directions. All 70 regression checks passed and the live save hash was unchanged.

## Phase 4B audio mix verification

Raised ambience by 8 dB, footsteps by 6 dB, electrical hum and flickering lamps by 5 dB, and music by 4 dB. The new Electrical bus separates hum and lamps from ambience. Feedback beep gain stays unchanged. Master uses a hard limiter at −1 dB.

Isolated Godot regression passed 97 checks with the live save hash unchanged. Headless Master captures across F03–F05 measured ordinary beeps near −5.4 dBFS and four simultaneous beeps near −1 dBFS. Listening on the target device remains open.

## Phase 4B window rain

After listening feedback, raised WindowRain from −18 to −10 dB and rebuilt the loop from three storm passages with more low-mid detail. The 5 m range and other mix gains remain unchanged. All 106 checks passed again.

F03–F05 share a single spatial rain loop from the player's local Pixabay 132614 recording. It follows the nearest point on a window and fades to silence at 5 m. The 36-second edit includes a one-second wrap crossfade. Isolated headless regression passed 106 checks, including 14/59/11 window modules respectively, active camera tracking and unloading. The live save hash was unchanged. Thunder clarity, loop seam and loudness still need listening in game.

## F04 stairwell wall seam

The four upper walls now start at the lifted shell height of 3.40 m, removing 0.40 m of overlap while retaining the 6 m top. Inspected rendered views in docs/screenshots/phase4b/f04_stair_wall. Motion verification remains open. Isolated regression passed 106 checks with the live save unchanged.

## Screen placement

Inset the visual plates and text on seven F03 CRTs, eight F04 CRTs and the F04 rack display while retaining the original ray targets. F05 has no story screen messages. Front and side renders are in docs/screenshots/phase4b/crt_fit. After restoring the interaction anchors, 106 checks passed with the live save unchanged.

## Phase 4C — The second copy

Approved to start 20 Dec 2026. [The second copy](FLOOR_5_NARRATIVE.md) adds three paper records and two CRT messages. The catalog now has 49 entries. All 113 isolated checks passed with the live save hash unchanged. The S5 round trip worked before discovery. All five interaction rays opened the reader on return and discoveries survived reload in reverse order. Reviewed [five rendered views](screenshots/phase4c/records/). Floor 6 remains unbuilt.

## Phase 4C — Window rainfall

The shared window scene simulates outside rain over the opaque NightGlass pane. Small beads stay put while larger drops descend at different speeds. The effect fades from 3 to 9 m. Reviewed [paired rendered frames](screenshots/phase4c/window_rain/) on each floor. All 84 window instances carried the shader. Isolated regression passed 113 checks with the live save unchanged.

## F05 stair side joints

Both flights, soffits and landings now extend 10 mm into the side walls. Closed the side gaps at the door return and rear partition. Ramps, rails and progression remain unchanged. Reviewed [three rendered views](screenshots/phase4c/stair_joint/). Isolated regression passed 113 checks with the live save unchanged.

## Phase 4C — Cleaning supplies

Shared cleaning station in the F03 r45 storage recess, F04 south closet (1, 2) and F05 janitor room (2, 3). The F04 passage stays open. The F05 station takes the place of the ladder. See [asset sources](../godot_project/models/cleaning/SOURCES.txt) and [player views](screenshots/phase4c/janitor/). Regression checks verify a single station per floor, mesh alignment, floor contact and collider clearance.

## Phase 4C — Schuko outlets

F03, F04 and F05 use the shared Blender model and 16 m MultiMesh batches. The 133 isolated regression checks passed. Placement covered 86 / 83 / 54 connected areas respectively plus the custom landings, with 476 / 523 / 179 individual sockets including paired units. All mount points had backing in physics probes. Reviewed [eye-height and detail views](screenshots/phase4c/outlets/).

At ContinueSpawn, 45 rendered frames per floor at 1280 × 720 on GTX 950M, D3D12 Forward+, gave F03 55.4 → 56.6 FPS, F04 33.6 → 34.9 and F05 52.5 → 62.6. Draw calls increased by 3 / 3 / 4. Short samples only. No speedup inferred.

New floors using standard_floor.gd inherit placement automatically (seven template regions tested). For a bespoke builder, call preload("res://scripts/wall_outlets.gd").new().install(self, cells, edge_kind, landings) after furnishing. Pass a Dictionary of 4 m Vector2i cells to room type strings, excluding cars and custom stair shafts. The callback takes cell and edge (n/s/e/w) and returns wall, window, door or none for an open connection. Supply [mount point, inward normal] pairs for raised landings. Inspect WallOutlets.missing and run the outlet regression on each new layout.

## Phase 4C — Ventilation

The shared room traversal in wall_outlets.gd now feeds ventilation.gd on F03–F05 and standard_floor.gd. New custom floors using that installer inherit both systems. Ceiling diffusers fit the 464 mm clear tile width with a 460 mm frame. Service rooms prefer 600 × 250 mm wall grilles at 2.84 m and fall back to ceiling mounts when blocked. Visual only, with no audio, shadows or collision bodies. The two original Blender meshes share the 16 m batching approach.

Reviewed [six rendered samples](screenshots/phase4c/ventilation/). Isolated checks passed for 143/14, 187/5 and 49/21 ceiling/wall units on F03, F04 and F05 respectively. The standard template produced 7/2. Same 45-frame arrival samples as the socket test, with sockets enabled throughout, gave F03 56.6 → 56.7 FPS, F04 34.9 → 35.1 and F05 62.6 → 62.6. Additional draw calls were 3, 2 and 4 respectively. These samples do not cover the full walking route.

## Player feedback — 20 Dec 2026

The player reported no bugs or inconsistencies in progression or room layouts during play so far. No blocking issue was reported. Independent clue discovery, reading comfort, both elevators and the audio mix were not individually confirmed.

## Phase 5A — Floor 6 design

[Technical Services](FLOOR_6_DESIGN.md) · [Plan](../floor_06_layout.png) · [Grid](../godot_project/scenes/floors/floor_06_plan.json)

All 45 rooms connect to the stair in the design graph. Of 16 switch combinations, only cooling plus lift fits the budget and supplies both required loads. The upper door remains sealed in the current build.

## Phase 5B - Technical Services shell

The playable F06 scene consumes the shared JSON plan. S5 now links Five and Six by explicit interaction in both directions. Continue uses the existing floor state. Both lift fronts on Six are sealed. The 49 records and save format are unchanged.

Godot 4.7.2 passed 152 isolated checks including stair sightlines, arrival support, saved return state, 71 open doorway sweeps and 144 reachable cells across 45 rooms and the hall. The build has 224 sockets, 47 ceiling diffusers, 21 wall grilles and 29 rain windows. Live save hashes matched. The Windows certificate store warning and intermittent shutdown resource warnings remain under investigation. The final headless run reported two leaked ObjectDB instances.

Reviewed [four rendered views](screenshots/phase5b/). Run `powershell -ExecutionPolicy Bypass -File godot_project/tests/run.ps1` from the repository root. Add `-CaptureSix` for the separate windowed screenshot pass.

## Phase 5C - Technical Services fit-out

All 45 rooms now have a first furnishing pass. R14 and R02 carry conflicting wall records. R25 provides a local fan loop and cooling hint. These are environmental details outside the 49-entry journal. R36 has four physical switches, Reset and Apply. Use E while aiming at a key. Leaving cancels unsaved switches. Successful transfer dims office lighting and changes the south indicator to amber. Both lifts remain physically sealed pending onward construction.

The isolated Godot run passed 165 checks, including all six interaction rays, player input dispatch, cancellation, overload, reset, persistence, the 71 doorway sweeps and 144 reachable cells. Live hash unchanged. The capture option above now writes [Phase 5C views](screenshots/phase5c/). Both D3D12 and Vulkan saved all nine PNGs but exceeded the process timeout during shutdown. The windowed run remains unresolved.

### F06 scale and restroom follow-up

Restored the original 2.058 m height of all 16 server banks. R08, R13, R23 and R39 use tiled surfaces, a hinged cubicle, basin, mirror, bin and corridor symbol. The new isolated run passed 170 checks, including all 45 rooms and 71 doorways. The latest D3D12 capture exited successfully with 12 images, including [Cooling](screenshots/phase5c/cooling.png), [WC](screenshots/phase5c/wc.png) and [side entrance](screenshots/phase5c/wc_side.png). The earlier timeout did not recur on this run. The certificate and ObjectDB warnings remain. Save digest unchanged.

### R36 switch feedback

The [active board](screenshots/phase5c/board_focus.png) follows the player's E ray with a dot and key highlight. Four rockers animate and the six controls play a synthesized mechanical click. Overload clears after two seconds. The [saved state](screenshots/phase5c/board_solved.png) explicitly marks the lift out of service. Existing solves stay locked.

The isolated suite passed 178 checks. Reviewed both board states in a 14-image windowed run. Live save hashes matched. Click loudness still needs a listening pass.

### Office circuit cutoff

After transfer, all 43 F06 office fixtures lose both direct light and diffuser emission. Hall and service circuits stay on. The isolated suite passed 181 checks including reload. Compare [before](screenshots/phase5c/office_on.png) and [after](screenshots/phase5c/office_off.png) from the same camera. Live digest unchanged. The capture run reported four ObjectDB leaks on exit.

### F06 auxiliary startup and hall lighting

R02 and R14 now provide mandatory operational clues for the [R25 starter](screenshots/phase5c/start_cooling.png). R36 checks the interlock. Earlier completed saves retain power. The [north hall after transfer](screenshots/phase5c/north_off.png) shows grouped outages. 32 of 65 hall lights and 43 office lights switch off. The stair stays lit.

The isolated suite passed 192 checks including sightlines, incorrect order, partial progress, transfer and previous completions. The windowed pass saved 20 images. Live save hash unchanged. Certificate and exit warnings remain.

## Suggested next task

Playtest discovery and navigation in a fresh isolated session. Do not reset the player's completed save.

## Phase 5D - Windows distribution

Built v0.6.0 for Windows x64 with official Godot 4.7.2 release templates and Inno Setup 7.1.1. The installer and portable ZIP are local, ignored outputs. See [build instructions](../README.md#windows-x64-playtest-builds).

On Windows 10 build 19045 with a GTX 950M the per-user silent installer, payload comparison, installed D3D12 startup, extracted OpenGL 3.3 startup and uninstall passed. All four SHA-256 checks matched. Game launches used isolated APPDATA and stopped after 20 frames. The live save hash was unchanged. No full exported walkthrough, in-place upgrade test, Windows 11 hardware test or public asset clearance yet. Both packages are unsigned.

### v0.6.1 - Fullscreen startup

The player confirmed successful installation and play on v0.6.0 but reported windowed-only startup. The new build defaults to fullscreen. WindowControls handles F11 and Alt+Enter across scenes. The graphical tests/window_modes.gd probe passed on a 1920 x 1080 display including paused input, plain Enter and key repeat. All 192 isolated regression checks passed. The portable export started without a caption in both D3D12 and OpenGL, with a measured 1920 x 1082 client area. All release hashes matched and the live save digest stayed unchanged. The new installer was built but an in-place upgrade was not run.

### 2026-12-23 | Shared doorway finish

The shared DoorFrame now includes the full 3.4 m wall with matching paint UVs, 12 cm thickness, skirting and chair rails on both sides. Floors 03 through 06 and the standard floor builder no longer add a separate upper strip. Keep the frame at native height. Door leaves and collision shapes are unchanged. Godot 4.7.2 passed 192 checks with 403 traversable doorways checked and one locked door on Floor 04. Reviewed 16 rendered views across the four floors.

### 2026-12-23 | Outside wall corners

The shared wall_corners.gd helper extends one visual mesh at each perpendicular two-module bend after shell assembly. It shares mesh variants per floor and preserves collisions. The standard floor builder includes this step. Godot geometry checks found extended ends at 144/32/31/49 bends on Floors 03/04/05/06 respectively, including 34 window junctions. Reviewed four rendered samples per floor. Regression passed 192 checks with unchanged live save hash. Godot reported seven texture RIDs still allocated at capture shutdown.

### 2026-12-23 | Server rack finish

The shared server_rack.glb import uses rack.tres with a 2048-square front texture, mipmaps, metal and smoked glass shading, and staggered emissive LEDs. Regenerate the PNG with `python assets_src/build_rack_texture.py` using Python 3. The projection uses the existing mesh's local XY dimensions. No new lights or changes to geometry or collisions. Rendered checks found 8/17/5/16 banks with the material on Floors 03/04/05/06. Reviewed close and wider views and compared LED brightness across frames. All 192 regression checks passed. The capture process reported resources still in use on exit.

### 2026-12-23 | Indoor light spill

Floor builders now enable omni shadows after placement and fade distant lights before their shadows. Camera LED range is 0.23 m. Regression passed 196 checks including shadow settings across Floors 03?06. Rendered Floor 04 camera comparisons in docs/screenshots/lighting isolate the LED change with other lights held at their new settings. No frame-rate benchmark yet. Capture shutdown reported texture RIDs still allocated.

### 2026-12-23 | Floor 06 stair return

Matched the return door to the 1.20 x 2.36 m clear opening and 1.44 x 2.50 m casing. Seated the frame against the wall and replaced the FLOOR 5 label with the existing illuminated EXIT sign. Reviewed three eye-height views in docs/screenshots/f06_exit. All 196 checks passed including stair interaction in both directions. Live save hash unchanged.

### 2026-12-23 | CRT display clarity

The shared CRT uses a 1024 x 768 desktop on the curved glass UV island. Story terminals disable the desktop on their own material. Rendered checks on Floors 03?05 found 121 desktops and 17 story displays. Reviewed samples of both types on each floor. Floor 06 has no instances of this model. Regression passed 196 checks with unchanged save hash.

### 2026-12-23 | Elevator cabin ceiling

Extended the shared cabin roof and wall liners to meet the door header and rear corners. The office ceiling remains above the cabin, hidden from passengers. Reviewed 12 eye-level views across six cabins on Floors 03?05. All 196 checks passed and the live save hash was unchanged. Godot reported outstanding resources at shutdown.

### 2026-12-23 | Elevator indicator glare

The shared hall button uses a self-lit lens at emission 1.0 instead of 2.4. Removed the embedded omni light and its square spill. Reviewed both colours on six stations in isolated renders with temporary visual state overrides. All 196 regression checks passed with the live save hash unchanged.

### 2026-12-23 | Hall button mounting

Seated the plate against the shaft wall and the lens against its plate with 1 mm overlap. Aligned the press collider. Reviewed 12 oblique views across six stations. All 196 checks passed and the live save hash was unchanged.

### 2026-12-23 | Restroom finishes

Floors 03?06 share restroom_finish.gd for 20 cm wall tiles, 40 cm floor tiles, cutouts for doors and windows, and placement of WC symbols against the wall or moving door leaf. Floor 05 uses the Floor 04 dark glass mirror model and a fitted pedal bin. Existing stall counts are unchanged. Reviewed representative sink and sign views on all four floors. Regression passed 200 checks including tile presence and mirror proximity for 23 sinks. Live save hash unchanged. The render session reported outstanding objects on exit.

### 2026-12-23 | Ceiling panel shadows

Disabled shadow casting on the shared fixture mesh only. The default light offset is now 0.30 m below the fixture on Floors 03 and 04. Floors 05 and 06 keep their explicit heights. Compared the old and new settings at the same camera positions (left and right respectively, Floors 03?06 from top to bottom) in [ceiling panel views](screenshots/ceiling_panels_comparison.png). All 204 checks passed, including 1,412 panel housings, indoor shadow settings and automated ballast state checks. Live save hash unchanged. No listening test.

### Corridor lighting trial | Floors 03?06

469 corridor panels use a 24?40 m fade for lighting and diffuser emission. Existing room distances and power controls remain intact. See [before](screenshots/corridor_fade/before.png) and [after](screenshots/corridor_fade/after.png). Same-session Floor 04 comparison at (18, 1.58, 82) looking along +Z, GTX 950M, D3D12 Forward+, 1920?1080, VSync off, three 60-frame samples per setting after 15 settling frames. Mean 18.33 FPS before and 17.92 after. The comparison toggled lighting settings in place, not a whole-game benchmark. All 208 regression checks passed with unchanged live save hash. Audio states tested without subjective listening.

### Solid wall occlusion and Floor 04 electrical closets

Retained 24-40 m corridor fade. Enabled occlusion culling with inset quads inside solid wall modules only. Floor 04 corridor, same viewpoint and hardware as above, off/on/on/off with 60 frames per sample after 15 settling frames. Mean 15.79 to 17.01 FPS, 10469 to 9629 draws. Other viewpoints and floors may differ. Adjusted both closets for wall thickness and lamp housing offset. [Player view](screenshots/f04_electrical_mount.png). Both regression runs passed 208 checks, live save unchanged. Windows certificate store errors and a Jolt job capacity warning appeared during validation.

### Window trim and dynamic shadow measurement

Shared window walls now match the 60 mm painted face, skirting and chair rail on floors 03-06. Adjusted corner returns and outlets. [Floor 04 view](screenshots/window_wall_alignment.png). Corrected the previous electrical closet placement using paint depth instead of skirting bounds. Previous closet image predates that correction. Both regression runs passed 208 checks with live save hash unchanged.

Before the window change, same Floor 04 corridor and hardware as above, OmniLight3D shadows on/off/off/on, 15 settling and 60 measured frames per sample. On averaged 16.96 FPS (9629 draws), off 22.28 FPS (1163 draws). Kept shadows enabled for wall separation. Godot reported certificate store errors during tests and resource cleanup warnings on capture exit.

### Graphics presets

[Title menu](screenshots/graphics_menu.png) defaults to High. Medium and Low reduce 3D scale and shadow atlas/filter quality while keeping dynamic shadows. Confirmed Low survives process restart in an isolated profile. Floor 04 corridor (18, 1.58, 82), +Z, GTX 950M 1080p D3D12, VSync off. After 18 settling frames per switch, 50-frame samples in H/M/L/L/M/H order returned 17.03/30.90/38.88/38.71/30.59/22.01 FPS. Static view only. 212 regression checks passed with unchanged live save hash. Windows certificate store warning persists. Installer not rebuilt.

### Pause and shutdown

[Esc during exploration](screenshots/pause_menu.png) pauses the scene. Cancel restores mouse capture. Exit to Menu writes the existing floor save before leaving. Title Quit and window close unload the scene and allow five frames for cleanup. Isolated D3D12 Floor 05 tests exercised both buttons, Continue availability, Quit and a simulated close notification. No leak warnings in final runs. The exact seven-texture warning was intermittent, with only an ObjectDB warning in the direct close baseline. 212 checks passed, live save hash unchanged. Headless certificate store error persists.

### Corridor extinguishers

Added six to [Floor 05](screenshots/fireF05.png) for eight total and ten to [Floor 06](screenshots/fireF06.png). Reused the existing prop with collision. All 214 checks passed, including clearance around new units and 72/71 doorways respectively. Live save unchanged. Rendered both stair approaches.

### Shelf contents

All nine F06 shelves use one decorative mesh each inside existing collision bounds. StandardFloor._prop automatically stocks shelf.glb for future floors, with an optional technical variant. Layouts are seeded by placement. [Records](screenshots/f06_records.png) and [Tools](screenshots/f06_tools.png). F05 retains existing stacks. 215 checks passed including F06 shelf bounds. Live save unchanged. Headless output included a certificate store error and five ObjectDB instances at shutdown.

### S5 vestibule

Separated the stair shell from the painted door surround by 20 mm. [Black S5 door and shared EXIT sign](screenshots/f05_stair_exit.png) checked from three angles. Kept the card lock, hinge and both stair transitions. The capture reported two ObjectDB instances on shutdown.

### S5 return and storage

S5 loads closed while retaining unlocked access from both sides. Verified the return ray and walk from F06 and reopening after elevator travel. [Fire alcove](screenshots/f05_alcove.png) now has a stocked shelf and ladder with a clear central aisle. [Title](screenshots/graphics_menu.png) places Graphics and Quit on the left. 217 checks passed, 72 F05 doorways clear, live save unchanged. Capture logged five ObjectDB instances at exit and headless tests reported the Windows certificate store error.

### F05 electrical mounts

Moved both cabinet backs to the plaster, corrected the down indicator offset and added three passive boxes beside the condemned cabinet. [Front](screenshots/f05_electrical.png) and [side](screenshots/f05_electrical_side.png). 218 checks passed including five rear bounds within 1 mm of the wall. Live save unchanged. Capture exit reported 18 ObjectDB instances and one resource still in use. Headless certificate error persists.

### Distribution box audit

Corrected six small boxes plus cabinet and lamp mounts on F03 and three individual boxes on F05. Regression now checks both small box models at two rear points against wall mesh triangles within 1 mm. Counts F03/F04/F05/F06 are 6/6/6/0. [F03](screenshots/mountF031.png), [F04](screenshots/mountF041.png), [F05](screenshots/mountF051.png). 223 checks passed with unchanged live save hash. Capture shutdown reported texture and ObjectDB leaks. The Windows certificate store error persists in headless mode.

### F05 stair-side lintel

Extended the stair finish down to 2.48 m behind the casing. Verified the [open doorway](screenshots/f05_stair_lintel.png) from two angles. All 223 checks passed with the live save unchanged.

- F04 cabinet note mounted beside the up panel. Verified side and front views, Read prompt and reader in Godot. Both isolated regression runs passed 223 checks each. Live save hash unchanged.

### Windows x64 playtest v0.6.2

Built the installer and portable ZIP under releases/v0.6.2. All four SHA-256 checks matched. Two isolated runs passed 223 checks each. The extracted game exited with code 0 after a headless startup test. Windows certificate store error persists. Live save hash unchanged. Installer upgrade and interactive playtest pending.

### F06 door signs after v0.6.2

Player confirmed v0.6.2 installation. Mounted 54 × 12 cm signs on the corridor faces of R02, R14, R25 and [R36](screenshots/f06_transfer_sign.png) at 1.58 m. Verified all four texts and movement with their doors. Both isolated runs passed 223 checks. Save hash unchanged. Certificate store error in headless mode and four ObjectDB instances at capture shutdown.

## Floor 7 design draft

[After Hours](FLOOR_7_DESIGN.md) proposes a visitor pass route through three wings with two return shortcuts. Review the puzzle before building the greybox. No gameplay or route changes.

### Floor 7 plan 01

[Plan](../floor_07_layout.png) and [grid data](floor_07_layout.json) for review. Checked connectivity across eight selector settings at three progression stages with both returns latched. Physical clearance and visibility await greyboxing.

### Floor 7 standalone lighting study

[Preview controls and captures](FLOOR_7_DESIGN.md#previewing-the-lighting-study). Rendered on GTX 950M. Grid flood fill reached all 273 cells and 70 enclosed rooms through 83 ordinary doors. Both isolated regression runs passed 223 checks for existing gameplay with unchanged save hash. Windows certificate store error persists. Physical route testing, room fit-out, puzzle integration, lift travel and performance profiling remain pending.

### Floor 7 furniture preview

[Views and controls](FLOOR_7_DESIGN.md#furniture-preview). Rendered F1–F8 preview on GTX 950M. All 70 rooms contained props and 83 open door centre lines cleared a 2.6 m player-body sweep. Full navigation and puzzle interactions pending. Both regression runs passed 223 checks. Live save unchanged. Headless certificate store error persists.

### F07 reception desk

[Visitor side](screenshots/f07/rec_front.png), [three staff stations](screenshots/f07/rec_staff.png), [phone](screenshots/f07/rec_phone.png) and [leaflets](screenshots/f07/rec_forms.png). Added four plants. Rendered in isolation and checked the 10 m rear aisle with the player body. Both existing regression runs passed 223 checks. Live save unchanged. Headless certificate error and shutdown diagnostics (18 ObjectDB instances, one resource) remain.

### Reception IP phones

Replaced the three procedural handsets with a shared [IP phone by Demycs](https://www.blendkit.com/asset-gallery-detail/5276a205-8a62-4062-bb21-cef0609dcd47/) from Blendkit (Royalty Free, resolution_1K). Blender 5.2 export at 82% scale, 31 cm overall including the cord. [Godot view](screenshots/f07/rec_phone.png). All three bases measured at 0.78 m with 1024 px maps. Rear aisle clear. Two isolated runs passed 223 checks each. Save unchanged. Windows certificate warning persists.
- Floor 7 reception phones ring within 1 m horizontally. E answers once per approach. Local ElevenLabs Modern office desk phone ringing twice and freesound_community-sit_verfuegbar-108238 (first 1.5 s repeated three times) converted to mono WAV. Verified three triggers, prompt, pickup and reset in rendered preview with dummy audio. Listening check pending.
- Floor 7 lobby preview checked in Forward+. Three off-state displays spaced 1 m apart (BlendKit Tv screen led, 6ca4c365-8d52-4c1e-bf83-538c2adc2f23, royalty_free, 1K converted to GLB with dark glass), four Floor 4 style cameras with red indicators and two counter lamps.
- Existing keyboards on floors 3, 4, 5 and 7 use the keyboard mesh from BlendKit Keyboard and Mouse white (278d7a2d-9eaf-4df4-a33b-4ee305933aa6, royalty_free, 1K). Checked orientation at reception. No separate keyboard placement on floor 6.
- Office phones F03/F04/F05/F06 (5/6/3/5). Single call with 25% chance per approach, nearby blocked line of sight can trigger a distant ring. E within 1 m. F05 answers silently, F06 office power transfer cuts phones. Verified 19 pickups with forced probability in detached test and viewed F05 prompt.
- Phone answers use the original freesound_community Pixabay MP3s from Downloads. Reception plays Out of Service Europe (105771), F03/F04 play Dialing Tone Europe (105990). F05 stays silent and F06 retains the existing WAV.

### Floor 7 visitor route (2026-12-25)

- Connected the solved Floor 6 transfer to Floor 7 and enabled the return trip. Floor 8 remains held.
- E switches room access and operates the readers. The three transactions and two wing-side latches use existing world flags. Lighting and lobby displays follow completed steps.
- Isolated regression passed 268 checks including eight selection combinations, repeated reader use, reload after each transaction, shortcut release from C then B and lift travel both ways. Live save hash unchanged.
- Forward+ eye-height captures show [arrival displays](screenshots/f07/vis_screens.png), [witness desk](screenshots/f07/vis_witness.png) and [return displays](screenshots/f07/vis_final.png). The visitor count appears on the central TV.
- Pending manual end-to-end navigation, all inside exits, reverse shortcut order, forced save failure and Low/High comparisons.
- Removed the overlapping Floor 6 destination label above the Floor 7 lift. The floor indicator remains.
- Floor 7 uses [door-mounted plates](screenshots/f07/vis_door.png) on ten puzzle doors and green CRT prompts at Issue, Observation and Returns. Wall selectors remain in place. Checked both plate faces and three desk views in Forward+. Regression passed 268 checks with unchanged live save.
- Added white keyboards and under-desk towers to Floor 7 CRT stations. Verified all three reader views and a standalone scene reload from stage 3 to 0. Regression passed 268 checks. Live save unchanged.
- Replaced the three Floor 7 wall selectors with [CRT desks](screenshots/f07/vis_selector.png) between each pair of doors. Black lettering and a 13.5 cm no-entry symbol indicate access on ten doors. The symbol uses the supplied 58595b2a4f6ae202fedf2837.png. Checked A/B/C in Forward+ and added lock visibility checks across eight selector combinations.
- Floor 7 selectors moved into Print, Interview and Disposal. Their doors stay open until completion. Enlarged CRT targets and moved chairs aside. The [first reception CRT](screenshots/f07/vis_guide.png) opens the [route instructions](screenshots/f07/vis_read.png) through StoryReader without changing the catalog. Verified all three open entrances in Forward+.
- Restored exclusive paired access on Floor 7. A07 Security, B06 Waiting and C07 Logs now house the three selectors. Checked all three CRT views and open-door guards in Forward+. Isolated regression passed 362 checks including all eight combinations. Live save unchanged.
- Floor 7 starts with Interview available and Observation locked. Completed B sessions restore Observation.
- Floor 7 glass uses a single two-sided sheet per partition, drawn after rain with end posts seated in the wall. [Interview view](screenshots/f07/partition_rain.png). Active floors with rain_windows use the shared rain player. Direct F07 playback advanced near windows and stopped away. Checked five Forward+ views and 364 regression checks including 19 F07 windows. Live save unchanged.
- F07 reception closing sequence implemented. Verified the middle phone trigger and answer, staged blackout and reload without replay. All 369 regression checks passed with the live save unchanged. Visual checks on GTX 950M include [lighting](screenshots/f07/closing_mid.png) and [closing log](screenshots/f07/closing_log.png). Audio balance still needs a listening pass.
- F06 Dispatch and [Relay](screenshots/crt/f06_relay.png) now use desk CRTs with keyboards and towers. E opens and reopens the R25 instructions. Verified both screens and reader views at eye height, centre and lateral targeting, existing puzzle order and old saves. All 373 regression checks passed.
- Recessed both F06 CRT faces by 30 mm to match F07. Verified text and bezel clearance from both sides in Godot. Targeting unchanged, 373 checks passed.
- F06 [sealed landing beside Dispatch](screenshots/f06_exit/sealed_landing.png) uses standard elevator doors. The broken car remains on 05. Verified the 05 display and both phases of the blinking red lamp in Godot. The call button remains inactive. All 373 regression checks passed.
- Elevator sides now use cropped corridor walls, matching rails and skirting, with call buttons above the rail. Reviewed all nine landing views across F03–F07 and [open F06 doors](screenshots/f06_exit/lift_walls.png). Regression passed 373 checks and preserved the live save.
- F06 broken landing starts at 05. Reading either Dispatch or Relay opens the [shaft](screenshots/f06_exit/shaft_open.png) permanently, with flashing 88 and a protected [drop](screenshots/f06_exit/shaft_depth.png). Verified both triggers, idle hold, threshold and legacy restore. All 377 checks passed.
- F06 shaft effects. First record triggers a metallic slide and three dips across three hall lamps over 1.4 seconds. Local wind and irregular cable knocks persist on reload. Verified six light transitions and audio playback in Godot, 381 regression checks passed. Listening balance remains unverified.
- F06 [Dispatch](screenshots/f06_exit/dispatch_locked.png) and both Relay entrances require one answered office call. All five phones ring reliably at close range until answered. Verified signs and E interaction in Godot. Regression passed 395 checks with live save unchanged.
- F03 and F05 panel access requires ten distinct room doors on the same floor. Progress uses canonical edges in the optional opened_doors save field. Already completed panels preserve access. Verified all five signs from outside, reachable routes, duplicate suppression, save reload and unlock at ten. Regression passed 412 checks with unchanged live save. Godot reported four ObjectDB instances at test shutdown.

## 0.7.0 private Windows playtest

Built the x64 installer and portable ZIP. All 412 regression checks passed. Verified four manifest hashes and compared extracted files with the staging payload. Portable title startup passed headless. Tested the exported PCK through Godot 4.7.2 on a GTX 950M at 1920 x 1080 with D3D12. A fixed reception view on Floor 7 averaged 18.2 FPS High, 40.0 Medium and 54.8 Low over 90 frames per preset after 24 warm-up frames. These are single-view measurements. Installer upgrade, end-to-end exported playthrough and Windows 11 testing remain outstanding.

## After 0.7.0

- Restored all 200 [Floor 8 filing cabinets](screenshots/f08/cabs.png) to native size with 48 cm centre spacing. All 56 doorways and 340 cell centres remained accessible. All 426 regression checks passed.

- Floor 8 [desks](screenshots/f08/folders.png) have 20 [closed folders](https://www.blendkit.com/get-blendkit/531a6a5c-ba89-44d1-81fb-c24f74158641/) and 80 [binders](https://www.blendkit.com/get-blendkit/4fc0ddad-ab8a-4408-aefb-30c65a5532d6/). These props are decorative.
- Each of 12 break areas now has one [vending machine](https://www.blendkit.com/get-blendkit/bc605b52-1cc5-4fc9-9c70-87c1af246a64/), microwave and coffee maker. Counts verified across floors 3, 4, 5, 7 (including Staff) and 8. Floor 6 has no break room. Checked the [Floor 5 clearance](screenshots/break4/fifth.png) after shortening the table. All 425 checks passed.

- First furniture pass across all 30 rooms on Floor 8. Archive bays use instanced boxes and one collision shape per bay. The furnished layout passed 56 doorway sweeps and 340/340 reachable cells. All 420 regression checks passed.
- Floor 8 / The Second Copy is playable in standalone preview. Verified nine interaction sightlines, incorrect submissions, four held-folder save round trips and closure in an isolated session. All 451 checks passed. Follow-up completed.
- Connected 07 and 08 after pass return and the line 02 call. Mounted the slip on the copier and the notice on a carton. Added time and signature decoys. Verified 11 sightlines, six folder saves, Continue and round-trip elevator travel. All 468 checks passed. Floor 09 remains held.
- Removed the white Records sign on 07. The landing and cabin stay locked until the final call is answered. Verified pending calls and saved answers across reloads. All 471 checks passed.
- Floor 08 now confirms filing with a tone, a brief lighting dip from Release down the aisle and a new sheet at Intake. Nearby stacks occasionally rustle. Verified the printed sheet and reader in Godot and all 476 regression checks. Listening pass pending.

- Floor 5 now separates the service aisle from the carpeted corridors with three initially closed, unlocked doors at rows 1, 6 and 11. Row 12 closes the second bay of the wide link. Each door counts once towards electrical access. Verified both faces and all 75 doorways. All 418 regression checks passed.

- Floor 4 [break room](screenshots/break4/room.png) now has a matching second counter with the BlendKit [microwave](https://www.blendkit.com/get-blendkit/c629cd93-3bc3-4830-b999-ac6e59f7cb7c/) and a [coffee maker](https://www.blendkit.com/get-blendkit/94c9e2ea-0f05-4734-b51f-a59d5edefc3d/) beside the existing note. Both textures are 1024 square. The coffee texture was resampled from 700 square.
- Verified the Floor 5 [service corridor bend](screenshots/service/return.png) and [stair exit](screenshots/service/exit.png) in Godot after mitering the wall ends and shortening the shaft sides. All 414 regression checks passed.

- Floor 6 and the service wing of Floor 5 share graphite and light grey walls with oxide red room doors. The [service aisle](screenshots/service/aisle.png) meets the carpeted links at the existing flooring change. The [office corridor](screenshots/service/office.png) keeps its original finish. See [Floor 6](screenshots/service/six.png).

- Floor 7 now uses ivory and dusty blue plaster, satin white doors, light grey frames and navy signs. Checked [reception](screenshots/f07/ivory_lobby.png), the [corridor](screenshots/f07/ivory_hall.png) and [restricted door](screenshots/f07/ivory_HELD.png) in Godot.

- Floor 8 uses two-tone sage plaster with a charcoal rail at 1.12 m and dark skirting. See the [arrival aisle](screenshots/f08/arrival.png) and [lift landing](screenshots/f08/lift.png). Material overrides are local to the preview.

- Player confirmed successful installation. The proposed [upper floors](BUILDING_DESIGN.md) include recreation, auditoriums and a workplace beyond the established period.
- [Floor 8](FLOOR_8_DESIGN.md) has a standalone walkable preview with 30 rooms, 56 hinged doors, two lift cabins, signage, floor finishes and fluorescent lighting. The player capsule reached 340/340 cells with doors open. Travel and persistence still need verification before campaign integration.
