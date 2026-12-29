# Milestone 2 — Smallest Complete Playable Greybox Slice

**Target Match Length:** ~10 minutes total (`Planning` 0:45 + `Tactical Primer` 3:30 + `Vehicle Transition` 0:45 + `Linear Getaway` 4:00 + `Results` 0:30, plus clean round reset).  
**Default Camera Mode:** Stock Fortnite Third-Person (`EnableFirstPersonProof := false`) until Milestone 1B passes on 2 clients.  
**Core Rule:** **No circular race laps or repeated pursuit loops.**

---

## 1. Color-Coded Greybox Material Legend

Keep greybox visuals crisp and colorblind-friendly (pair every zone color with a beacon/icon and text callout):

| Zone / Element | Hex Color | Purpose in Slice 1 |
| :--- | :--- | :--- |
| **Neutral Structures** | `#6B7280` | Walls, cover blocks, ramps, highway guardrails, buildings |
| **Amber Interactables** | `#F59E0B` | Doors/gates, hack terminals, supply/mod pads, route-choice switches |
| **Cyan Objective (Active / Enforcers)** | `#06B6D4` | Primer objective perimeter, Enforcers spawn signage & HUD marker |
| **Gold Objective (High-Value / Rats)** | `#FACC15` | Primary target core, Extraction Point beacon, Rats HUD marker |
| **Green Vehicle Transition Zone** | `#22C55E` | Staging bay between Primer Arena and Getaway Corridor; vehicle spawn pads |

---

## 2. Compact Point-to-Point Island Layout (ASCII Schematic)

```text
  [ ENFORCERS SPAWN (Cyan) ]         [ RATS SPAWN (Gold) ]
              \                             /
               v                           v
        +-----------------------------------------+
        |     TACTICAL PRIMER ARENA (Neutral)     |  ~80m x 80m compact CQB
        |   [Amber Cover/Switch]  (Gold/Cyan Obj) |  capture/hack arena
        |         [NPC Fill Spawners x2]          |
        +--------------------+--------------------+
                             | (Amber Gate opens on Phase 3)
                             v
        +-----------------------------------------+
        |  GREEN VEHICLE TRANSITION ZONE (#22C55E)|  Rats + Enforcers staging
        |  [Rat Vehicles x2] [Enforcer Vehicles x2|  Clear sightline forward
        +---------+---------------------+---------+
                  |                     |
        (Branch A)|                     |(Branch B)
        v         |                     |         v
   +--------------+--+             +----+---------------+
   |  NORTH EXPRESS  |             |  SOUTH INDUSTRIAL  |  ~350m–450m each
   |  Wide, fast     |             |  Tighter turns,    |  (ONE-WAY ONLY,
   |  long sightlines|             |  cover & Amber     |   NO LOOP BACK)
   |  [Boost Pads]   |             |  shortcuts/hazards |
   +--------------+--+             +----+---------------+
                  |                     |
                  +----------+----------+
                             v
        +-----------------------------------------+
        |   GOLD EXTRACTION ZONE (Point-to-Point) |  End of corridor:
        |   Rats enter -> Rats Win Getaway        |  stops match, shows Results,
        |   Timer expires -> Enforcers Win        |  resets cleanly to Round N+1
        +-----------------------------------------+
```

**Standalone Getaway Compatibility:** When `StandaloneGetawayMode := true`, `ta_match_director` skips Phase 2 (`Primer`) and teleports both teams directly into the **Green Vehicle Transition Zone**, running the exact same Phase 3 → Phase 4 → Phase 5 contract.

---

## 3. UEFN Device Inventory & `@editable` Wiring Table

Wire each placed UEFN device to the matching `@editable` property on a single placed `ta_match_director` Verse device:

| `@editable` Property | UEFN Device Type | Recommended Slice 1 Settings |
| :--- | :--- | :--- |
| `FirstPersonCamera` | `gameplay_camera_first_person_device` | `Add to Players on Start = Off`, `Priority = 10` (used only when `EnableFirstPersonProof := true`) |
| `OverheadCommandCamera` | `gameplay_camera_fixed_point_device` | Positioned ~65m above Primer/Transition area angled downward; `Add to Players on Start = Off`, `Priority = 20` |
| `CommandViewInputTrigger` | `input_trigger_device` | Input = `Creative Input Action 1` (e.g., `Tab` / `C` / controller bind), `Register on Start = Off` (Verse registers per player) |
| `PrimerCaptureObjective` | `capture_area_device` | Centered in Primer arena; `Enabled at Game Start = Off`, `Capture Radius = 4m`, `Base Time = 8s` |
| `VehicleTransitionZone` | `volume_device` | Covers the Green staging bay (#22C55E) |
| `GetawayVehicles` | `[]vehicle_spawner_device` | 4 total (2x Rats getaway sedans/sports cars, 2x Enforcers interceptor SUVs/sports cars); `Respawn on Destroy = Off` (Verse controls reset) |
| `NorthBranchTrigger` | `volume_device` | Placed ~60m down `North Express` to broadcast active route choice on shared HUD |
| `SouthBranchTrigger` | `volume_device` | Placed ~60m down `South Industrial` to broadcast active route choice on shared HUD |
| `ExtractionZone` | `volume_device` | Covers the Gold extraction pad at the end of the corridor |
| `EnforcersNpcSpawners` | `[]npc_spawner_device` | 1–2 spawners assigned to Team 1 (Enforcers); `Enabled at Start = Off`, `Despawn AIs When Disabled = On` |
| `RatsNpcSpawners` | `[]npc_spawner_device` | 1–2 spawners assigned to Team 2 (Rats); `Enabled at Start = Off`, `Despawn AIs When Disabled = On` |
| `EnforcersPrimerTeleporter` | `teleporter_device` | Inside Enforcers Primer spawn room |
| `RatsPrimerTeleporter` | `teleporter_device` | Inside Rats Primer spawn room |
| `EnforcersGetawayTeleporter` | `teleporter_device` | Inside Green Zone behind Enforcer vehicles |
| `RatsGetawayTeleporter` | `teleporter_device` | Inside Green Zone behind Rat vehicles |
| `ScoreManagerEnforcers` | `score_manager_device` | `Activating Team = Team 1`, `Score Award Type = Add` |
| `ScoreManagerRats` | `score_manager_device` | `Activating Team = Team 2`, `Score Award Type = Add` |
| `RoundSettings` | `round_settings_device` | `Reset Class Each Round = Yes`, `Keep Items Between Rounds = No` |
| `EndGameDevice` | `end_game_device` | Backup match-end trigger after final round |

---

## 4. Recommended `Island Settings` (Slice 1)
- **Max Players:** `12` (supports 2 players up to 2×3-squad lobbies; raise only after perf check).
- **Teams:** `Team Index = 2` (Team 1 = Enforcers, Team 2 = Rats).
- **Team Size:** `Dynamic` (Verse balances via `fort_team_collection` during registration & Planning Board overrides).
- **Join in Progress:** `Spawn on Next Round` (or `Spectate`) so late joiners cannot drop into the middle of an active vehicle chase without a car.
- **Total Rounds:** `4` (lets QA test 2+ consecutive rounds plus non-repeating scenario rotation).
- **Allow Building:** `None` | **Environment Damage:** `Off` (protects greybox corridor geometry).
- **Locomotion:** Fortnite native default (sprint, mantle, slide enabled).
- **Memory Target:** Stay well under Epic's **100,000-unit** publishing limit (aim `< 35,000` units during greybox).
- **Age Rating & Content:** Fictional tactical objectives only; zero real-world incidents or licensed brands.

---

## 5. Private Playtest Verification Checklist

### Gate A — 2-Client Private Fortnite Session (Host + Alt/Second Client)
- [ ] Both clients load into **Planning Board** with consistent palette, select opposite factions (`Enforcers` vs. `Rats`), pick squads, and click `READY`.
- [ ] Phase transitions cleanly into **Tactical Primer**; HUD shows same live phase, timer, and score on both clients.
- [ ] Toggle **Overhead Command View** on Client A while Client B keeps fighting on foot — **confirm Client B is NOT paused and game state stays identical**.
- [ ] Send a tactical callout from Client A's Command panel; verify Client B sees the updated callout on their live HUD.
- [ ] Complete Primer objective (or let timer expire) → verify Primer NPCs despawn, Green Zone unlocks, vehicles spawn cleanly.
- [ ] Drive **North Express** on Round 1 and **South Industrial** on Round 2 — confirm HUD tracks active branch and there is **no circular loop**.
- [ ] Trigger **Extraction** (and verify timeout win for Enforcers in a second test) → confirm **Results Screen** shows matching winner/scores on both clients.
- [ ] Let Round 2 start automatically → verify **all cameras, UI overlays, scores/state, vehicles, and NPCs reset cleanly** with zero stuck widgets.
- [ ] Test **mid-match join** (Client B disconnects and rejoins during Primer or Getaway) — verify safe `Spectate`/`Spawn on Next Round` and valid HUD.
- [ ] Verify **non-repeating scenario rotation** (`sector_01_relay` ≠ `sector_02_depot` back-to-back).

### Gate B — Cross-Platform Friend Playtest
- [ ] Invite **1 eligible friend on another supported platform** (console or mobile) using a **private** island playtest code *(only after Demetre's approval)*.
- [ ] Check UI text legibility, touch/controller navigation on Planning & Command buttons, frame stability, vehicle handling, and audio clarity.
- [ ] Record test evidence and update [usage-receipts.md](usage-receipts.md).
