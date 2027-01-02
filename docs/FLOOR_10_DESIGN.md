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
| R17 Weights and R19 Cardio | Speckled charcoal rubber, ivory walls, teal lower band | Weight racks and perimeter rows of idle treadmills. Only the last display counts steps. |
| R21 Studio | Pale beech boards, horizontal handrail | One mirrored wall. Test a low-cost reflection treatment before adding a live view. |
| R05–06 and R11–12 | Small cream tiles with teal grout | Metal lockers, slatted benches, showers and drains. Leave both locker entrances visible. |
| R42 and R44 | Matte blue sports vinyl, warm white walls, orange court markings | Identical table positions and fluorescent strips. Large A/B letters and directional arrows on the scoreboards. |
| R43 Gallery | Maple seating tiers, glass on both sides | Both scoreboards can be compared from one bench. Keep glass clear of the two side doors. |
| R45–46 | Faded violet carpet with small geometric flecks | Café and original CRT cabinets. A dim amber token return marks the interactive cabinet. |
| R47–48 | Cork and felt | Darts, billiards and two suspended pool-table lights. |

[R04 Laundry](screenshots/f10/wash04.png) and [R52 Kit Wash](screenshots/f10/wash52.png) use four copies each of the [BlenderKit washer](https://www.blendkit.com/get-blendkit/e72d30bc-e062-4467-a56d-931545975fbe/) by Rafael Miranda Mota, Royalty Free. Each 1K instance at 125% scale measures 75 × 106.25 × 68.75 cm (width × height × depth) with 3 cm gaps.

R17 and R40 use [Dumbbell with adjustable weights](https://www.blendkit.com/get-blendkit/cd6c4c9a-c7eb-4656-8552-6dd52e129f7d/) by Paweł Wałasiewicz. R17 also uses [Bench press](https://www.blendkit.com/get-blendkit/eb1a5394-a02f-4cb0-a5ed-fe8be786f3df/) by Dovydas Alytas. Both use BlenderKit Royalty Free models at 1K. [R17 rack](screenshots/f10/weights.png) and [R40 rack](screenshots/f10/warmup.png).

R06 and R11 each have six [Shower Set](https://www.blendkit.com/get-blendkit/fe7f19a9-cc00-4c13-a57f-85e82bf061c6/) fixtures by Abraham Ballesteros (BlenderKit Royalty Free) and two benches. The optimized mesh uses materials without image textures. [Main row](screenshots/f10/showers.png) and [side alcove](screenshots/f10/alcove.png)

[R07](screenshots/f10/wc7.png) and [R10](screenshots/f10/wc10.png) use mirrored 8 m square layouts. Each has five stalls on a 1.36 m pitch and [four sinks](screenshots/f10/sinks.png) on a 1.45 m pitch. [Men](screenshots/f10/wcmen.png) and [women](screenshots/f10/wcwomen.png) symbols face the corridor.

R46 and R63 use 40 static cabinets from [Arcade machine kit](https://www.blendkit.com/get-blendkit/cee06550-ddd6-4d24-8031-2ee46aeb5b31/) by Angel Saavedra, BlenderKit Royalty Free, 1K. Six meshes share materials in `models/blendkit/arcade_kit_1k.glb`. Each cabinet has a box collider fitted to its bounds and an emissive display. [Cabinet preview](screenshots/f10/cabinet.png)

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

## Recreation furnishing update

R14, R16, R33, R35, R37, R38, R64 and R65 use twelve full-size server racks (2.31 m wide, 2.06 m high, 0.66 m deep). R29 has three round tables, R45 has five and R60 has a two-seat table. R45, R59 and R60 each have an extra service counter and refrigerator. R46 gained ten cabinets.

R30 and R62 alternate nine 49 cm awards from Brave Heart on BlenderKit (Royalty Free), [Modern Gold Cup Trophy](https://www.blenderkit.com/get-blendkit/4c72f776-5acc-4d9e-8df5-dce79ba3e529/) and [Traditional Gold Trophy Cup](https://www.blenderkit.com/get-blendkit/07d84056-3255-4ba2-8406-9b4f7268584c/). The 1K budget exports use constant PBR materials adapted from the procedural originals. Neither uses bitmap textures.

[Replay](screenshots/f10/fit_replay_server1.png) | [Awards](screenshots/f10/fit_award_cup2.png) | [Lounge](screenshots/f10/fit_lounge.png) | [Cafe](screenshots/f10/fit_cafe.png) | [Cafe counter](screenshots/f10/fit_service_fridge1.png) | [Break](screenshots/f10/fit_service_fridge2.png) | [Kitchen](screenshots/f10/fit_service_fridge3.png) | [Arcade](screenshots/f10/fit_arcade.png)

### First aid and table football

R01 has two copies of the wall-mounted [First Aid Cabinet (Red)](https://www.blenderkit.com/get-blendkit/d5be9169-ab87-4486-bd2e-60642c09f55b/) by FriskyTater with adapted glass and paint, plus a [First Aid Bag](https://www.blenderkit.com/get-blendkit/1e2a0959-4774-454b-9a43-f7d30e1d6671/) by Dovydas Alytas on the worktop. R46 has three [French Art Deco Foosball Machines](https://www.blenderkit.com/get-blendkit/268d082b-e17b-4f0e-9a7e-31b63fbf429e/) by Joachim Bornemann and R63 has one. All three are BlenderKit Royalty Free models with a 1024 px texture limit, used as static props.

[First aid station](screenshots/f10/r01_medical.png) — A [green cabinet](https://www.blenderkit.com/get-blendkit/41587ae6-6b57-4b4f-90dd-df0250e0e1fa/) by FriskyTater sits between two red cabinets. All three are twice their imported size. [Medi Trolly](https://www.blenderkit.com/get-blendkit/55ab4191-b86d-4a87-ac43-f4b16a445e63/) by Yahku le Roux stands 1.20 m high. Both models use BlenderKit Royalty Free terms. [Wheelchair 01](https://www.blenderkit.com/get-blendkit/a155a609-1927-4c7e-a565-aff26a73b76c/) by Poly Haven is CC0. The two beds have matching [2 m dividers](screenshots/f10/screens01.png) with a 1.7 m centre aisle. The dividers use temporary local geometry pending licensed access to [Medical Privacy Screen](https://www.blenderkit.com/get-blendkit/234bca82-4f3b-4538-b592-c7ef9a88c673/).

[WC C](screenshots/f10/wc51.png) in R51 carries the [male symbol](screenshots/f10/icon51.png). Five stalls line the west wall into the [tiled alcove](screenshots/f10/alcove51.png), with [four mirrored sinks](screenshots/f10/basins51.png) on the north wall.

### R19 Cardio

Five perimeter rows of 5, 4, 2, 8 and 2 machines leave the centre clear. The 21 static Cybex 710T treadmills share one GLB converted from the display mesh in the supplied Treadmill+-+Cybex+710T.SLDPRT. Each unit measures 2.12 m long, 0.84 m wide and 1.508 m high. Graphite, steel, belt and console finishes are local game materials. The source CAD file is unchanged.

### R20 Bikes

Five groups of three stationary bikes share models/x4000.glb, simplified from the supplied X4000.usd. The imported size was scaled uniformly by 20 to put the saddle at 0.89 m. The resulting dimensions are 1.148 m long, 0.439 m wide and 1.306 m high. Each bike uses local game materials and a collision box fitted to the mesh.

### R47 Darts

Two stocked bookcases accompany three rows of four wall targets. All twelve targets share the [Dart board](https://www.blenderkit.com/get-blendkit/5cdd82dc-891b-4473-809b-ebaa31a520e6/) by Dovydas Alytas (BlenderKit Royalty Free). Each static board retains its 45 cm diameter and the existing 1.73 m bullseye height. The playing surface uses a 1024 × 1024 bake. Wire numbers and darts retain their geometry with adapted materials.

### Office, supplies, ventilation and recovery

R09 has three CRT workstations and three bookcases. R15 adds ten taped cartons, a ladder and a detergent shelf. R16 has four full-size server racks, two CRT workstations and a ladder. R23 adds two benches and two banks of four lockers.

### R48 Pool

Two [Blue Wolf tables](https://www.blenderkit.com/get-blendkit/8df90ab7-75c9-4b7c-82bc-3e208237e98c/) by Pushover (BlenderKit Royalty Free, 1K) share a GLB with adjusted felt mapping. Each table has seven static balls and a dedicated hanging light.

### R42, R44 and R48 equipment

R42 and R44 each have two [Table Tennis Paddles](https://www.blendkit.com/get-blendkit/78913e2e-0687-4589-96aa-7e2b7b99febf/) by Kin Chen with red and black rubber, plus a mesh net with posts, clamps and top tape. R48 has two five-slot racks on the east wall with [Pool Cues](https://www.blendkit.com/get-blendkit/30733947-e60f-48f7-b483-941aa4f94843/) by Pushover. Both BlendKit models use the royalty-free license and 1K exports. These props are decorative.
