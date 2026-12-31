# 10 / Staff Recreation

Revision 02. Standalone walkthrough available in `res://scenes/floors/floor_10.tscn`. All 65 rooms have static furnishings. Change Ends, scoreboards, gallery glazing, working reflections and travel remain planned. The descriptions below include design targets.

![Staff Recreation plan](floor_10_layout.png)

[Vector plan](floor_10_layout.svg) · [Grid data](floor_10_layout.json)

## Arrival and circulation

On 09 the final reception call ends with a ball bouncing behind the lift. On 10 the west doors open beside R25 Check-in. A matching white ball rolls across the empty landing and stops beside the lift. The landing floor holds a discarded fixture card. Duplicate the card at Check-in so missing the ball costs nothing.

The west lift opens into a short landing between Weights and Check-in. There are 17 separate circulation areas. No continuous corridor crosses the floor. The 65 rooms include 36 irregular footprints. The grid defines the outline of each room, including recesses and projecting corners.

Use the training rooms as shortcuts in the north. Lockers B has a second entrance through Yoga. The central lounge breaks the approach to the courts. The two playing areas share the same clear table layout but have different perimeter alcoves. Cross the gallery from A to B or use the team-room passage. In the east the café and arcade open onto a narrow connector, with the arcade leading to another passage behind Darts. Keep public routes usable without crossing a shower, toilet or maintenance room.

| Area | Floor and walls | Distinguishing details |
|---|---|---|
| R17 Weights and R19 Cardio | Speckled charcoal rubber, ivory walls, teal lower band | Weight racks and a row of idle treadmills. Only the last display counts steps. |
| R21 Studio | Pale beech boards, horizontal handrail | One mirrored wall. Test a low-cost reflection treatment before adding a live view. |
| R05–06 and R11–12 | Small cream tiles with teal grout | Metal lockers, slatted benches, showers and drains. Leave both locker entrances visible. |
| R42 and R44 | Matte blue sports vinyl, warm white walls, orange court markings | Identical table positions and fluorescent strips. Large A/B letters and directional arrows on the scoreboards. |
| R43 Gallery | Maple seating tiers, glass on both sides | Both scoreboards can be compared from one bench. Keep glass clear of the two side doors. |
| R45–46 | Faded violet carpet with small geometric flecks | Café and original CRT cabinets. A dim amber token return marks the interactive cabinet. |
| R47–48 | Cork and felt | Darts, billiards and a low pool-table light. |

R06 and R11 each have six [Shower Set](https://www.blendkit.com/get-blendkit/fe7f19a9-cc00-4c13-a57f-85e82bf061c6/) fixtures by Abraham Ballesteros (BlenderKit Royalty Free) and two benches. The optimized mesh uses materials without image textures. [Main row](screenshots/f10/showers.png) and [side alcove](screenshots/f10/alcove.png)

[R07](screenshots/f10/wc7.png) and [R10](screenshots/f10/wc10.png) use mirrored 8 m square layouts. Each has five stalls on a 1.36 m pitch and [four sinks](screenshots/f10/sinks.png) on a 1.45 m pitch. [Men](screenshots/f10/wcmen.png) and [women](screenshots/f10/wcwomen.png) symbols face the corridor.

R46 and R63 use 30 static cabinets from [Arcade machine kit](https://www.blendkit.com/get-blendkit/cee06550-ddd6-4d24-8031-2ee46aeb5b31/) by Angel Saavedra, BlenderKit Royalty Free, 1K. Six meshes share materials in `models/blendkit/arcade_kit_1k.glb`. Each cabinet has a box collider fitted to its bounds and an emissive display. [Cabinet preview](screenshots/f10/cabinet.png)

## Puzzle proposal — Change Ends

The last employee match has two winners. Restore the correct result on the physical scoreboard in the gallery. No timing challenge, sound recognition or knowledge of sport rules is required.

1. **R25 Check-in.** The fixture card reads “MATCH 17 / 412 ELLIS v 421 ELIAS / RESULT DISPUTED”. Its reverse lists the courts, the replay cabinet in R46 and the gallery.
2. **R42 Court A.** The opening photograph shows Ellis at the window end and Elias at the door end. The final board reads “WINDOW 11 / DOOR 9”. The magnetic names still match the opening photograph.
3. **R44 Court B.** The same match number and totals appear, but the name strips are reversed. Both rooms have the same window and door icons. The player can inspect each board from either side.
4. **R46 Arcade.** Press E at the replay cabinet to step through three dated stills. The players exchange ends once. In the last still the winning player's sleeve is hidden, but the window is visible behind them. A text log records the change and the winning end. A jammed token slot returns an employee badge marked 412.
5. **R43 Gallery.** Use E to swap the two physical name strips, then pull the result lever. An incorrect submission leaves the controls accessible and reports “CHECK THE CHANGE OF ENDS”. Replays remain available.

**Solution.** After the swap, Elias occupies the window end and wins 11–9. Court B is correct. The scoreboard prints “WINNER 421 / LOSER 412 / SPECTATORS 1”. A second print line identifies the spectator as 412. A seat folds up in the empty gallery.

## Progression and validation

Proposed travel rule. The answered call on 09 grants entry. Keep the return to 09 available from arrival. A confirmed match grants onward clearance, with the lift to 11 held until Conference exists. Persist completion without replaying the seat animation on Continue.

The design grid is 32 × 20 cells at 4 m per cell. Rows run north to south. Positive values identify rooms, zero indicates circulation, and negative values identify lift destinations. Door centres use half-cell coordinates. The 65 rooms have 127 ordinary door openings plus two lift openings. A grid flood fill from the west landing reached all 640 cells with the openings clear. All 65 room footprints are internally connected. A second check excluding 18 service and private rooms reached every remaining cell, including the two lifts. Godot regression verified all 127 ordinary openings and reached 640/640 cells with doors open. The furnished scene passed the same clearance checks with both lifts open.

[Check-in](screenshots/f10/checkin.png) | [Gym](screenshots/f10/gym.png) | [Studio](screenshots/f10/studio.png) | [Court](screenshots/f10/court.png) | [Arcade](screenshots/f10/arcade.png) | [Pool](screenshots/f10/pool.png) | [Cardio](screenshots/f10/cardio.png) | [Cafe](screenshots/f10/cafe.png)
