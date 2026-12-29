# UEFN / Verse Feasibility Matrix & Proof Protocols

**Project:** Target Acquisition — Fortnite Edition  
**Verified Against:** Official Epic Developer Documentation (`dev.epicgames.com/documentation/fortnite/`) on Dec 29, 2026.  
**Not Yet Inspected:** Original browser & Unreal prototypes at `C:\Target Acquisition` (blocked while working in remote Linux VM).

---

## 1. Pillar-by-Pillar Feasibility Matrix

| Pillar | Status | Verified Epic Support & APIs | Known Limits / Fallback |
| :--- | :--- | :--- | :--- |
| **Asymmetric Objectives (Primer)** | **Supported** | `capture_area_device`, `objective_device`, `timed_objective_device`, `tracker_device`, `score_manager_device` | None for Slice 1. Use `capture_area_device` + Verse score awards first. |
| **Factions & Teams (Enforcers vs. Rats)** | **Supported** | `team_settings_and_inventory_device`, `class_designer_device`, `fort_team_collection` (`GetTeams`, `GetTeam`, `AddToTeam`, `GetAgents`) | Ensure `Island Settings` sets Team Index = 2; map Team 1 = Enforcers, Team 2 = Rats. |
| **Up to 3 Squads per Team** | **Needs Proof** | Sub-squad tracking in Verse (`squad_id` enum: `Alpha`, `Bravo`, `Charlie`) + optional `class_designer_device` & UMG Squad View bindings | Fortnite natively exposes faction teams cleanly, not nested sub-squads. Needs 2+ client verification of HUD display and team-switch persistence. |
| **Autonomous NPC Fallback** | **Needs Proof (Split)** | **On-foot Primer:** `npc_spawner_device`, `guard_spawner_device`, custom `npc_behavior` Verse scripts (`/Fortnite.com/AI`). **Getaway driving:** `vehicle_spawner_armored_transport_device` docs state Armored Transport can be driven by players and AI characters. | General AI pursuit driving across branching roads in arbitrary vehicles is **not** turnkey in UEFN. Slice 1 fallback: **on-foot Primer NPC fill** when human count < threshold, **human-driven Getaway** (plus optional static ambush/guard roadblocks). |
| **Shared Live State (No Pause / Sim Split)** | **Supported** | Single server-authoritative Verse `creative_device` (`ta_match_director`) driving all cameras and `player_ui` widgets | None. Pushing/popping a player's camera or overlay never pauses multiplayer or forks simulation state. |
| **Overhead Command View & Command UI** | **Needs Proof** | `gameplay_camera_fixed_point_device` / `gameplay_camera_fixed_angle_device` (`AddTo`/`RemoveFrom`), Verse `player_ui` (`canvas`, `button_loud`, `ui_input_mode.All`) | **Hard limit:** Verse UI has **no arbitrary 3D world-click raycasting or RTS drag-box selection**. Command UI uses **discrete tactical buttons/zone selectors/callouts** wired directly to shared live state. |
| **First-Person ↔ Vehicle Camera** | **Needs Proof (Known Limit)** | `gameplay_camera_first_person_device` (`AddTo`, `RemoveFrom`, `RemoveFromAll`) + `vehicle_spawner_device` (`AgentEntersVehicleEvent`, `AgentExitsVehicleEvent`) | Epic's First Person Mode **does not support vehicles** and reverts players to third-person on entry; docs also note team changes may require manual camera re-add. **Slice 1 defaults to Stock Third-Person** until Milestone 1B passes on 2 clients. |
| **Native Vehicles & Linear Getaway** | **Supported** | `vehicle_spawner_*_device` (`AssignDriver`, `DestroyVehicle`, `RespawnVehicle`, enter/exit events) + `volume_device` / `race_checkpoint_device` | Never configure laps; use linear branching `volume_device` triggers converging on one extraction zone. |
| **Clean Round Reset** | **Needs Proof** | `round_settings_device.EndRound(Agent)`, `end_game_device.Activate(Agent)`. Non-persistable Verse variables reset per round (`persistable` data persists across games/sessions). | Must explicitly verify camera stack pop (`RemoveFromAll`), `player_ui` cleanup, vehicle destruction/respawn, and NPC despawn across 2+ consecutive rounds. |
| **Join-in-Progress (Multiplayer)** | **Supported** | `Island Settings -> Join in Progress` (`Spawn`, `Spectate`, `Spawn on Next Round`) + `fort_playspace.PlayerAddedEvent()` / `PlayerRemovedEvent()` | Recommend `Spawn on Next Round` or `Spectate` during Getaway for Slice 1 to avoid spawning mid-chase without a vehicle. |
| **Memory & Publishing Rules** | **Hard Constraint** | Epic enforces a **100,000-unit** memory cap for publishing, plus age-rating, IP/licensing, and accessibility guidelines. | Greybox island must stay well under 100,000 units before art pass; check memory calculation in UEFN before private/public publishing. |

---

## 2. Milestone 1B — 2-Client First-Person ↔ Vehicle Proof Test Protocol

Run this test in an **isolated test level** (or corner of the greybox island) using [../verse/ta_camera_proof_device.verse](../verse/ta_camera_proof_device.verse) **before** enabling First-Person Mode in `ta_match_director`.

### Required UEFN Devices
1. **1x `gameplay_camera_first_person_device`** — set `Add to Players on Start = Off`, `Remove on Elimination = Off`, `Priority = 10`.
2. **2x `vehicle_spawner_device`** (e.g., Sports Car or Sedan) — placed side by side with clear driving lane.
3. **1x `input_trigger_device`** — bind to a Creative Input Action (e.g., `Interact` or `Custom 1`) to toggle FP preference per player.
4. **1x `button_device`** — labeled `Trigger Round Reset Proof`.
5. **1x `round_settings_device`** — configure `Total Rounds = 4` (or higher for repeat checks).
6. **1x `ta_camera_proof_device`** (Verse) — wire all `@editable` references above.

### Test Cases (Execute with 2 Independent Clients: Client A & Client B)

| ID | Test Case | Expected Result | Client A Result | Client B Result | Notes / Screenshot Ref |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **CAM-01** | Client A toggles FP **On**; Client B stays **Off**. | Client A sees First-Person; Client B remains Stock Third-Person independently. | Pending | Pending | |
| **CAM-02** | Client A (FP On) enters Vehicle 1, drives 10s; Client B stays on foot. | Client A cleanly transitions to native 3P driving; Client B unaffected. | Pending | Pending | |
| **CAM-03** | Client A exits Vehicle 1; Client B enters Vehicle 2 then exits. | Client A cleanly returns to FP on exit; Client B stays 3P on enter & exit. | Pending | Pending | |
| **CAM-04** | Simultaneous vehicle enter/exit by both clients within 1s. | No camera bleed, no stuck cursor/reticle, no invisible mesh or duplicate weapon. | Pending | Pending | |
| **CAM-05** | Client A's vehicle is destroyed while Client A is inside (FP On). | Client A exits safely and returns to FP (or cleanly falls back to 3P without stuck lock). | Pending | Pending | |
| **CAM-06** | Press Round Reset button while Client A is driving & Client B is FP on-foot; inspect Round 2 spawn. | Both clients start Round 2 with clean camera stack (no stuck FP inside vehicle or orphaned camera). | Pending | Pending | |

**Decision Rule:**
- If **all 6** pass on 2 clients (and later with 1 cross-platform friend), owner Demetre may approve flipping `EnableFirstPersonProof := true` on `ta_match_director`.
- If **any** test fails or shows jarring jitter/bugs, keep `EnableFirstPersonProof := false` (**Stock Fortnite Third-Person**) for Slice 1 and document the exact failure above.

---

## 3. Browser Prototype Inspection Checklist (Fill In on Windows PC)

> **Read-Only Rule:** Open `C:\Target Acquisition` strictly for reading. Do **not** edit, move, or write inside it.

| Area | Questions to Verify Against Browser / Unreal Prototypes | Findings from `C:\Target Acquisition` |
| :--- | :--- | :--- |
| **Scoring Formula** | Exact points for Primer objective, eliminations, vehicle disable/intercept, Getaway extraction, and clean-escape bonuses? | Pending PC inspection |
| **Primer Mechanics** | Single capture point vs. multi-node hack vs. carryable intel item? Any overtime or sudden-death rule? | Pending PC inspection |
| **Faction Differences** | Do Enforcers and Rats differ in loadout, speed, spawn distance, vehicle class, or tactical cooldowns? | Pending PC inspection |
| **Planning Board Controls** | What decisions did players make pre-round (spawn, squad, route, gadget)? Which translate cleanly to Verse buttons? | Pending PC inspection |
| **Overhead Command Actions** | Exact command options offered in the browser prototype? Map each to a discrete button/zone trigger in `ta_ui_controller`. | Pending PC inspection |
| **Getaway Rules & Hazards** | Win conditions (safehouse arrival vs. timer vs. vehicle integrity)? Any roadblocks, alley shortcuts, or EMP/containment hazards? | Pending PC inspection |
| **Standalone Getaway Mode** | Starting scores, timer length, and vehicle staging differences when skipping Tactical Primer? | Pending PC inspection |
| **Original Lore & Naming** | Approved fictional names for factions, objectives, sectors, and callouts (verify no protected third-party IP)? | Pending PC inspection |
