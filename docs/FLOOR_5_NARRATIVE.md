# Phase 4C — The second copy

Design approved to start 20 Dec 2026. All five English entries are implemented. See [player views](screenshots/phase4c/records/).

On Floor 4, every badge went out at 18:02. Ellis's computer still showed 18:07. On Floor 5, someone has gone to the trouble of making two copies of a maintenance record. Only one copy says the lift was safe to use. Who took the other one?

## What the player can find

The order below follows a possible walk from the south lobby. Each piece must also work in isolation. Positions are proposed host centres in metres (X, Z) from the current Floor 5 furnishing code. They are not final text coordinates.

### 1. Reception • f05_carbon

Handwritten slip on the player-facing edge of ReceptionDesk (25.3, 4.75), between the books and the pencil cup. Leave the walking lane to the copier clear.

> Please press hard.  
> The yellow copy goes to the night desk.  
> Last week all they got was my signature.

### 2. Corporate office • f05_reprint

Existing CRT at CorporateDesk (26.2, 11.38). Use the terminal layout. The job number links the printer to the later inspection sheet.

```
PRINT QUEUE   5 EAST
JOB 317   LIFT INSPECTION

18:01  ORIGINAL     OK
18:07  REPRINT      OK
       REQUESTED BY A. ELLIS
```

### 3. Meeting room • f05_callback

CRT on MeetingTable (26.2, 27.35). A technician's unsent reply gives a practical reason to leave the car out of service. The relay can be faulty even if the lift never moved.

```
DRAFT   Re 5-UP

I had the doors wedged open
on Five. The desk rang to
say the car had reached Six.

Leave the tag on. I'll check
the relay in the morning.
```

### 4. Conference room • f05_yellow_copy

Faded yellow sheet on ConferenceTable (28, 42), facing an accessible long side. Use the existing sticky-paper material. The release line is deliberately blank. Keep the original facilities log and the card hook unobstructed.

```
INSPECTION 317    CAR 5-UP
NIGHT DESK COPY

12 MAR   HELD
14 MAR   RELEASED BY __________

In pencil
I can feel the name through
the paper. Hold it sideways.
```

The pencil remark belongs on the visible face as a margin note. Do not require a rotate action or hide a usable code on the back. The player can blame poor carbon transfer, a missing signature or a changed record.

### 5. Break room • f05_collection

Folded note represented by a flat paper slip on BreakTable (25.8, 47.23). Face the room, away from the wall. The two empty chairs give the last sentence a physical reference.

> Ellis came up for the yellow copy.  
> I asked which office to put on the receipt.  
> He said 404.  
>  
> He sat down opposite me while I wrote it.  
> I wish I'd looked up.

This is one person's recollection. The number could be an office, a misunderstanding or an echo of the observer record on Floor 3. Avoid a new numbered door, a voice cue or an explanation of Ellis's identity.

## Route and limits

The north tag, night desk log and S5 plate remain the only puzzle instructions. Anyone who goes straight to Facilities can take the card, open S5 and return to Floor 4 without finding a single new document. At the top landing the existing sealed door is the payoff for the false arrival report. Keep it silent and sealed. No Floor 6 scene, transition, new world flag, forced event or save migration.

## Implementation checks

- Attach both screens directly to their CRT hosts using the shared inset. Keep ray targets clear of desk collision. Check all five from normal eye height, from the side and with E. Inspect the longest lines for clipping.
- Preserve the 44 current IDs and bodies. The implemented counts are 22 / 19 / 8 entries on Floors 3 / 4 / 5, 49 total. The regression suite checks these counts.
- Test an old save, optional discoveries in reverse order, a zero-discovery detour and a return visit. Use isolated data and verify the live digest. No new asset dependency.
