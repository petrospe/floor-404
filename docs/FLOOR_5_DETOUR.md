# Floor 5 — The Detour

Phase 4B built this floor on 14 Dec 2026. The design below is the approved plan. The measured plate replaces the 22-cell prototype.

## Built

`scenes/floors/floor_05.tscn` runs `scripts/floor_05_level.gd`. `scripts/standard_floor.gd` is unchanged and is no longer used by this scene.

The plate is 95 cells of 4 m. 55 rooms are reachable from the down lobby. Halls and the two cars are not counted as rooms. Eleven rooms have a single neighbor: fan room, phone room, valve room, pipe room, gallery, one storage room, restroom, the up-panel alcove, the tool room, the fire alcove, and the sealed upper landing. The other rooms open into each other or into a hall, and the three cross halls join the service band to the corporate band.

Service rooms and the service hall use the concrete tile. Corporate rooms, the cross halls, and both lobbies use carpet. East outside walls of corporate rooms are windows. Service rooms hold racks, wall cabinets, and shelves. Offices hold the existing desk, chair, and CRT.

| Marker | Position | Facing |
|---|---|---|
| `FromF04` | `(22.0, 0.05, 6.4)`, down lobby | North, into the floor |
| `ContinueSpawn` | `(14.0, 0.05, 10.0)`, south vestibule | North |
| Floor 4 `FromF05` | `(-18.2, 0.05, 202.0)` | Unchanged |

`F05_DOWN` and `F05_DOWN_PANEL` are the existing eight-wire pair. The down cabinet forwards E to that panel. After repair, the car still loads Floor 4 at `FromF05`.

`F05_UP` and `F05_UP_PANEL` are kept. The up car sets `hold_out_of_service` on `ElevatorPanel`. The default of that export is false, so other floors are unchanged. The north cabinet is `condemned_panel.gd`. It beeps and does not open the wire UI or call `complete_panel`. An old save that already lists `F05_UP` still loads. The lamp stays red and the button does not travel.

The S5 card is a small box on a hook on the east wall of the maintenance office, beside the door, at `(3.88, 1.36, 31.15)`, local +Z facing into the room, letters `S5` on that face. E takes it only after `f05_stair_key` is written. A failed write leaves the card on the hook. There is no inventory screen. The beep is the existing one.

The stair door stays open once `f05_stair_unlocked` is written. New Game clears both flags. A save that has the unlock without the key is given the key on load. The upper door beeps and never calls `FloorTransition.go_to`. The climb is a switchback: ten risers of 0.17 m on each flight, treads of 0.29 m, a mid landing at 1.70 m, and an upper landing at 3.40 m. Closed concrete risers are visual. An invisible ramp carries the capsule. The upper door reads FLOOR 6 and ACCESS RESTRICTED.

Save version stays 1. Optional `world_flags` holds only `f05_stair_key` and `f05_stair_unlocked`. Missing or unknown flags are ignored. The three new story ids are `f05_car_tag`, `f05_facilities_log`, and `f05_stair_plate`. The catalog is 44 entries. Further Floor 5 notes wait for Phase 4C.

Atmosphere claims `"F05"` from `scripts/audio/floor_05_atmosphere.gd` and releases it on exit. Four spatial sources: down-panel hum, service-room hum, the mechanical bay, and a quiet stair fan. The drone stays at −80 dB in the lobbies and is not the final score.

Rendered frames are in `docs/screenshots/phase4b/`.

## Design (approved 14 Dec 2026)

Working title: Floor 5 — The Detour. The floor is the first break in the eight-wire elevator chain. The car back to Floor 4 still uses that puzzle. The car toward Floor 6 cannot be repaired that way. A maintenance stair is the forward route. Floor 6 does not exist yet, so the stair ends on a sealed landing that stays on Floor 5.

## 1. Current prototype

This section describes the 22-cell prototype that Phase 4B replaced. The live scene is the plate in the Built section.

`scenes/floors/floor_05.tscn` was a `Node3D` whose script was `scripts/standard_floor.gd` with `floor_id = F05`. That script also contains an unused Floor 3 spec. The live Floor 3 does not use it. After Phase 4B, no scene uses it.

The F05 spec is 22 cells of 4 m, all carpet. There is no `WorldEnvironment` on this floor (`_environment` runs only for the unused Floor 3 spec). The flicker routine is the old harsh one, and Floor 5 never adds lights to it. Every fifth lamp is simply dim.

| Space | Cells | Role today |
|---|---|---|
| Hall | `(2,1)`–`(2,6)` | One straight corridor |
| Down car | `(2,0)` | `F05_DOWN`, button lit for floor 4 |
| Up car | `(2,7)` | `F05_UP`, button lit for floor 6 |
| Down panel | `(1,1)` | `F05_DOWN_PANEL` at `(4.4, 1.35, 6.0)` |
| Up panel | `(3,6)` | `F05_UP_PANEL` at `(15.6, 1.35, 26.0)` |
| Office | `(0,3)` `(0,4)` `(1,3)` `(1,4)` | One suite |
| Office B | `(3,2)` `(3,3)` `(4,2)` `(4,3)` | One suite |
| Side room | `(3,1)` `(4,1)` | Off the south hall |
| Exit alcove | `(0,6)` `(1,6)` | Locked red EXIT on the west edge |

Markers:

- `ContinueSpawn` at `(10.0, 0.05, 14.0)`, yaw `PI`.
- `FromF04` at `(10.0, 0.05, 6.0)`, yaw `PI`, in the hall cell just north of the down car.
- No `FromF06`.

Registry, from `scripts/floor_registry.gd`:

- `F05_DOWN` goes to `F04`, panel `F05_DOWN_PANEL`, arrival marker `FromF05` on Floor 4. That marker already exists at `(-18.2, 0.05, 202.0)`.
- `F05_UP` goes to `F06`, panel `F05_UP_PANEL`, arrival marker `FromF05` on Floor 6. `F06` has an empty scene path.

`ElevatorPanel._travel` refuses an empty destination scene, plays the locked beep, and does not write the save. That is the current Floor 6 refusal. `complete_panel` still marks `F05_UP_PANEL` complete and appends `F05_UP` to `activated_elevators`, so the up-car lamp turns green and the press then beeps.

`GameState` persists `save_version` 1, `completed_panels`, `activated_elevators`, `discovered_entries`, `last_activation_floor`, `last_activation_panel`, `current_floor`, and `game_completed`. `SaveManager.load_save` rejects any version other than 1. Unknown panel, elevator, and story ids are dropped. There is no key, door, or flag field.

`Door` can name a `required_key`, but the player has no `has_key` and no key list. That path never succeeds. `LockedExit` never opens. There is no inventory UI.

Reusable without new art: the 4 m carpet, concrete, wall, window, door, and ceiling kit; elevator cabin, doors, and call plate; both electrical-panel meshes and the eight-wire UI; `StoryReadable`; the atmosphere autoload and synthesized beds; desks, chairs, shelves, cabinets, CRTs, racks, ladder, extinguisher, copier, fridge, and plants.

Not in the project: a stair mesh, a key mesh, a mechanical-plant mesh, an out-of-service sign mesh. Phase 4B should build the stair, the access card, and the sign from boxes and `Label3D`. No downloads.

## 2. Floor plate

North is +Z, the same axis as the other floors. The player still arrives from Floor 4 at the south car, the car whose registry id remains `F05_DOWN`. The condemned car stays at the north end, id `F05_UP`.

The plate is a corporate window band and a parallel service band, joined at the south, the middle, and the north. It is not a grown labyrinth. Offices sit on carpet. The service band sits on concrete.

55 named rooms is the target:

| Band | Count | Rooms |
|---|---:|---|
| South | 5 | Down lobby, down-panel closet, south vestibule, reception, copy room |
| Corporate | 22 | 12 window offices in pairs, 4 inner offices, 2 manager offices, admin bay, two meeting rooms, conference room, break room, restroom, phone room |
| Service | 22 | Two electrical rooms, riser, two mechanical rooms, valve room, four storages (two of them dead ends), maintenance office, workshop, janitor, IT closet, records, parts cage, supply closet, night desk |
| North and stair | 6 | Up lobby, up-panel alcove, stair vestibule, stair well, sealed upper landing, fire-cabinet alcove |

Door mix to draw toward, not a generator quota: about 20 one-door rooms, about 25 two-door rooms, about 8 three-door rooms, and two junctions with four approaches. Paired offices keep the window band from becoming a row of dead ends. True dead ends are the two storages, the supply closet, and the valve room. The maintenance office has one door, on the service corridor, and the up-car tag names it.

Loops: the two bands form one long loop; the mid cross-link makes a second; the stair vestibule ties the service corridor back to the up lobby. Every mandatory stop sits on that graph. The down-panel closet opens off the arrival lobby. The stair vestibule opens off both the service corridor and the up lobby.

`ContinueSpawn` belongs in the south vestibule, outside the stair and outside both cars. `FromF04` belongs in the down lobby, facing the hall. Floor 4's `FromF05` marker is not moved.

## 3. Progression

1. Ride `F04_UP`. Land at `FromF04` in the down lobby.
2. The down closet is the familiar eight-wire board. Solving it still calls `complete_panel("F05_DOWN_PANEL")`, activates `F05_DOWN`, and rides to Floor 4 at `FromF05`.
3. The north car is lit as out of service. Its call plate never travels. The alcove cabinet keeps the id `F05_UP_PANEL` and does not open the wire UI, so a new session cannot complete that panel.
4. A tag on the car names stair S5 and the facilities hook in the maintenance office.
5. The office log repeats the hook and disagrees with itself about the inspection date. The access card is on that hook.
6. Taking the card sets `f05_stair_key` and clears the hook. There is no inventory slot and no HUD.
7. The stair door opens only when that flag is set, then sets `f05_stair_unlocked` and stays open on later visits.
8. The well climbs to a landing whose upper door is sealed. Using it does not change scene, does not change `current_floor`, and does not write `game_completed`. The player walks back down.

Optional notes can sit on other desks. The route does not require them.

## 4. Puzzle

The failure is mechanical, and the board is the wrong tool. The tag, the log, and the card are the whole puzzle.

Proposed clue text, to be appended later as new ids. The existing 41 ids stay as they are.

- `f05_car_tag`, on the north car: "CAR 5-UP OUT OF SERVICE. Do not reseat the board. Stair S5. Key on the facilities hook, night desk."
- `f05_facilities_log`, in the maintenance office: a short log whose two inspection lines disagree, and whose last line says the S5 card is on the hook by the door.
- `f05_stair_plate`, beside the locked door: "S5. Facilities holds the card."

The card is a small box and a label reading `S5`, hung in that office. `maintenance_key.gd` hides it when the flag is already set.

`stair_door.gd` uses the existing door frame. It does not use `Door.required_key`, because the player has no key list. Locked use plays the existing beep. Unlocked use plays the door and sets the second flag.

The sealed upper door is a steel leaf in a frame, with a push bar. The plates read FLOOR 6 and ACCESS RESTRICTED. It must not call `FloorTransition.go_to`.

When a Floor 6 scene exists, that door is the place that may call `go_to("F06", "FromStair")`, and only when `scene_path("F06")` is non-empty. The stair is not a third elevator. The registry rule is still two elevators on Floor 5.

## 5. Saves

Do not bump `save_version`. A bump makes `load_save` reject every current file.

Proposed optional field, absent on old saves:

```json
"world_flags": ["f05_stair_key", "f05_stair_unlocked"]
```

`apply_dictionary` appends known flags and warns on unknown ones, the same way it treats story ids. A missing field means no flags. "Route available" is not stored. It is true when `f05_stair_unlocked` is set.

`F05_DOWN_PANEL`, `F05_UP_PANEL`, `F05_DOWN`, and `F05_UP` stay in the registry and in any save that already has them. Loading does not delete a completed up panel.

An old save that already activated `F05_UP` still loads. The north car stays out of service anyway, so the stored activation does not move the player and does not open Floor 6. The lamp stays red. The down car still honors `F05_DOWN` if that id is already active. Continue on `F05` uses the new `ContinueSpawn`. Position was never saved, so a redesigned plate does not strand a coordinate from the 22-cell hall.

Softlocks to refuse:

- Hiding the card before the flag write succeeds.
- A stair door that locks behind the player. It stays open once unlocked, and the upper door never consumes the card.
- Sending `current_floor` to `F06` while that scene path is empty.
- Putting `ContinueSpawn` inside the locked well.

Return to Floor 4 does not depend on the card. A player who never finds the stair can still repair `F05_DOWN` and leave.

This field is a schema extension. It needs an explicit yes before Phase 4B writes it.

## 6. Files Phase 4B would touch

Create:

- `scripts/floor_05_level.gd` — the plate, markers, cars, panels, stair, and atmosphere hook.
- `scripts/stair_door.gd`
- `scripts/maintenance_key.gd`
- `scripts/story/floor_05_story.gd` — the three clues only.
- `scripts/audio/floor_05_atmosphere.gd` — claim `"F05"`, release on exit.

Modify:

- `scenes/floors/floor_05.tscn` — point the script at `floor_05_level.gd`.
- `scripts/story/story_catalog.gd` — append the three `f05_` ids.
- `scripts/game_state.gd` — read and write `world_flags` if the schema is approved.
- `scripts/elevator_panel.gd` — one exported `hold_out_of_service`, default false. The north car sets it. Floors 3 and 4 leave it false. When set, the plate stays red and `_travel` beeps without calling `go_to`, even if `F05_UP` is already in the save.

Leave untouched:

- `scripts/standard_floor.gd`, including its unused Floor 3 spec and its old F05 spec.
- Floor 3 and Floor 4 scenes and scripts.
- `scripts/floor_registry.gd` ids. No third elevator.
- The 41 existing story bodies.
- The live save file.

Atmosphere, once the plate exists: quiet corporate band, isolated electrical hum at the two service rooms and the down closet, a machine bed in the mechanical rooms, a quieter stair. Reuse the synthesized beds. No voices. The drone stays a stand-in and stays at −80 dB in the lobbies. Few spatial sources, freed with the scene.

## 7. Risks

- Editing `elevator_panel.gd` can change Floors 3 and 4 if the new export is not default-false and unassigned.
- A save-version bump invalidates every file. The optional array avoids that only if version stays 1.
- Retargeting `floor_05.tscn` leaves a second, unused F05 layout inside `standard_floor.gd`. Nothing else instances that script today.
- A Continue from the old prototype lands in a different hall. That matches current Continue rules and will surprise a player who expected the 22-cell corridor.
- Building the stair from boxes can block the capsule if a step collider is too tall. The well needs a walk test.
- Clue text that faces a shelf or a car can clip, as the Floor 3 shelf note did. Place the three clues on desks, the car plate, and the door, and ray-test them.
- Dressing 55 rooms with the current prop set can repeat. Keep service rooms sparse.

## 8. Checks before calling 4B done

Headless, without starting a session and without calling `complete_panel` or `note_discovery` on the live autoload:

- Floor 5 loads, `FromF04` and `ContinueSpawn` exist, both panel ids exist, both elevator ids exist.
- The down car still resolves to Floor 4. The up car beeps and does not change scene, including when a detached save dictionary already contains `F05_UP`.
- Solving is not invoked on the live save. A detached dictionary that completes `F05_DOWN_PANEL` gains `F05_DOWN` only.
- The up cabinet does not add `F05_UP_PANEL` when used.
- The card is reachable from `FromF04` without entering the stair. The stair door does not open before the flag. After the flag, it opens, and the upper door still does not call `go_to`.
- Every new story id is new. The 41 old ids and the two watched bodies (`18:07`, `BUILD 2003.04 — FAILED`) match.
- An old dictionary with `F05_UP_PANEL`, `F05_UP`, and no `world_flags` still loads. A dictionary with the new flags round-trips. `save_version` is still 1.
- Leaving Floor 5 clears `active_floor`. Loading Floor 4 still claims `"F04"` and does not keep Floor 5 sources.
- The player's `user://savegame.json` hash is unchanged by the test run.

Window, after that: walk the tag, the log, and the card; open the stair; confirm the upper door stays put; repair the down board and ride back to Floor 4; ride Floor 4 up again and land on `FromF04`.

## 9. Approval needed before 4B

Approved 14 Dec 2026, including the five decisions in this section. Phase 4C is not started.

1. Add optional `world_flags` at save version 1. Do not bump the version.
2. Add `hold_out_of_service` to `ElevatorPanel`, default false.
3. Phase 4B builds the plate, the down puzzle, the condemned up car, the card, the stair, the three clues, and the Floor 5 atmosphere. Optional extra notes wait.
4. `standard_floor.gd` stays as it is. Only `floor_05.tscn` changes script.
5. The upper landing is the Floor 6 placeholder. It never travels and never writes the save.
