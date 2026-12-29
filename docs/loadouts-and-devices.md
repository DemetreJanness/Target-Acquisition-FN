# Loadouts, Vehicles, Shutters & HUD Devices — Target Acquisition (Fortnite Edition)

**Owner Track:** Systems (Verse + Switch)  
**Scope:** Native UEFN devices verified against `dev.epicgames.com` documentation for Slice 1 greybox ([greybox-slice-plan.md](greybox-slice-plan.md)), aligned with the locked **`1 · Tactical Ops`** UI direction ([ui-style-guide.md](ui-style-guide.md)) and [../AGENTS.md](../AGENTS.md) (reuse native Fortnite systems; write Verse only where missing).

> **Verification Boundary:** This doc was authored without UEFN installed locally. Device names, options, and Verse methods listed below were verified against official `dev.epicgames.com` pages. Release-specific weapon pools, color swatches, and exact numeric limits are marked **`[PC Check]`** for a 2-minute pass inside the UEFN Details panel.

---

## 1. Faction Loadouts & Team Configuration

### Verified Override Hierarchy (`dev.epicgames.com`)
1. **`Island Settings`** — baseline defaults.
2. **`Team Settings & Inventory`** (`team_settings_and_inventory_device`) — overrides `Island Settings` where specified.
3. **`Class Designer`** (`class_designer_device`) — overrides both `Team Settings & Inventory` and `Island Settings` where specified.

### Recommended Slice 1 Setup (Minimal Device Count)
- Place **2× `team_settings_and_inventory_device`** (zero extra Verse wiring required for Slice 1; aligns directly with `AssignNativeTeam` in [../verse/ta_match_director.verse](../verse/ta_match_director.verse#L377-L382)):
  - **Enforcers:** `Team = Team 1` (matches `Teams[0]`), `Team Name = ENFORCERS` *(≤24 chars)*, `Team Color` → Steel Ice swatch (`#7EC8E3` closest match) `[PC Check]`.
  - **Rats:** `Team = Team 2` (matches `Teams[1]`), `Team Name = RATS` *(≤24 chars)*, `Team Color` → Burnished Gold swatch (`#E5A93C` closest match) `[PC Check]`.
  - Common verified options on both: `Grant Items On Respawn = Yes`, `Grant Condition = Always`, `On-Grant Behavior = Clear Items`, `Equip Granted Item` = primary rifle/SMG slot. Leave HUD override options at default so `Island Settings` / `hud_controller_device` remain authoritative (see Section 5).
- **Ammo & Grounded Gunplay:** Keep **Infinite Reserve Ammo = `On`** (or generous `Spare Weapon Ammo`) and **Infinite Magazine Ammo = `Off`** so firefights and vehicle chases require tactical reloads rather than spray-and-pray. Set resource-drop / building material values off (`Allow Building = None` in `Island Settings`).
- **Optional Slice 1.5 Expansion (`class_designer_device` & `item_granter_device`):**
  - Use **`class_designer_device`** only if you split factions into distinct squad roles (e.g., Breacher / Anchor / Driver). Each device defines one `Class Identifier`, `Class Name`, health/shields, movement toggles (`Sprinting`, `Sliding`), item drop behavior (`Delete` recommended to keep combat tidy), and registered items.
  - Use **`item_granter_device`** for mid-match phase grants (e.g., granting escape smoke or resupply at Phase 3 start). Verified options: `On Grant Action` (`Clear Inventory`, `Clear Items`, `Clear Resources`, `Keep All`), `Grant` (`Current Item` / `All Items`), `Grant Condition` (`Always`, `Only If Empty`, `Only If Space`, `Only If Not Owned`), `Equip Granted Item`, and `Cycle Behavior` (`Stop` / `Wrap`). Verified Verse API: `GrantItem`, `GrantItemIndex`, `CycleToNextItem`, `SetNextItem`, `ItemGrantedEvent`, `GrantItemWithCountEvent`.

### Grounded Asymmetric Loadout Archetypes *(R6 / Hardline / SWAT Tone)*
> **`[PC Check]` Weapon Pool:** Exact Fortnite weapon names, rarities, and attachments change across UEFN Content Browser releases. Pick grounded, non-cartoon, non-vaulted/non-IP equivalents matching the archetypes below.

| Slot | Enforcers *(Team 1 — Perimeter & Interception)* | Rats *(Team 2 — Interior Vault & Breakout)* | Tactical Intent |
| :--- | :--- | :--- | :--- |
| **Primary** | Tactical Carbine / Burst AR archetype | Compact SMG archetype | Long street/doorway holds vs. tight interior CQB |
| **Secondary** | Tactical / Pump Shotgun archetype | Light Carbine / Rifle archetype | Doorway breach & bay denial vs. alley & passenger fire |
| **Sidearm** | Semi-Auto / Suppressed Pistol archetype | Compact Pistol archetype | Fast swap backup while reloading |
| **Defensive Utility** | Shield Potion / Mini Shield archetype | Small Med / Fast Shield archetype | Enforcer attrition vs. Rats post-vault recovery |
| **Tactical Utility** | Breach/Recon throwable or barricade utility *(no arcade gadgets)* `[PC Check]` | Smoke / Cover concealment throwable *(no jetpacks or shockwaves)* `[PC Check]` | Line-of-sight breach vs. shutter breakout screen |

---

## 2. Native Vehicle Pairings (`vehicle_spawner_device`)

Match the asymmetric silhouettes in [greybox-slice-plan.md](greybox-slice-plan.md) — **4 spawners total** (2× Rats in West/East Green bays `#34D399`, 2× Enforcers on North/South perimeter streets).

| Faction / Spawn | Recommended Spawner | Crew Fit | Why It Fits |
| :--- | :--- | :--- | :--- |
| **Rats (West & East Bays)** | **Sedan Spawner** *(primary Slice 1)* | **4 seats** (fits 3-player Rat squad + matches 4-seat Crew Pips bar in [ui-style-guide.md](ui-style-guide.md)) | Unmarked urban getaway sedan silhouette; grounded turning and lower top speed than racing cars |
| **Rats *(Optional Alt)*** | **Sports Car Spawner** | 2 seats only | Faster breakout, **but** players' locker car skins override vehicle look (`dev.epicgames.com` doc warning) and 3-player squads cannot ride together |
| **Enforcers (North & South Streets)** | **SUV Spawner** | **4 seats** | Rugged tactical interceptor silhouette visually distinct from Rats' low sedan |

> **`[PC Check]` Verse Array Compatibility:** [../verse/ta_match_director.verse](../verse/ta_match_director.verse#L56-L57) declares `@editable GetawayVehicles : []vehicle_spawner_device = array{}` and calls `RespawnVehicle()` / `DestroyVehicle()`. Epic doc snippets did not print the exact subclass table for Sedan vs. SUV spawners — verify on PC that placed Sedan and SUV instances slot directly into `GetawayVehicles` without type errors.

### Grounded Urban-Getaway Settings (Not Arcade Racing)
*Note: Exact option labels differ slightly between Epic's Sedan, SUV, and Sports Car spawners (`[PC Check]` any variant label in the Details panel).*

| Setting Area | Recommended Value | Notes |
| :--- | :--- | :--- |
| **Respawn on Destroy** | `Off` (`Enable Respawn = Off` on SUV) | Verse owns round resets via `RespawnVehicle()` / `DestroyVehicle()` |
| **Respawn Vehicle when Enabled** | `Yes` *(or `Only if Needed`)* | Safe initial spawn at round start |
| **Destroy Vehicle when Disabled** | `Yes` | Clean round-reset safeguard |
| **Owning Team** | `Team 2` (Sedans) / `Team 1` (SUVs) | Prevents accidental bay theft in Slice 1; swap to `Any` later only if Demetre approves car hijacks |
| **Fuel Consumption** | `Uses Fuel` with `Starting Fuel = 100%` & `Fuel Use = Slow` *(or `Has Infinite Fuel` for greybox)* | Avoids frustrating stalls during a 4:00 linear chase while keeping grounded feel |
| **Boost** | **Disable / Minimize** (`Boost Fuel Use = No Boost` on Sedan when `Uses Fuel`; lower/disable boost regen on SUV `[PC Check]`) | Prevents Rocket-League/arcade nitro bursts |
| **Tire Selection** | `Road Tires` | Predictable asphalt handling on `Avenue North` / `Canal South` |
| **Spawn With Cow Catcher** | `No` | Keeps grounded urban silhouette |
| **Vehicle Radio** | `Off` `[PC Check]` | Keeps sirens, gunfire, and squad comms clear |
| **Collision & Damage** | Vehicle-vs-vehicle & environment collision damage = `On`; friendly vehicle collision damage = `Off` | Rewards PIT maneuvers & chokepoint ambushes without griefing teammates in bays |
| **Health & Explosion** | Moderate health (survives brief gunfire, fails under sustained pursuit); tuned explosion delay & player damage `[PC Check]` | Cars disable tactically instead of instantly wiping squads |
| **Color / Trim** | Matte dark/slate neutral (Enforcers SUV) vs. unmarked muted sedan (Rats) `[PC Check]` | Avoids neon/arcade liveries |

---

## 3. Physical Amber Exit Shutters (`#D97706`) — Phase 3 (`VehicleTransition`)

> **Current Verse Status:** [../verse/ta_match_director.verse](../verse/ta_match_director.verse#L226-L245) currently only updates `Snapshot.StatusLine` ("Amber shutter raised onto Green staging bays"). **No shutter device is wired in Verse yet.**

### Native UEFN Device Evaluation
| Device | Official Capability (`dev.epicgames.com`) | Slice 1 Assessment |
| :--- | :--- | :--- |
| **`prop_manipulator_device`** | Toggles visibility/collision of props in a volume (`Affects All Objects In a Zone`, `Start Hidden`, `Modify Prop Health` / `Is Prop Invulnerable`); `Hide Props When Receiving From` / `Show Props When Receiving From`; Verse `HideProps()` / `ShowProps()` / `RestoreHealth()` | **Best Slice 1 pick.** Zero animation assets, instant reliability, prevents players shooting shutters open early |
| **`prop_mover_device`** *(bonus note)* | Translates a building/prop smoothly (`Begin`, `Reverse`, `Reset`, `SetTargetDistance`, `SetTargetSpeed`, `Disable`) | Great **Slice 1.5 upgrade** for vertical roll-up motion on a single Amber greybox slab |
| **`cinematic_sequence_device`** | Plays Level Sequences for transform/audio coordination (`GoToEndAndStop`, `SetPlaybackFrame`, `SetPlaybackTime`, `SetPlayRate`, `Stop`, `Play`) | Best **Slice 2 polish** (hydraulic audio + warning strobe), overkill for greybox; verify replication on reset & late join |
| **`lock_device`** | Locks/unlocks/opens doors (`Starts Locked`, `Open`/`Closed`, `Unlock When Receiving From`, `Open When Receiving From`; Verse `Unlock`, `Open`, `ToggleLocked`, `ToggleOpened`) | **Not suited for custom shutters.** Epic docs state it *"only works with assets that have a door attached"* — fallback only if using a stock door wall |
| **`trigger_device`** | Signal relay (`Trigger Delay`, `On Triggered`, `Enable`/`Disable`/`Reset`/`Trigger`) | Useful fan-out relay from one event to both West & East shutters plus audio/beacon cues |

### Simplest Clean Slice 1 Wiring Recipe *(Zero Verse Edits)*
1. Place **2× Amber (`#D97706`) shutter props** spanning the West Loading Dock and East Alley Garage openings.
2. Place **1× `prop_manipulator_device`** at each shutter:
   - `Affects All Objects In a Zone = On` (shrink width/depth/height tightly around the shutter prop only — do **not** overlap frame walls or idling sedans `[PC Check]`!).
   - `Start Hidden = Off`, `Modify Prop Health = Yes`, `Is Prop Invulnerable = Yes`.
3. Place **1× `trigger_device`** named `AmberShutterRelay` (hidden in-game, `Trigger Delay = 0.0` or short breach beat).
4. **Direct Event Binding:**
   - `AmberShutterRelay` (`Trigger When Receiving From`) ← `PrimerCaptureObjective` (**`On Control Change Send Event To`**).
   - Both shutter `prop_manipulator_device` instances (`Hide Props When Receiving From`) ← `AmberShutterRelay` (**`On Triggered`**).
   - Reset note: Confirm round resets re-show `Start Hidden = Off` props automatically on Round 2 `[PC Check]`.

> **Slice 1 Limitation:** Direct Event Binding from `PrimerCaptureObjective` opens shutters on Vault Core capture (Rats win Primer), **but will NOT fire on Primer timer expiry** (Enforcers timeout blowout) or in `StandaloneGetawayMode`, because `ta_match_director.verse` drives those transitions.

### Recommended Slice 1.5 Optional Verse Enhancement *(Not Yet Wired)*
Add `@editable ShutterManipulators : []prop_manipulator_device = array{}` (or `@editable ShutterOpenRelay : trigger_device = trigger_device{}` if fanning out to `prop_mover_device` / `cinematic_sequence_device` / SFX) to [../verse/ta_match_director.verse](../verse/ta_match_director.verse):
- Call `HideProps()` (or `Trigger()`) inside `RunVehicleTransitionPhase` (covers capture win, timeout blowout, *and* `StandaloneGetawayMode`).
- Call `ShowProps()` inside `ResetPhaseDevicesForStart` and `CleanupBeforeRoundEnd`.

---

## 4. Native World-Space Wayfinding & HUD Beacons

Pair native Fortnite world/map markers cleanly with the locked **`1 · Tactical Ops`** Verse `player_ui` strip ([ui-style-guide.md](ui-style-guide.md)) — **no double-stacked floating icons, no vertical laser columns blocking sightlines**.

| Game Landmark (`#Hex`) | `beacon_device` Config *(Badge / World)* | `map_indicator_device` Config *(Minimap / Overview)* | Notes |
| :--- | :--- | :--- | :--- |
| **Vault Core** (`#7EC8E3` Steel Ice) | `Badge` mode (skip tall beam inside building); `Custom Beacon Color` → light blue/cyan swatch `[PC Check]`; `Display Distance Text = On`; friendly/hostile text = `VAULT CORE` | `Show on Which Map = Both`, `Text = VAULT CORE`, `Text Color = Teal` *(or `Blue`)*, `Assigned Team = All` | Disable floating HUD marker on `capture_area_device` if it duplicates `beacon_device` |
| **Amber Exit Shutters** (`#D97706` Amber) | `Badge` mode; orange/amber swatch `[PC Check]`; `Friendly/Hostile` text = `EXIT BAY` (Rats) / `BREACH BAY` (Enforcers) | `Show on Which Map = Minimap`, `Text = EXIT SHUTTER`, `Text Color = Orange` | Active during Phase 3 (`VehicleTransition`) only |
| **Green Car Bays** (`#34D399` Emerald) | `Badge` mode; green/teal swatch `[PC Check]`; short `Hide HUD Icon At` so marker disappears right next to the car | `Show on Which Map = Minimap`, `Text = STAGING BAY`, `Text Color = Green` | Team-filter via `Team Visibility` (`Team 2` Rats sedans; `Team 1` Enforcers SUVs) |
| **Safehouse Extraction** (`#E5A93C` Gold) | `Badge` or subtle `Both`; gold/yellow swatch `[PC Check]`; offscreen directional arrow `On`; text = `EXFIL` (Rats) / `BLOCK EXFIL` (Enforcers) | `Show on Which Map = Both`, `Text = SAFEHOUSE EXFIL`, `Text Color = Yellow`, `Show Objective Pulse to Friendly Players` (optional) | Active during Phase 4 (`LinearGetaway`) only |

- **Verified `beacon_device` Verse API** *(not yet wired in `ta_match_director.verse`)*: `Enable`, `Disable`, `AddToShowList`, `RemoveFromShowList`, `RemoveAllFromShowList`. For Slice 1, drive phase visibility manually or bind via Direct Event Binding; add optional Verse arrays in Slice 1.5 so timeout/standalone transitions toggle beacons in lockstep.
- **Why NOT `objective_device` in Slice 1:** `objective_device` is a **destructible HP target** (`Custom Objective Text` capped at **12 chars**, `100 HP` default). Our Vault Core is a **capture** objective (`capture_area_device`), so reserve `objective_device` only if Slice 2 adds shootable relay boxes or barricades.

---

## 5. Preventing HUD Clutter (`Island Settings` + `hud_controller_device`)

Verified Epic HUD priority order (highest → lowest):
1. **User Settings** *(exception: elements forced **hidden** by Island Settings or devices cannot be re-enabled by players)*
2. **`Team Settings & Inventory`** *(keep HUD overrides untouched so you don't accidentally fight global settings!)*
3. **`hud_controller_device`**
4. **`Island Settings`** *(baseline)*

### `Island Settings > User Interface` Baseline (Keeps `1 · Tactical Ops` Clean)
- **HUD Settings:**
  - `Show Top Center Score HUD = Off` *(Verse top strip already owns phase, timer & score)*
  - `Show Wood / Stone / Metal / Gold Resource Count = No`
  - `Show Resource Feed on Eliminations = No`
  - `Max Trackers on HUD = 0`
  - `Show Elimination Feed = No` *(optional: `Yes` only during debug testing)*
  - `Show Party Eliminations = No`
  - `Comm Marker Visibility = On` *(test whether native ping wheel helps squads or fights Command callouts)*
- **Nameplate Settings:**
  - `Always Show Nameplates = Always Show to Team` *(never reveal enemies behind walls)*
  - `Nameplate Line of Sight = Hide Behind Obstacles`
  - `Focus for Nameplates = Only Hostile` *(tune `Focus Angle` / `Focus Time` on PC)*
- **Map & Audio:**
  - Check **Map Settings** (`Overview Map` / keybind) so players opening the native map don't collide with `CommandViewInputTrigger` (`Tab` / `C`) `[PC Check]`.
  - Check `Visual Sound Effects` policy: Epic docs confirm it can be turned `Off` in `Island Settings`, **but verify accessibility trade-offs with Demetre before disabling** ([../AGENTS.md](../AGENTS.md)).

### Optional `hud_controller_device` Tuning
- Leave all options at `Do Not Override` unless overriding `Island Settings`.
- Test **`Show Vehicle HUD`** carefully: hiding it removes Fortnite's arcade boost/radio clutter, **but also hides native vehicle health & fuel gauges** — only turn `Off` once Verse UI renders live chassis integrity.
- Use **`Show Minimap`** deliberately (`Yes` during `LinearGetaway` helps corridor navigation; check overlap with `1 · Tactical Ops` compass strip).
- Silence native `score_manager_device` score popups if they overlap the Verse strip `[PC Check]`.

---

## 6. 2-Minute PC Details-Panel Verification Checklist
- [ ] **Content Browser Weapons/Items:** Pick current, non-IP, grounded weapons & smoke/shield items matching Section 1 archetypes; confirm `Infinite Reserve Ammo = On`, `Infinite Magazine Ammo = Off`.
- [ ] **Vehicle Spawner Array:** Confirm placed **Sedan** (`Rats`) & **SUV** (`Enforcers`) spawners are accepted by `ta_match_director.verse`'s `@editable GetawayVehicles : []vehicle_spawner_device` array.
- [ ] **Vehicle Details Labels:** Verify exact `Boost` disable/regen options, `Radio = Off`, `Tire Selection`, `Vehicle Health`, color swatches, and Sedan vs. SUV respawn option wording.
- [ ] **Amber Shutter Zone & Reset:** Confirm each `prop_manipulator_device` volume encloses **only** the shutter mesh (not concrete walls/cars), blocks weapon damage when closed, and resets closed on Round 2.
- [ ] **Beacon Swatches & Duplication:** Match `Custom Beacon Color` swatches to `#7EC8E3`, `#D97706`, `#34D399`, `#E5A93C`; confirm `capture_area_device` / `score_manager_device` native HUD popups don't duplicate Verse UI.
- [ ] **Map / Input Bind Collision:** Confirm native Overview Map key does not conflict with `CommandViewInputTrigger` (`Tab` / `C` / controller bind).
