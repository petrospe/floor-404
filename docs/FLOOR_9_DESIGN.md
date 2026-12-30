# 09 / Personnel

Connected to Records. Direct preview in `res://scenes/floors/floor_09.tscn`. [Vector plan](floor_09_layout.svg) · [Grid data](floor_09_layout.json)

![Personnel floor plan](floor_09_layout.png)

## Arrival

Walk north from the west lift and turn right at Payroll to find Intake (R14). Planned story detail. Behind the glass a queue display reads **NOW SERVING / A. ELLIS**. An empty chair faces the glass. From the doorway the player can see the same chair on a waiting room photograph, occupied.

Use dusty rose plaster above a burgundy rail, muted wine lower panels, dark walnut doors and warm ivory room plaques. Grey wool carpet in offices, muted rose vinyl in circulation, cream tiles in service rooms. Keep fluorescent strips cool in the interview wing. A pair of amber lamps and three rows of linked chairs mark the central waiting area. Keep both sides of the chairs passable. Reuse CRTs, beige towers, filing cabinets and break equipment. A period staff portrait of Ellis remains an asset requirement.

## First furniture pass

The [reception desk](screenshots/f09/reception.png) has two workstations. The [boardroom](screenshots/f09/meeting.png) seats sixteen. Each [interview room](screenshots/f09/interview.png) has two opposing chairs. The [infirmary](screenshots/f09/ward.png) has three beds and two screens. The [break room](screenshots/f09/break.png) and kitchen both have appliances and vending machines. The first Intake phone rings after verification. Other phones are decorative.

All 50 rooms received furniture. The player capsule passed all 94 room doorways and reached all 480 cell centres after closing the ten stall doors. Eight camera views were inspected in Godot.

## Wayfinding

Revision 02 breaks the straight corridors into 12 separate public areas. Of the 50 rooms, 36 have recesses or projecting wings. Terracotta identifies six rooms that carry circulation. Keep a clear route around the boardroom table and past the ends of the infirmary curtains. Use the recesses for private desks, lockers and waiting chairs. Keep the return to 08 available throughout.

On the north route the Attendance office and the Boardroom interrupt the walk to the interview suite. In the south, a narrower path cuts through the break room and infirmary. The east wing branches into small review rooms. Repeat the directory at R14 and R49. Mark the three interview rooms A, B and C in large type. Preserve sightlines to the frosted glass at Intake and the burgundy doors of the Boardroom.

The origin is northwest. X increases east and Z south. Grid rows run north to south. Each four-metre cell holds its room number, 0 for public circulation or a negative lift destination. Door centres lie on boundaries at half-cell offsets. The runtime copy is [floor_09_plan.json](../godot_project/scenes/floors/floor_09_plan.json). With all 96 doorways open, a grid search from (1,7) reached 480/480 cells including both cabins. Each room is internally connected. Check door swings, sightlines and capsule clearance after building the greybox.

## Puzzle — The Second Chair

The printout on 08 asks for a witness. On 09 Ellis must certify a meeting he cannot remember. No carried item or optional reading from 08 is required.

| Room | Evidence visible with E |
|---|---|
| R14 Intake | Appointment card. “A. ELLIS / 18:07 / ATTENDANCE DISPUTED. Check R04 and R16. Certify at R49.” |
| R04 Attendance | Booking ledger. “18:07 / A / 412 / CANCELLED. 18:07 / B / 412 / PRESENT. 18:07 / C / 421 / PRESENT.” |
| R16 ID photos | Employee ID card dated 2003. “A. ELLIS / 412 / SOFTWARE ENGINEERING.” The neighbouring card says “A. ELIAS / 421”. |
| R11 Interview B | Two chairs with metal plates. “01 / SUBJECT” and “02 / WITNESS”. A carbon sheet reads “18:07 / 01 signed in at reception. 02 signed here. Seat register in R33.” |
| R33 Witness | Seat register. “B / 01 / 412. B / 02 / 412. C / 02 / 421.” The witness and the subject share the same badge. |
| R49 Sign-off | CRT form. “Select the attended room, witness seat and witness badge.” Use E to open the form. Cycle A/B/C, 01/02 and 412/421/417/402 using the arrows and click Confirm. |

**Solution** — B, 02, 412. The duplicate badge is deliberate. Provide room and seat identifiers in text as well as on the furniture. All evidence can be revisited in any order. Keep correct fields on a failed submission. Report only the first conflict, such as “Seat belongs to the subject.” No timer or inventory reset.

On success the CRT prints “ATTENDANCE CONFIRMED / TWO SIGNATURES / ONE EMPLOYEE”. Back at Intake the display now reads “NOW SERVING / A. ELLIS + 1”. After the call, a single table tennis bounce behind the east lift foreshadows Staff Recreation. Show the next department visually as well. Persist completion and never replay the sound on Continue. Keep onward travel held until 10 exists.

## First build

The standalone shell passed all 94 doorway sweeps and 480/480 cell checks with both lifts open. See [Intake](screenshots/f09/intake.png), [Boardroom](screenshots/f09/board.png) and [central hall](screenshots/f09/lobby.png). The existing closed job flag on 08 releases the east cabin. Collect the ID on the R16 desk to enable the return lift. Check the [seat plates](screenshots/f09/seats.png) and submit the [form](screenshots/f09/verification.png) at R49. After the lights dip, answer the ringing R14 phone with E to obtain clearance. Floor 10 remains held. Continue restores the badge, verification and answered call independently.
