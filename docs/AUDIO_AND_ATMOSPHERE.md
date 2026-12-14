# Floor 404 — Audio and Atmosphere

Phase 2C, 1 Dec 2026, built the shared buses and the Floor 4 layer. Phase 3, 8 Dec 2026, added a separate Floor 3 layer on the same autoload. Phase 4B, 14 Dec 2026, added a Floor 5 layer the same way. The drone is still a development stand-in, not a licensed score.

The project contains no `.ogg`, `.wav`, or `.mp3` files. Every tone that already existed (CRT hum, locked-door beep, panel relay) is synthesized in code. Phase 2C uses the same method for the building beds. None of this is a licensed recording, and none of it was judged by ear in a windowed session.

## Audio architecture

`Atmosphere` is an autoload (`scripts/audio/atmosphere.gd`). It owns one music player and makes sure the buses exist even if the bus layout did not load. It does not place sounds in the building.

`FloorAtmosphere` (`scripts/audio/floor_atmosphere.gd`) is created at the end of Floor 4 startup, after the player has been moved to the arrival marker. It is a child of the floor. `change_scene` frees it. Its `_exit_tree` releases the music bed, so Floor 4 audio does not stay running on Floor 3 or Floor 5.

A second visit (New Game, Continue, or a return from another floor) creates one new `FloorAtmosphere`. The autoload still has a single music player. The headless check loaded Floor 4 twice and then Floors 3 and 5: one music player, no `FloorAtmosphere` on the other floors, and `active_floor` empty after Floor 4 was freed.

`scripts/audio/audio_beds.gd` builds the loops once and keeps them. Replacing a bed with a recorded stream means changing that function. The players do not need to move.

## Buses

`audio/default_bus_layout.tres` is the project bus layout.

| Bus | Send | Volume | What uses it |
|---|---|---|---|
| Master | — | 0 dB | Existing CRT hum, locked beep, panel relay. Left here so their level does not change. |
| Music | Master | −6 dB | The one drone. |
| Ambience | Master | −2 dB | Floor 4 HVAC, electrical bed, and the eight spatial sources. |
| SFX | Master | 0 dB | The footstep. |

## Layer A — music

There is no licensed music file. The bus and the player are in place so a recording can be assigned later.

Until then, the player loops a generated drone: 52 Hz and a quiet 77.8 Hz, eight seconds audible, eight seconds silent. No melody, no percussion, no stinger. Floor 4 turns that player down per zone. Ellis's office holds it at −80 dB, so the opening is silent on the music bus. Far corridors let it rise to about −28 dB on the player, before the bus trim. The rise is about 14 dB per second, so a doorway does not snap.

This drone is a stand-in, not a finished score. It should be replaced when a licensed ambient piece is approved. Do not drop in rhythmic or horror-trailer music.

## Layer B — building

Two non-positional loops, always the same pair, never stacked copies:

- HVAC: low filtered noise, a slow swell.
- Electrical: 60 Hz, 120 Hz, and a little noise.

Zone targets, in dB on the Ambience bus, are the nearest two anchors blended by distance. Quiet rooms stay quiet.

| Zone | Anchor (x, z) | HVAC | Electrical | Music |
|---|---|---|---|---|
| Ellis office | (8, 4) | −30 | −44 | −80 |
| South corridor | (2, 8) | −24 | −36 | −34 |
| South cubicles | (14, 47) | −26 | −30 | −32 |
| Meeting room | (12, 134) | −34 | −48 | −42 |
| Server room | (−21, 101) | −22 | −16 | −46 |
| Down-panel closet | (−2, 22) | −28 | −18 | −40 |
| Up-panel closet | (26, 90) | −28 | −18 | −40 |
| South elevator | (24, 10) | −24 | −26 | −34 |
| North elevator | (−20, 202) | −24 | −26 | −34 |
| Remote corridor | (2, 170) | −28 | −38 | −28 |
| North cubicles | (24, 184) | −26 | −30 | −32 |

The headless check stood the player in the server room and the office. The electrical bed rose there and fell again in the office. That does not say the mix sounds right.

## Layer C — spatial sources

Eight `AudioStreamPlayer3D` nodes, inverse distance, panning 0.65. Workstations do not each have a player. Story CRTs that already hum (Ellis, the security log, the failed build, and the four Phase 2B terminals) keep that hum.

| Name | Position | Bed | Volume | Full volume within | Gone by |
|---|---|---|---|---|---|
| CubicleBay | (14, 1.2, 47) | fan | −24 dB | 5 m | 16 m |
| CubicleNorth | (24, 1.2, 184) | fan | −24 dB | 5 m | 16 m |
| ServerRacks | (−21.2, 1.4, 101) | machine | −16 dB | 3 m | 11 m |
| PanelCloset | (−1.6, 1.3, 21.8) | electrical | −18 dB | 2.2 m | 8 m |
| PanelNorth | (26.2, 1.3, 89.6) | electrical | −18 dB | 2.2 m | 8 m |
| ElevatorSouth | (24.2, 1.6, 10) | machine | −20 dB | 2.8 m | 10 m |
| ElevatorNorth | (−20.4, 1.6, 202) | machine | −20 dB | 2.8 m | 10 m |
| RemoteHall | (2, 1.6, 214) | machine | −26 dB | 4 m | 18 m |

The meeting room and the private office have no extra spatial source. The office CRT hum is the existing one. The meeting room is meant to be quieter than the corridor.

## Footsteps, doors, elevators, panels

Footsteps already measured speed and stopped when the player stopped. They only emitted a signal. They now play `audio/step_sound.mp3` on the SFX bus. That file is the Pixabay recording `step_sound.wav` (id 14903), Pixabay Content License, originally `step_sound.wav` by TheOnlyPKMNmaster. It is about 15.5 seconds of walking and then running. Only eleven walking hits, from 0.32 s through 7.12 s, are used, each cut to 0.46 s. The running half is never played. A step starts with movement and the slice ends on its own, so stopping stops the steps. Pitch varies only from 0.97 to 1.03. The floor is not marked by surface, so this hard-floor recording is used everywhere.

Door open, close, and locked streams on `Door` are still empty. Doors stay silent. The locked red EXIT and the elevator button keep `FeedbackBeep`. The panel relay is unchanged. No voices, whispers, extra footsteps, or stingers were added.

## Lighting

Floor 4's `WorldEnvironment` only:

- Glow intensity 0.26 (was 0.4), strength 0.82 (was 1.05), bloom 0.05 (was 0.12), HDR threshold 1.15 (was 1.0).
- Exposure, ambient color, fog, and the dark window background are unchanged.

Floor 4 materials created by `office_level._mat` use a lower specular (0.16 on metals, 0.28 otherwise). Imported models, including the Ellis desk's own matte wood, are unchanged. The security reflection probe intensity is 0.32 (was 0.55). Floor 5 builds its own environment and was not edited. Floor 3's lights are in the Floor 3 section below.

Existing flicker covered a quarter of the fixtures and could drop a tube to 8% for a moment. It is now slow, each fixture keeps its own phase, and the dimmest dip is 72% of that tube's normal energy. The three private-office cells are no longer on that list, so the office light stays steady. Panel status lamps and elevator indicators were not touched.

Rendered frames, not a play walk: `docs/screenshots/phase2c/01_office.png`, `02_south_corridor.png`, `03_server.png`, `04_meeting.png`. The office terminal is still readable. The server aisle reads cooler than the corridor. Ceiling fixtures still bloom a little; that is the tube, not the old full-frame glow.

## Missing assets

Do not download these without approval.

- A licensed, non-rhythmic ambient piece for the Music bus.
- Recorded HVAC, fluorescent ballast, computer fans, and elevator machinery to replace the loops.
- Footsteps per surface, after the floor bodies are actually put in those groups. Walking already uses the Pixabay recording above.
- Door open, close, and locked clips for `Door.open_sound`, `close_sound`, and `locked_sound`.
- Rain and thunder, if a later phase wants the windows to carry weather. Not part of Phase 2C.

## Performance

Eight spatial voices plus two ambience beds plus one music bed. Loops are generated once (the drone is 16 seconds at 11025 Hz). Nothing is spawned when a note opens or a panel UI opens. Leaving the floor frees the spatial players.

## Floor 3

`scripts/audio/floor_03_atmosphere.gd` is created after Floor 3 has placed the player. It claims `"F03"` and releases that id from `_exit_tree`. Floor 4's script is not used here, and Floor 4's anchors are not copied.

The two beds start quieter than Floor 4 and stay quiet at every arrival: HVAC around −40 dB, electrical around −52 dB, music at −80 dB. The music target rises only near the far west vent, to about −58 dB, and the drone is silent for half of its loop, so that room is still mostly quiet. Panel closets are the loud part of the electrical bed (about −26 dB). Meeting rooms and the break vent stay at −80 dB on the music player.

Six spatial sources, all on the Ambience bus:

| Source | Position | Loop | Level | Reach |
|---|---|---|---|---|
| `PanelHum0` | `(30.0, 3.4, 11.8)` | electrical | −22 dB | 7 m |
| `PanelHum1` | `(78.0, 3.4, 72.2)` | electrical | −22 dB | 7 m |
| `UtilityHum` | `(34.0, 2.1, 43.2)` | machine | −28 dB | 8 m |
| `ServerBay` | `(11.9, 1.3, 40.1)` | machine | −24 dB | 9 m |
| `DistantVent` | `(5.4, 2.4, 71.2)` | fan | −28 dB | 14 m |
| `BreakVent` | `(20.0, 1.5, 30.4)` | fan | −30 dB | 11 m |

No source sits on an elevator. No story terminal on this floor adds its own hum. Door players are still the silent placeholders from `door.gd`.

Floor 3 lighting, in `floor_03_level.gd` only: glow intensity 0.16, strength 0.7, bloom 0.03, HDR threshold 1.2. Flicker is slow and no longer falls to 8%; the dimmest dip is 72%. Meeting lights are 0.92, offices 1.12, break rooms 1.35. The filing-cabinet pull on this floor is less metallic (0.22). Panel lamps and elevator indicators were not edited.

A headless load freed Floor 3, loaded Floor 4, freed that, and loaded Floor 3 again. One music player the whole time. `active_floor` was `"F03"`, then empty, then `"F04"`, then empty, then `"F03"`. Floor 4 still had its eight sources. This was not a windowed listen.

## Floor 5

`scripts/audio/floor_05_atmosphere.gd` claims `"F05"` and releases that id from `_exit_tree`. It does not use the Floor 3 or Floor 4 scripts.

Corporate lobbies and the corporate hall stay at about −36 to −38 dB HVAC, −50 dB electrical, and −80 dB music. The service hall is louder on the electrical bed, about −34 dB. The mechanical room is the loudest local zone, about −28 dB HVAC and −24 dB electrical, with the music player only to −74 dB. The stairwell is the quiet end: HVAC about −44 dB, electrical about −54 dB, music −80 dB.

Four spatial sources, all on the Ambience bus:

| Source | Position | Loop | Level | Reach |
|---|---|---|---|---|
| `DownPanelHum` | `(18.0, 1.5, 10.5)` | electrical | −24 dB | 7 m |
| `ServiceHum` | `(2.2, 1.6, 14.0)` | electrical | −22 dB | 8 m |
| `MechBay` | `(2.2, 1.5, 18.2)` | machine | −20 dB | 9 m |
| `StairHush` | `(2.0, 3.2, 57.0)` | fan | −32 dB | 6 m |

A headless load of Floor 5, then Floor 4, then Floor 3 kept one music player. `active_floor` moved from `"F05"` to `"F04"` to `"F03"`. Floor 5's spatial players were gone after the scene change. This was not a windowed listen. The drone is still not the final score.

## Later floors

Give the floor a small script that calls `Atmosphere.claim` with its own id, builds its own zone list, and parents its sources to itself. Release on exit. Do not reuse Floor 4's or Floor 3's anchors. Do not add those placements until that floor's pass is approved.

## What was not verified

No one listened in a window. There is no gameplay recording. Headless playback only shows that the players start, that the office holds the music down, and that the electrical bed moves between the server room and the office. Levels may be too quiet or too thick once heard. The wire board was not dragged, and an elevator was not ridden in a window. The registry still maps `F04_DOWN_PANEL` to `F04_DOWN` and `F04_UP_PANEL` to `F04_UP`. The save file was not rewritten.
