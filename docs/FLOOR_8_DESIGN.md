# Floor 08 — Records & Archives

Standalone preview after 0.7.0. Open `res://scenes/floors/floor_08.tscn` to explore the empty rooms. Both cabins allow local door tests. Travel, furnishings and the records puzzle below are planned. The runtime grid is [floor_08_plan.json](../godot_project/scenes/floors/floor_08_plan.json).

![Floor 8 annotated plan](floor_08_layout.png)

[Vector plan](floor_08_layout.svg) · [Grid data](floor_08_layout.json)

## Arrival

The lift from 07 opens at the west end of a long aisle. A second lift is visible at the far end. Its call button is dark. A single sheet rests in the copier tray just inside R16, the first room on the left. The sheet records the badge Ellis just returned downstairs. A stamp reads **COPY OUTSTANDING**.

Keep the space quiet enough to hear paper feed from the lift. The paper must be visible even with sound muted. Use a worn grey-green vinyl floor in circulation areas and dark carpet in the staff rooms. Give the stacks long, cool fluorescent strips, leaving the tops of the shelves in shadow. Amber task lamps mark the working desks. Keep the centre line clear. Use the same door trim, CRT scale, wall finish and lift frontage as the previous floors.

## Layout contract

The plan spans 20 × 17 cells of 4 m. Thirty rooms exclude circulation and two lift cabins. The 56 door pairs connect adjacent cells. Each unassigned cell is circulation. Coordinates start at the north-west corner, with positive z toward the bottom of the drawing. Convert directions explicitly when adapting the existing floor builder. The lift exit cells describe the two additional sliding openings. The numbered squares are designer annotations only.

The north and south galleries reconnect via three cross aisles. Each shelving cluster has exits at both ends. The west and east lobbies have direct access to Intake and Release. Keep all record rooms accessible in any order. Use the same washroom fixtures in R18 and R22. The long-term personnel files belong upstairs on 09.

## Puzzle — The second copy

Ellis must reconcile one outstanding print job. All required information is repeated on 08. Prior discoveries and real-world timestamps never gate progress.

| Place | Evidence available with E | Deduction |
|---|---|---|
| R16 Intake | Return slip. Job 317, requested by A. Ellis, collected at 18:07. | Find the matching line in the north print ledger. |
| R03 Print ledger | Job 317, original 18:01 to shelf A, reprint 18:07 to shelf D. Job 371 also has an 18:07 entry. | Both the job number and time matter. Follow the D signs through Stacks D. |
| R30 Hold shelf | Drawer D holds 317-R and 371-R. The routing stamp on 317-R reads NIGHT DESK. | Take 317-R and look up its stamp at Dispatch. |
| R12 Dispatch | Routing sheet lists DAY DESK → Returns, NIGHT DESK → Release, INTERNAL → Audit. | Bring the selected folder to R20. |
| R20 Release | The CRT asks for the job slip and folder. A wrong folder is returned with its mismatched field highlighted. | Matching the slip with 317-R closes the outstanding request. |

R23 also holds the original 317-A. Allow folder swaps without losing the previous copy. Preserve the slip, held folder and completed filing on save. No forced clue order, reset penalty, timed actions or requirement to open unrelated doors. Keep the return lift available. Before 09 exists, display **FILE CLOSED / LIFT HELD** and keep onward travel disabled.

After filing, the copier in R16 feeds another page. Its only change is the signature line. This optional return visit rewards curiosity without blocking the route.

> JOB 317-R<br>
> RECEIVED BY A. ELLIS<br>
> COLLECTED BY A. ELLIS<br>
> WITNESS REQUIRED

The Floor 5 print queue already records both times. The unsigned night desk copy links the job to the held lift. The discrepancy does not explain who requested the reprint.

## First playable pass

1. Build a standalone greybox from the grid with both lift bays, all walls, openings and player collision. Keep 07 unchanged until round-trip travel works.
2. Walk the five stops in reverse as well as forward. Test both sides of every door and confirm sightlines from each lift. The grid connectivity check covers 340 cells and excludes furniture, door swings and player clearance.
3. Reuse the existing cabinet, copier, shelf and CRT models. Verify drawer and folder interactions need no new asset before committing to custom models. Check all English labels at eye height and from both approaches.
4. Exercise incorrect matches, repeated reads, saves while holding each folder, Continue and the return to 07. Measure the long aisle and dense stacks on all graphics presets before release.
