# Floor 08 — Records & Archives

Connected to Visitor Services. Open `res://scenes/floors/floor_08.tscn` to explore the first furnished layout. The west cabin returns to 07. The east cabin serves 09 once the job is closed, including on existing saves. The Second Copy is playable with E. Direct launches keep progress in memory. After returning the pass on 07, answer reception line 02 to enable the trip to 08. The runtime grid is [floor_08_plan.json](../godot_project/scenes/floors/floor_08_plan.json).

The current [Intake](screenshots/f08/intake.png), [stacks](screenshots/f08/stack.png) and [Release](screenshots/f08/release.png) are staged for exploration. Use the tagged copier, CRTs, stack notice and folders on top of the filing cabinets. Automated checks verified 56 open doorways and all 340 cell centres with furniture in place.

![Floor 8 annotated plan](floor_08_layout.png)

[Vector plan](floor_08_layout.svg) · [Grid data](floor_08_layout.json)

## Arrival

The lift from 07 opens at the west end of a long aisle. A second lift is visible at the far end. Its call button is dark. A single sheet rests on top of the copier just inside R16, the first room on the left. The sheet records the badge Ellis just returned downstairs. Check the signature as well as print time and job number.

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
| R29 Stacks D | Transfer notice attached to the brown box in the first bay. | Follow the reprints to R30. |
| R30 Hold shelf | Five folders marked 317-R, 371-R, 713-R, 317-B and 317-C sit on the cabinets. The routing stamp on 317-R reads NIGHT DESK. | Take 317-R and look up its stamp at Dispatch. |
| R12 Dispatch | Routing sheet lists DAY DESK → Returns, NIGHT DESK → Release, INTERNAL → Audit. | Bring the selected folder to R20. |
| R20 Release | The CRT asks for the job slip and folder. A wrong folder is returned with its mismatched field highlighted. | Matching the slip with 317-R closes the outstanding request. |

R23 also holds the original 317-A. Allow folder swaps without losing the previous copy. Preserve the slip, held folder and completed filing on save. No forced clue order, reset penalty, timed actions or requirement to open unrelated doors. Keep the return lift available. Display **FILE CLOSED / LIFT READY** and enable the east lift.

After filing, the copier in R16 feeds another page. The new witness request already bears the visitor's signature. The sheet persists on Continue without repeating the filing effects. This optional return visit rewards curiosity without blocking the route.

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
