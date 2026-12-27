# Floor 7 — After Hours

The visitor route and round trip from Floor 6 are playable. The design below describes the targets. See the roadmap for test coverage.

## The first minute

The lift opens into Visitor Services. Across a waist-high reception desk, a glass partition reveals a second lift and a row of empty waiting chairs. The direct door reads STAFF RETURN ONLY. A desk lamp shines on a printed route for the last visitor of the day. Someone has marked the first turn in pencil.

The player should see the destination immediately, learn one door rule within two minutes and find the way back to reception without retracing the entire route. Target a 15–25 minute first visit, then measure it in playtests.

## Plan

![Floor 7 plan](../floor_07_layout.png)

[Runtime plan](../godot_project/scenes/floors/floor_07_plan.json) · Revision 01 · 64 × 72 m bounding rectangle. The 70 enclosed rooms exclude eight circulation areas and two lift cabins. A and C each have 16 offices, B has 18, reception has eight and each wing has four additional support rooms. The diagram below shows connections only.

Use the upper left grid intersection as the local origin. Each step right is −4 m on world X and each step down is −4 m on world Z. Rectangles start at their upper left. Adjacent hall areas join freely except at the two explicit partition lines. Door coordinates mark opening centres. A true v means a vertical wall on the drawing. Glass and windows use [x, y, v]. Door kind k identifies ordinary doors, lifts, selectors A/B/C, progression gates AB/BC and return latches RB/RC. Selector points mark approach zones, with physical consoles to be mounted clear of the aisle.

From lift 06 follow the left corridor to A05/A06. A05 releases the gate into B10. Cross the interview hall to B04/B05. B05 releases the gate through B15 into C. Visit C05/C06 and return the pass at C05. Return the pass, then answer the middle reception phone (line 02) to enable lift 08. Unanswered calls resume on reload. The lower glass panel preserves the view from lift 06. The other panel separates B04 and B05.

~~~text
                  B · Interviews (18)
                  /                 \
            A–B gate              B–C gate
               /                       \
    A · Badges (16)                 C · Release (16) ── Lift to 08
              |       B return         |
              |          |          C return
              └── Reception (8) ───────┘
                         |
                    Lift to 06
~~~

The 12 remaining rooms form three four-room support clusters, one per wing. Include WCs, cleaning storage, copy rooms, a break room and facilities. Give each cluster two connections within its wing. Keep at least one short optional loop in each wing. No optional room bypasses a gate.

| Landmark | What the player sees | Navigation cue |
|---|---|---|
| Reception | Glass, low desk, waiting chairs | All return routes face the same desk |
| A · Badges | Narrow counters, badge trays, printer | Follow the numbered service windows |
| B · Interviews | Paired offices around a shared observation corridor | Look through interior glazing to compare door labels |
| C · Release | Long counter with a gap for returned passes | The chairs from reception are visible from behind |

Keep the outside windows rainy. Reuse shared lighting, sockets, ventilation, door plates, restroom finishes and shelf stock. Reserve the darkest pockets for optional rooms. Check glass and shadow cost on the GTX 950M before repeating partitions.

## Puzzle — One visitor at a time

Use E on the CRT in A07 Security, B06 Waiting or C07 Logs to alternate access between the two nearby doors. Each selector room has an independent entrance. Both plates use black lettering. The active door reads READY. The other reads HELD and shows a small no-entry symbol below the plate. Each door has a free mechanical exit from inside. Changing a selection never closes a moving door or traps a player.

The first reception CRT reads **Collect badge → Witness signature → Return badge**. Each selector shows the current room and the alternative. The player infers which room performs the next task from the space around it. No inventory screen or required document collection.

| Desk | Choices | Evidence and result |
|---|---|---|
| A | PRINT / ISSUE | A sign at the printer directs collections to ISSUE. Use the CRT there to take the visitor pass. The A–B reader now accepts it. |
| B | INTERVIEW / OBSERVATION | The interview desk has one chair. Behind the glass a second desk is labelled WITNESS. Stamp the pass in OBSERVATION to release B–C. |
| C | RETURNS / DISPOSAL | A posted closing procedure says signed passes must be logged before shredding. Feed the signed pass into RETURNS to clear the lift hold. DISPOSAL only accepts expired blanks. |

Initially PRINT, INTERVIEW and DISPOSAL are unlocked. Reloading restores the correct selection for each completed step. A wrong room provides a useful clue and a short exit. Readers explain what is missing. Repeated interactions cannot consume progress twice.

On the first visit to B and C, the player can unlatch the respective return door from the wing side. Each becomes a permanent two-way shortcut. The long route remains usable. After returning the badge, earlier doors retain clearance. Returning to Floor 6 is always possible.

## Reception closing sequence

Returning the pass starts a call on the middle phone. Within 10 m of that phone the lobby ceiling lights go out in rows, starting at the corridor. Answer with E within 1 m. The three displays read PASS RETURNED, ACTIVE USERS: 1 and VISITORS: 0. The first reception CRT links the call to the open Floor 03 session. The witness terminal matches the observer to the visitor. Reloading a completed visit restores the dark lobby without replaying the call.

## Integration and acceptance

- Start with a greybox of reception, the six choice rooms, both gates and both shortcuts. Playtest the route without developer directions before furnishing the full floor.
- Floor 6 already defines FromF07 and persists F06_UP_PANEL. The shared lift now connects both directions via FromF06 and FromF07. ContinueSpawn restores the visitor stage. Respect existing solved saves and never force travel.
- Persist pass issuance, witnessing, return and both shortcuts through existing world flags. Derive access from completed steps. Restore a usable desk selection on reload. Confirm a successful save before showing irreversible completion.
- Until Floor 8 exists, show PASS RETURNED / LIFT HELD and keep the onward lift unavailable. Never send the player to a missing scene.
- Test all eight selector combinations, free exit from every room, both shortcuts in both orders, repeat use, save failure, reload after every step and a round trip through Floor 6. Check actual player clearance with furniture and swinging doors.
- Review text at eye height on Low and High, with and without power near the arrival lift. Compare frame times in the glazed lobby and the longest corridor. Use isolated test saves.

## Previewing the lighting study

Open `res://scenes/floors/floor_07.tscn` in Godot 4.7.2 and press F6 to run the current scene. Walk with WASD and use E on doors. Use E at selectors and desk readers. Close the selected door before switching. Standalone visitor progress stays local. In normal sessions, completed steps and released shortcuts persist and the lighting follows progress.

| Key | Preview |
|---|---|
| F1 | [Arrival](screenshots/f07/seven_arrival.png) and [reception](screenshots/f07/seven_lobby.png) |
| F2 | Selected A fixtures go dark |
| F3 | Additional interview lights come on |
| F4 | [Reception after return](screenshots/f07/seven_late.png) with [desk light](screenshots/f07/seven_desk.png) |

[Vinyl hall](screenshots/f07/seven_hall.png) · [A](screenshots/f07/seven_blue.png) · [B](screenshots/f07/seven_interview.png) · [C](screenshots/f07/seven_returns.png)

The runtime grid snaps openings on grid intersections to the next cell centre along the drawn wall. The original drawing remains a design reference. The lighting colours approximate the intended temperatures. The initial 273 panels include 55 failed and 41 intermittent units before stage overrides. Faults favour offices and support rooms. Footsteps reuse the existing sample with surface-specific levels.

## Furniture preview

The 70 rooms now have a first furniture pass. The six puzzle rooms now include readers or directional clues. Try the following sequences in the standalone scene. Jumping keeps the current lighting stage. The stage indicator hides after three seconds.

| Jump | View | Lighting comparison |
|---|---|---|
| F5 | A05 Issue | [F1](screenshots/f07/fit1.png) then [F2](screenshots/f07/fit2.png) |
| F6 | B04 Interview | [F2](screenshots/f07/fit6.png) then [F3](screenshots/f07/fit3.png) |
| F7 | [C05 Returns](screenshots/f07/fit7.png) | Check the warm lighting |
| F8 | Reception | F1 then F4 |

Other views include [Observation](screenshots/f07/fitobs.png), [cleaning equipment](screenshots/f07/fitcart.png), [stalls](screenshots/f07/fitwc.png) and [washbasin](screenshots/f07/fitsink.png).
