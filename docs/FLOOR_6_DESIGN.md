# Floor 06 — Technical Services

Phase 5A proposal. The 5B build implements the shell and stair route. Phase 5C adds furniture, the R36 board and two wall records. The north indicator stays red and the south turns amber on transfer. No journal entries or outbound rides were added. [Plan](../floor_06_layout.png) · [Grid data](../godot_project/scenes/floors/floor_06_plan.json)

## Walk from the landing

The stair door closes behind Ellis. The call indicator on the sealed north lift is already lit. Across the hall, R14 has a relay printer still feeding a short strip. Optional draft for the strip, with no new catalog ID

> 18:02   5-UP   HOLD  
> 18:07   6      ARRIVAL ACKNOWLEDGED  
> 18:07   5-UP   HOLD

Leave the discrepancy with inspection 317 unresolved. A second copy in Dispatch has the same timestamp and no arrival line. No scripted scare or required reading.

The north offices have cool white diffusers, sparse desks, trays and empty chairs. Follow the fan sound south along the right side of the enclosed shaft to R25. Its running fans and a label reading “LIFT REQUIRES COOLING” explain circuit B. Across the south hall, R36 faces the shaft's other side. The paired rooms offer a short route to the lift lobby via R35. A longer western loop passes repair benches, a mop cupboard and tape archives. Keep the shaft closed on all sides.

Reuse shared outlets, grilles, rain at windows and local lamp buzz. Reserve dark stretches for the perimeter. Give the stair, cross halls, breaker labels and lobby independent emergency lighting. Keep door swings and sightlines clear. Verify lettering from player height before accepting any art.

## Plan conventions

45 rooms exclude halls, stair, both cars and the shaft. Each pair is [x,z] in 4 m cells, north +Z and right −X. Adjacent cells within one zone or room connect freely. Door pairs specify shared edges with centered openings, brown ticks indicate a possible swing. Window pairs point outside. The south car has a separate sliding entrance facing (5,1). The north car has no usable entrance.

Match the existing S5 door at x 2.96, z 52.4 and landing height 3.4 on Five. Proposed local markers, pending collision tests

| Scene | Marker | Position in metres | Facing |
|---|---|---|---|
| F06 | FromStair and ContinueSpawn | (2.96, 0.05, 50.6) | −Z |
| F05 | FromF06Stair | (2.96, 3.45, 53.2) | +Z |
| F06 | FromF07 | (22, 0.05, 6) | +Z |

Use explicit door interaction in both directions. Keep S5 access after the first unlock. Return always works without power or another card. Never use the lift arrival for a stair journey. Keep F05_DOWN working to Four. Block F05_UP and F06_DOWN even with legacy activation. The south shaft assumes an independent upper service segment beginning on Six. Confirm this assumption before construction.

## R36 — transfer the load

R36 directs players to R25 until the interlock closes. A six-unit meter previews demand. Each switch has a printed value and a mechanical position indicator.

| Circuit | Units | Initial |
|---|---:|---|
| A · Office lights | 2 | On |
| B · Cooling | 2 | On |
| C · Test bank | 3 | Off |
| D · Lift | 4 | Off |

Start at 4/6. Switch A off, then D on and press Apply. All 43 office fixtures and 32 of 65 hall fixtures switch off in contiguous runs. The stair approach stays lit and the lobby indicator turns amber. B and D together are the only valid combination. The R36 switch order is unrestricted after auxiliary startup. Reject an overload with the requested total and leave the last legal state intact. Apply with missing loads identifies each missing circuit. Reset restores A+B. Preview changes stay local until Apply. Leaving an unsolved panel cancels the preview.

On success use GameState.complete_panel with F06_UP_PANEL, verify persistence and lock the solved display at B+D. On write failure offer retry and keep the stairs usable. Restore from existing completion data on load. Never force travel. Keep F06_UP out of service until a playable F07 destination and return marker exist.

## Construction checks

The design graph reached all rooms from (0,12) with lifts disabled. The shortest hall route to (5,1) takes 16 grid steps. Check physical clearance separately with furniture, both directions of stair travel, legacy saves, Continue after solving and failed save recovery. Test emergency visibility with A off and the audio falloff around R25. No scene or save changes in 5A.

## Implemented phone access

Before the first record, answer any F06 desk phone with E within one metre. Ringing alone leaves R02 and both R14 doors locked, including the Audit entrance. Answering removes all three no-entry signs and saves f06_call_answered. Ambient calls then resume their normal probability. Saves with a record already read or a completed transfer retain access. The first CRT read still triggers the shaft reveal.
