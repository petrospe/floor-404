# Floor 404 — Environmental Storytelling

## Purpose
Let the building tell the story through ordinary workplace traces, research terminals, handwritten papers, and wall markings. The player should not know in advance whether an item is mundane, a puzzle clue, or a disturbing piece of evidence.

## Delivery formats
1. **Distinctive computers:** powered-on displays, unusual terminal content, subtle screen glow or sound; interact to read emails, logs, and reports.
2. **Desk notes:** paper, sticky notes, printed memos; readable on interaction; position near plausible office props.
3. **Wall writing:** marker messages in corridors, storage, and stairwells; readable in world, with optional accessible close-up/transcript.

## Content balance (initial proposal)
Aim for ~120 unique entries across the building, subject to playtesting: ~42 mundane, 36 narrative, 24 unsettling, 18 puzzle clues. These are writing targets, not mandatory scene counts.

## Example content — drafts, not canon
| Placement idea | Text | Function |
|---|---|---|
| Floor 4 workstation | `BUILD 2003.04 — FAILED` | Subtle 2003 reference |
| Floor 3 corridor | `WHO TURNED OFF THE PEOPLE?` | Unease |
| Floor 5 desk | `Don't trust the floor numbers.` | Spatial doubt |
| Floor 7 terminal | `ACTIVE USERS: 1` | Isolation |
| Floor 9 note | `I remember a meeting that never happened.` | Memory doubt |
| Floor 11 wall | `YOU HAVE BEEN HERE BEFORE.` | Possible resets |
| Floor 12 terminal | `OBSERVER 404 — STATUS UNKNOWN` | Identity question |
| Floor 15 archive | `REALITY VERIFICATION: INCONCLUSIVE` | Ambiguity |
| B2 console | `ORIGIN NOT FOUND` | Culmination |

## Contradictory traces
- `They are watching us.`
- `There is nobody watching. That's the problem.`
- `What if we are the ones watching?`
Place these far apart and let players interpret them.

## Bostrom / 2003 references
Use 2003 sparingly, e.g. an archived research file and an optional citation: `Bostrom, N. (2003) — Are You Living in a Computer Simulation?`. Do not turn the philosophical argument into a confirmed in-game scientific result.

## Proposed implementation architecture
- Data-driven entry catalog with stable ID, floor, placement, medium, content, optional puzzle reference, and discovery state.
- Reusable Godot interaction components for terminal/paper; wall writing can be static decal/mesh with optional transcript.
- Subtle `E — Read` prompt, readable UI, keyboard/controller handling if supported, and optional journal of discovered entries.
- Persist discovered IDs only where needed; avoid duplicating the save system.
- Inspect project architecture before choosing file formats, scripts, or autoloads.
- Test legibility, texture orientation, collision, distance, and performance in actual gameplay.

## Pilot
Start with 8–12 hand-placed entries on Floor 4, then evaluate discoverability and tone before scaling to Floor 3 and later floors. Do not modify existing architecture just to accommodate notes.

## Floor 4 canon
Nineteen stable ids. The first eleven are the pilot plus Ellis's office. Phase 2B added eight, all outside that office. The reader shows the catalog body. Terminals use the black glass and left-aligned monospace face. Paper stays a centered note.

| Id | Readable center | Face |
|---|---|---|
| `f04_back_soon` | `(14.58, 0.895, 22.83)`, cubicle `(14.0, 0, 23.55)` | Back in five minutes. |
| `f04_phone_note` | `(1.70, 0.895, 44.14)`, cubicle `(2.1, 0, 43.5)` | Call me before you leave. |
| `f04_unsent_email` | `(26.00, 1.077, 49.13)` | Draft to A. Ellis, not sent |
| `f04_active_session` | `(5.40, 1.077, 47.68)` | Session active, last input 18:07 |
| `f04_meeting` | `(11.31, 0.828, 134.18)`, table `(10.85, 0, 134)` | Tomorrow 09:00, engineering review |
| `f04_internal_chat` | `(-8.00, 1.057, 150.83)` | Messaging up, no users |
| `f04_security_exits` | `(-22.00, 1.077, 81.13)` | Employee exits recorded: 0 |
| `f04_interrupted_log` | `(21.90, 1.057, 98.10)` | Service operational, queue holding |

`f04_security_badges` still says the badges read OUT. The exit count is a different screen, in another room. `f04_server_log` still says the sessions closed. The active session is a desk that did not. 18:07 is only on Ellis's terminal and that one session. The meeting handout does not replace the wall agenda in the same room.

## Floor 3 canon
Twenty-two stable ids, added in Phase 3 without changing the labyrinth. The reader shows the catalog body. Terminals use the black glass and left-aligned monospace face. Paper stays a centered note. Centers below are the readable's world position on the generated floor. Ordinary notes are the nearer of the placed set. The two terminals at the west end are the farthest from every arrival.

Ordinary workplace, eight:

| Id | Center | Face |
|---|---|---|
| `f03_toner` | `(60.61, 0.92, 45.07)` | Toner low again. Third request this month. |
| `f03_calls` | `(55.39, 0.92, 26.33)` | Don't forward my calls. Back after lunch. |
| `f03_review` | `(81.07, 0.92, 39.39)` | Thursday review. Bring the Q3 notes. |
| `f03_folders` | `(49.65, 0.92, 43.31)` | Left cabinet is empty. Order more folders. |
| `f03_badge_hours` | `(73.01, 0.92, 15.25)` | Badge office closes at 17:00. Temporary cards at reception. |
| `f03_standup` | `(89.37, 0.96, 34.74)`, meeting table | Standup moved to 10:15. Same room. |
| `f03_copier` | `(94.74, 0.96, 16.53)`, meeting table | East copier jams. Use the other one. |
| `f03_lunch` | `(13.93, 0.96, 28.38)`, break table | Leftovers in the fridge are labeled. They are not yours. |

Contradictory records, six:

| Id | Center | Face |
|---|---|---|
| `f03_memory` | `(45.67, 0.92, 23.39)` | I remember a meeting that never happened. |
| `f03_repeat` | `(13.65, 0.92, 15.31)` | I have already been in this room. |
| `f03_workday` | `(58.33, 0.92, 0.61)` | Monday. Again. |
| `f03_floor_numbers` | `(13.65, 0.92, 71.31)` | Don't trust the floor numbers. |
| `f03_directory` | `(22.08, 1.10, 41.01)`, terminal | EMPLOYEE DIRECTORY / Service unavailable. |
| `f03_missing_room` | `(33.89, 1.10, 58.92)`, terminal | Room listed in directory. Physical location unverified. |

Unsettling, six:

| Id | Center | Face |
|---|---|---|
| `f03_warm_chairs` | `(39.39, 0.92, 38.88)` | The chairs were warm. Nobody was here. |
| `f03_lamps` | `(95.39, 0.92, 30.33)` | Every lamp is on. Every desk is empty. |
| `f03_identity` | `(32.51, 0.92, 38.34)` | If you find this, how do you know I wrote it? |
| `f03_watchers` | `(37.92, 1.10, 82.99)`, terminal | There is nobody watching. That's the problem. |
| `f03_active_users` | `(34.08, 1.10, 69.01)`, terminal | ACTIVE USERS: 1 |
| `f03_memory_error` | `(10.08, 1.10, 57.01)`, terminal | RECORD INCONSISTENCY DETECTED |

Philosophical or technical, two. These are the farthest placed terminals. The citation is a bibliography line on a desk, not a statement that the building is a simulation.

| Id | Center | Face |
|---|---|---|
| `f03_observer` | `(1.01, 1.10, 62.47)`, terminal | OBSERVER 404 / STATUS UNKNOWN |
| `f03_research` | `(5.32, 1.10, 70.99)`, terminal | Bostrom, N. (2003). Are You Living in a Computer Simulation? |

The five ordinary sticky desks also carry one existing desk prop on the other side of the monitor. The rest of the floor keeps the furniture the generator already placed. Rendered close-ups are in `docs/screenshots/phase3/`.

## Floor 5 canon

Three entries, added in Phase 4B. They are the only new Floor 5 text. More notes wait for a later pass. None of them has to be read before the card can be taken. The card is on the hook either way.

| Id | Center | Text |
|---|---|---|
| `f05_car_tag` | `(24.39, 1.50, 51.89)`, beige wall east of car 5-up | CAR 5-UP OUT OF SERVICE. Do not reseat the board. Stair S5. Key on the facilities hook, night desk. |
| `f05_facilities_log` | `(1.32, 0.82, 28.69)`, flat on the night desk | INSPECTION 5-UP. 12 MAR — car held. 14 MAR — car released. The dates do not agree. S5 card is on the hook by the door. |
| `f05_stair_plate` | `(0.22, 1.46, 50.45)`, west of the locked stair door | S5. Facilities holds the card. |

Local +Z on each plate faces the reader. Rendered views are in `docs/screenshots/phase4b/`. The draft line `Don't trust the floor numbers.` in the table above is still only an example. It is not one of these three.
