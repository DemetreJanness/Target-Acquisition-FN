# Milestone 2 — Smallest Complete Playable Greybox Slice

**Target Match Length:** ~10 minutes total (`Planning` 0:45 + `Tactical Primer` 3:30 + `Vehicle Transition` 0:45 + `Linear Getaway` 4:00 + `Results` 0:30, plus clean round reset).  
**Default Camera Mode:** Stock Fortnite Third-Person (`EnableFirstPersonProof := false`) until Milestone 1B passes on 2 clients.  
**Tone:** Grown-up tactical action (**Rainbow Six Siege / Battlefield Hardline / Call of Duty / SWAT**) — zero arcade racing tropes, **no circular race laps or repeated pursuit loops**.

---

## 1. Color-Coded Greybox Material Legend

Keep greybox visuals restrained, grounded, and colorblind-friendly (pair every zone color with a beacon/icon and text callout):

| Zone / Element | Hex Color | Purpose in Slice 1 |
| :--- | :--- | :--- |
| **Neutral Concrete Structures** | `#525B66` | Target building walls, cover barriers, alleys, curbs, urban blocks |
| **Amber Interactive Shutters** | `#D97706` | Roll-up loading-dock shutters, hack/breach terminals, entry doors |
| **Steel Ice Objective / Enforcers** | `#7EC8E3` | Relay Vault Core marker, Enforcers perimeter entry & HUD accents |
| **Burnished Gold / Rats** | `#E5A93C` | Rats crew markers, Safehouse Extraction Garage beacon & HUD accents |
| **Green Vehicle Staging Bays** | `#34D399` | Painted loading bays directly outside the Amber shutters where getaway cars sit idling |

---

## 2. Asymmetric Building-Anchored Layout (ASCII Schematic)

Both **Planning** and **90° Top-Down Command** look straight down over this exact building-and-street footprint. The original Primer building physically anchors the start of the Getaway (no teleport between Primer and Vehicle Transition in full matches).

```text
   ============== AVENUE NORTH (One-Way Eastbound Street) ==============
    [Enforcer Interceptor SUV]       [ENFORCERS NORTH ENTRY (Steel Ice)]
                                               |
       +---------------+-----------------------+-----------------------+---------------+
       |  GREEN BAY    |                                               |  GREEN BAY    |
       |  WEST LOADING |          TARGET BUILDING (Primer)             |  EAST ALLEY   |
       |  DOCK         |  [Rats Crew Start Inside · Vault Core Center] |  GARAGE       |
       |  (#34D399)    |<-[Amber Shutter]             [Amber Shutter]->|  (#34D399)    |
       |  [Rat Sedan]  |             [NPC Fill Spawners x2]            |  [Rat Sedan]  |
       +-------+-------+-----------------------+-----------------------+-------+-------+
               |                               |                               |
               |               [ENFORCERS SOUTH PERIMETER (Steel Ice)]         |
               v                  [Enforcer Interceptor SUV]                   v
   ============== CANAL SOUTH (One-Way Eastbound Street) ===============
               |                                                               |
      (Corridor A: ~380m)                                             (Corridor B: ~380m)
               v                                                               v
   +-----------------------+                                       +-----------------------+
   |     AVENUE NORTH      |                                       |      CANAL SOUTH      |
   |  Wide city avenue,    |                                       |  Tighter industrial   |
   |  intersections, cross |                                       |  blocks, alleys,      |
   |  traffic sightlines   |                                       |  ambush chokepoints   |
   +-----------+-----------+                                       +-----------+-----------+
               |                                                               |
               +-------------------------------+-------------------------------+
                                               v
                         +-------------------------------------------+
                         |   SAFEHOUSE EXTRACTION GARAGE (Gold)      |
                         |   Rats enter -> Rats Win Getaway          |
                         |   Timer expires -> Enforcers Win          |
                         |   Results -> Clean Reset to Round N+1     |
                         +-------------------------------------------+
```

### Asymmetric Loop Rules (Zero Contradictions)
- **Asymmetric Planning:** Enforcers stage *outside* on the street perimeter and choose **Entry / Containment** (`NORTH ENTRY` or `SOUTH PERIMETER`). Rats stage *inside* the target building and choose **Exfil Door / Stashed Car Bay** (`WEST LOADING DOCK` or `EAST ALLEY GARAGE`).
- **Primer Shapes the Getaway:**
  - **Rats secure Vault Core first:** Rats earn `+250` and get a clean breakout head start as their chosen Amber shutter opens directly onto their idling sedan while Enforcers sprint back to exterior interceptors.
  - **Enforcers hold until timer expiry:** Enforcers earn `+250` and force a compromised blowout — emergency Amber shutter opens under perimeter containment while Enforcers are already outside by their SUVs.
- **Physical Breakout → True Urban Pursuit:** Rats exit the building shutter directly into the adjacent Green staging bay, board their car (`[ E ]`), and pull out onto **Avenue North** or **Canal South** with the **original Relay Building visibly receding behind**.
- **Standalone Getaway Compatibility:** When `StandaloneGetawayMode := true`, `ta_match_director` skips Phase 2 (`Primer`) and teleports both teams directly into the **Green Vehicle Staging Bays** / exterior interceptors, running the exact same Phase 3 → Phase 4 → Phase 5 contract.

---

## 3. UEFN Device Inventory & `@editable` Wiring Table

Wire each placed UEFN device to the matching `@editable` property on a single placed `ta_match_director` Verse device:

| `@editable` Property | UEFN Device Type | Recommended Slice 1 Settings |
| :--- | :--- | :--- |
| `FirstPersonCamera` | `gameplay_camera_first_person_device` | `Add to Players on Start = Off`, `Priority = 10` (used only when `EnableFirstPersonProof := true`) |
| `OverheadCommandCamera` | `gameplay_camera_fixed_point_device` | Positioned ~65m straight above center of Target Building at **true 90° straight-down (`Pitch = -90°`)** framing the open-roof interior plus flanking Green car bays and North/South streets; `Add to Players on Start = Off`, `Priority = 20` |
| `CommandViewInputTrigger` | `input_trigger_device` | Input = `Creative Input Action 1` (e.g., `Tab` / `C` / controller bind), `Register on Start = Off` (Verse registers per player) |
| `PrimerCaptureObjective` | `capture_area_device` | Centered inside Vault Core; `Enabled at Game Start = Off`, `Capture Radius = 4m`, `Base Time = 8s` |
| `VehicleTransitionZone` | `volume_device` | Covers the flanking Green staging bays (`#34D399`) directly outside the Amber shutters |
| `GetawayVehicles` | `[]vehicle_spawner_device` | 4 total (2x Rats unmarked getaway sedans in West/East Green bays, 2x Enforcers interceptor SUVs on North/South streets); `Respawn on Destroy = Off` (Verse controls reset) |
| `NorthBranchTrigger` | `volume_device` | Placed ~60m down `Avenue North` to broadcast active pursuit corridor on shared HUD |
| `SouthBranchTrigger` | `volume_device` | Placed ~60m down `Canal South` to broadcast active pursuit corridor on shared HUD |
| `ExtractionZone` | `volume_device` | Covers the Gold Safehouse Extraction Garage at the end of the one-way corridors |
| `EnforcersNpcSpawners` | `[]npc_spawner_device` | 1–2 spawners assigned to Team 1 (Enforcers); `Enabled at Start = Off`, `Despawn AIs When Disabled = On` |
| `RatsNpcSpawners` | `[]npc_spawner_device` | 1–2 spawners assigned to Team 2 (Rats); `Enabled at Start = Off`, `Despawn AIs When Disabled = On` |
| `EnforcersPrimerTeleporter` | `teleporter_device` | Exterior Enforcers street perimeter staging point |
| `RatsPrimerTeleporter` | `teleporter_device` | Interior Rats target-building staging hall |
| `EnforcersGetawayTeleporter` | `teleporter_device` | Street curb behind Enforcer interceptors (used only in `StandaloneGetawayMode`) |
| `RatsGetawayTeleporter` | `teleporter_device` | Inside Green staging bay behind Rat getaway sedans (used only in `StandaloneGetawayMode`) |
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
- **Allow Building:** `None` | **Environment Damage:** `Off` (protects greybox street and building geometry).
- **Locomotion:** Fortnite native default (sprint, mantle, slide enabled).
- **Memory Target:** Stay well under Epic's **100,000-unit** publishing limit (aim `< 35,000` units during greybox).
- **Age Rating & Content:** Fictional tactical objectives only; zero real-world incidents or licensed brands.

---

## 5. Private Playtest Verification Checklist

### Gate A — 2-Client Private Fortnite Session (Host + Alt/Second Client)
- [ ] Both clients load into **Asymmetric Planning Board**: Enforcers pick **Entry Sector** (`NORTH ENTRY` / `SOUTH PERIMETER`), Rats pick **Exfil Car Bay** (`WEST LOADING DOCK` / `EAST ALLEY GARAGE`), pick squads, and lock in.
- [ ] Phase transitions cleanly into **Tactical Primer** (Enforcers outside perimeter, Rats inside near Vault Core); HUD shows matching live phase, timer, and score.
- [ ] Toggle **90° Top-Down Overhead Command** on Client A while Client B keeps playing on foot — **confirm Client B is NOT paused and game state stays identical**.
- [ ] Send a faction-specific tactical callout from Client A's Command panel; verify Client B sees the updated callout on their live HUD.
- [ ] Complete Primer objective (and test timeout compromised blowout in a second run) → verify Primer NPCs despawn, Amber exit shutters open onto the idling Green bay vehicles, and **no teleport occurs in full matches**.
- [ ] Exit the building into the parked vehicle (`[ E ]`) and drive **Avenue North** on Round 1 and **Canal South** on Round 2 — confirm HUD tracks active pursuit corridor and there is **no circular loop**.
- [ ] Trigger **Safehouse Extraction** (and verify timeout win for Enforcers in a second test) → confirm **Results Screen** shows matching winner/scores on both clients.
- [ ] Let Round 2 start automatically → verify **all cameras, UI overlays, scores/state, vehicles, and NPCs reset cleanly** with zero stuck widgets.
- [ ] Test **mid-match join** (Client B disconnects and rejoins during Primer or Getaway) — verify safe `Spectate`/`Spawn on Next Round` and valid HUD.
- [ ] Verify **non-repeating scenario rotation** (`sector_01_relay` ≠ `sector_02_depot` back-to-back).

### Gate B — Cross-Platform Friend Playtest
- [ ] Invite **1 eligible friend on another supported platform** (console or mobile) using a **private** island playtest code *(only after Demetre's approval)*.
- [ ] Check UI text legibility, touch/controller navigation on Planning & Command buttons, frame stability, vehicle handling, and audio clarity.
- [ ] Record test evidence and update [usage-receipts.md](usage-receipts.md).
