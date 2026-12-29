# Sector 01: Relay Vault Breakout — UEFN Greybox Build Blueprint

**Studio:** Moffett Media | **Owner:** Demetre Janness | **Track:** World & Pursuit (Atlas + Axel)  
**Target UEFN Project:** `C:\Games\Target Acquisition\` *(keep legacy prototypes at `C:\Target Acquisition` strictly **read-only**)*  
**Companion Specs:** [greybox-slice-plan.md](greybox-slice-plan.md) · [ui-style-guide.md](ui-style-guide.md) · [feasibility-matrix.md](feasibility-matrix.md) · [pc-handoff-checklist.md](pc-handoff-checklist.md) · [../AGENTS.md](../AGENTS.md)

> **Purpose:** Turnkey, copy-build metric specification for greyboxing **Sector 01: Relay Vault Breakout** in UEFN. Every dimension is stated in **meters (`m`)** and **Unreal centimeters (`uu`, `1 m = 100 uu`)**. Greybox visuals follow locked Direction **`1 · Tactical Ops`** *(Rainbow Six / Battlefield Hardline / SWAT — zero arcade racing tropes, zero circular loops)*.

---

## 1. Coordinate System, Grid Snaps & Locked Color Palette

### UE5 / UEFN Coordinate Convention (Left-Handed, Z-Up)
- **Origin `(0, 0, 0)`:** Floor datum center directly beneath the **Vault Core** (`Z = 0.00 m` finished building floor and street asphalt; exterior sidewalk curbs step up `+0.16 m / 16 uu`).
- **Compass Axis Mapping** *(matches `OverheadCommandCamera` at `Pitch = -90°, Yaw = 0°, Roll = 0°`)*:
  - **`+X` = North** *(top of 90° command frame → **Avenue North**)*
  - **`-X` = South** *(bottom of 90° command frame → **Canal South**)*
  - **`+Y` = East** *(right of 90° command frame → **East Alley Garage** & **one-way getaway direction**)*
  - **`-Y` = West** *(left of 90° command frame → **West Loading Dock**)*
  - **`+Z` = Up**
- **Recommended UEFN Grid Snaps** *(switch viewport snapping from Fortnite Cell `512 uu` to Metric UE Grid)*:
  - Macro room shells, staging bays, road slabs, Safehouse: **`100 uu` (`1.00 m`)** *(or `50 uu` / `0.50 m` for centered wall offsets)*.
  - Interior partitions, doors, cover barriers, curbs, lane paint: **`10 uu` (`0.10 m`)**.
  - Fine alignment (shutter drum trim, camera Z, device volumes): **`1 uu` (`0.01 m`)**.
  - *Fortnite prop cell reference:* 1 standard FN wall/floor tile = **`512 uu × 384 uu` (`5.12 m × 3.84 m`)** — avoid mixing FN cell snapping with metric greybox blocks.

### Locked Tactical Ops Greybox Material Palette
Create **5 base color material instances** (plus 1 darker tarmac derivative) on simple matte materials (`Roughness 0.80–0.92` concrete/asphalt, `0.45–0.65` painted shutters/bays) to avoid dusk specular glare and stay colorblind-safe:

| Material / Role | Hex Color | Placement in Sector 01 | Required Secondary Cue (Colorblind-Safe) |
| :--- | :--- | :--- | :--- |
| **Concrete** | `#525B66` | Relay Building shell, interior partitions, cover barriers, curbs, city occluder blocks, Safehouse structure | Parapet cap contrast (`#334155`), beveled silhouette |
| **Asphalt / Tarmac** *(derived neutral)* | `#2F353E` | `Avenue North`, `Canal South`, merge plaza | `#CBD5E1` dashed lane lines & flat Eastbound chevrons |
| **Amber** | `#D97706` | `West Loading Dock` & `East Alley Garage` roll-up exit shutters, breach/hack terminals, interactive doors, Safehouse tire-stop lip | Horizontal slat ribs + overhead roll-drum housing + `[ E ]` prompt |
| **Steel Ice** | `#7EC8E3` | Vault Core capture ring, `NORTH ENTRY` / `SOUTH PERIMETER` breach curb stripes, Enforcer SUV curb brackets, blocked-intersection edge markers | Text stencils (`NORTH`, `SOUTH`, `ENF`) + hashed curb strip |
| **Burnished Gold** | `#E5A93C` | Rats crew markers, `Safehouse Extraction Garage` portal pillars & flare beacon, final `60 m` approach stencils | Vertical pillars + `EXFIL` stencil + objective marker |
| **Green Bay** | `#34D399` | Painted staging bay pads directly outside West & East Amber shutters (`VehicleTransitionZone`) | Crisp border box + `BAY W` / `BAY E` ground text |

*(Keep HUD chrome parity locked to [ui-style-guide.md](ui-style-guide.md) and [ui-samples.html](ui-samples.html).)*

---

## 2. Sector 01 ASCII Coordinate Map *(Origin `(0,0,0)` = Vault Core Center)*

Not to horizontal scale east of `Y = +27 m`. All values in **meters (`1 m = 100 uu`)**.

```text
                                 +X  NORTH  (Screen Top at Yaw = 0°)
                                       ^
   Y = -30m   -27m     -16m   -6.3m   0m    +6.3m    +16m     +27m         +60m          +375m..+407m..+431m
         |     |        |       |      |      |        |        |            |                 |
   +29m  +-----+========+=======+======+======+========+========+============+========+        |
         | [X] |   AVENUE NORTH (14.0m wide · One-Way Eastbound +Y)  [NorthBranch]    |        |
         |     |   SUV Slot (+16.8, +4.0) [Steel Ice]                Trig (Y=+60..72) |        |
   +15m  +-----+--------+-------+------+------+--------+--------+-----+      |        v        |
         |     |  BAY W | N Curb (4m) [NORTH ENTRY #7EC8E3]  |  BAY E |   (~396m wide city ave,|
   +11m  |     | GREEN  +-------+------+------+------+-------+ GREEN  |   3 blocked cross-sts, |
         |  W  |(#34D399|       |  N Vestibule (3.7m) |      |(#34D399|   R_min = 25m,         |
         |  E  |        |Load.  |                     |Server|        |   NO loops/gantries)   |
         |  S  |[Sedan] |Hall   +---[3m Double Door]--+Room  |[Sedan] |               |        |
    0m   |  T  |  <==[Amber]    |  VAULT CORE (0,0,0) |  [Amber]==>   |               v   +----+----------+
         |     | -21.5m |West   |  Capture Pad r=4.0m |East  | +21.5m |   [32x32m]   [ ] | SAFEHOUSE      |
         |  W  |        |(9.2m) |   (13.0m x 12.0m)   |(9.2m)|        |   Gold Plaza  |  | EXTRACTION     |
         |  A  |        +-------+---[3m Double Door]--+------+        |   (#E5A93C)   |  | GARAGE (Gold)  |
   -11m  |  L  |  11x30m+-------+  S Vestibule (3.7m) +------+11x30m  |   ^           |  | 28m W x 24m D  |
         |  L  |        | S Curb (4m) [SOUTH PERIM. #7EC8E3] |        |   |           +--+ Mouth: 14x4.2m|
   -15m  +-----+--------+-------+------+------+--------+--------+-----+   |   +----------+ (Y=+407..+431m)|
         | [X] |   SUV Slot (-16.8, +4.0) [Steel Ice]                |    |   |          +----------------+
         |     |   CANAL SOUTH (12.0m -> 9.5m · One-Way +Y)  [SouthBranch]+---+
   -27m  +-----+========+=======+======+======+========+========+ Trig (Y=+60..72)
         ^
   Jersey Wall Closure     -Y WEST <------- 0m -------> +Y EAST (Getaway Rollout Direction)
   (NO Westbound / NO Loop)                -X SOUTH
                                                                  Canal South: ~415m industrial corridor
                                                                  (X down to -75m, R_min=16m, 6.2m weaves)
```

> **Relay Building Visual Anchor Check:** Between `Y = -27 m` and `Y = +97 m` (`Canal South`) / `Y = +147 m` (`Avenue North`), **both streets run straight Eastbound (`+Y`)** with zero tunnels, curves, or occluding walls behind the car. Exiting either bay gives an unbroken rear-view sightline back to the Relay Building, raised Amber shutters, and Steel Ice perimeter breach lights for the first **`~100–120 m`** of rollout.

---

## 3. Open-Roof Relay Building *(Primer Arena)*

### Outer Shell, Walls & Open-Roof Framing
| Element | Metric (`m`) | Unreal (`uu`) | Coordinate Bounds / Notes |
| :--- | :--- | :--- | :--- |
| **Outer Shell (N–S Depth, `X`)** | `22.00 m` | `2,200 uu` | `X ∈ [-11.00 m, +11.00 m]` (`[-1,100, +1,100] uu`) |
| **Outer Shell (E–W Width, `Y`)** | `32.00 m` | `3,200 uu` | `Y ∈ [-16.00 m, +16.00 m]` (`[-1,600, +1,600] uu`) |
| **Gross Footprint** | `704.0 m²` | — | Interior usable sum (excl. walls): `631.2 m²` |
| **Exterior Wall Thickness** | `0.50 m` | `50 uu` | `#525B66` concrete; blocks projectiles & casts clean shadows |
| **Interior Partition Thickness** | `0.30 m` | `30 uu` | `#525B66` concrete |
| **Wall Height (Open-Roof Cutaway)** | `3.80 m` | `380 uu` | Slightly under 1 FN tile (`384 uu`); blocks unassisted exterior mantle-out (~`2.4–2.6 m` max) |
| **Cutaway Parapet Cap Trim** | `0.40 m W × 0.25 m H` | `40 × 25 uu` | Dark slate `#334155` cap sitting `Z = 3.80 m..4.05 m` (`380..405 uu`) around all outer walls so top-down view reads as a deliberate tactical cutaway |
| **Roof / Ceiling** | **NONE (Open)** | — | Zero roof slab over playable rooms. Optional `1.20 m × 0.30 m` corner lintel stubs in extreme NE/NW/SE/SW corners only — never over doors or Vault Core |

### Interior Room Dimensions *(All sums exact to `0.00 m`)*
- **N–S check:** `0.50 (N wall) + 3.70 (N vest) + 0.30 (part) + 13.00 (Vault) + 0.30 (part) + 3.70 (S vest) + 0.50 (S wall) = 22.00 m`.
- **E–W check:** `0.50 (W wall) + 9.20 (Loading Hall W) + 0.30 (part) + 12.00 (Vault) + 0.30 (part) + 9.20 (Server Room E) + 0.50 (E wall) = 32.00 m`.

| Room / Zone | Clear Size (`X × Y`) | Size in `uu` | Area | Exact Interior Bounds & Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Vault Core Room** *(Center)* | `13.00 × 12.00 m` | `1,300 × 1,200 uu` | `156.0 m²` | `X ∈ [-6.50, +6.50]`, `Y ∈ [-6.00, +6.00]`. Center **`(0, 0, 0)`** |
| **Vault Core Capture Pad** | `r = 4.00 m` (`d = 8.00 m`) | `r = 400 uu` | `50.3 m²` | `PrimerCaptureObjective` (`capture_area_device`, `Base Time = 8s`). Leaves **`2.50 m` N/S** and **`2.00 m` E/W** perimeter walk margins inside room |
| **North Entry Vestibule** | `3.70 × 12.00 m` | `370 × 1,200 uu` | `44.4 m²` | `X ∈ [+6.80, +10.50]`, `Y ∈ [-6.00, +6.00]`. Enforcer North breach airlock |
| **South Entry Vestibule** | `3.70 × 12.00 m` | `370 × 1,200 uu` | `44.4 m²` | `X ∈ [-10.50, -6.80]`, `Y ∈ [-6.00, +6.00]`. Enforcer South breach airlock |
| **Loading Hall West** | `21.00 × 9.20 m` | `2,100 × 920 uu` | `193.2 m²` | `X ∈ [-10.50, +10.50]`, `Y ∈ [-15.50, -6.30]`. Rats West staging + `RatsNpcSpawners` #1 + West Amber Shutter access |
| **Server Room East** | `21.00 × 9.20 m` | `2,100 × 920 uu` | `193.2 m²` | `X ∈ [-10.50, +10.50]`, `Y ∈ [+6.30, +15.50]`. Rats East staging + `RatsNpcSpawners` #2 + East Amber Shutter access |

### Doorways, Breach Portals & Partition Openings
Sized comfortably for Fortnite native sprint, slide, ADS strafe (`~0.80 m` operator width), and AI/NPC navmesh without snagging:

| Opening Type | Clear Width × Height (`m`) | Unreal (`uu`) | Placement (Center Coord) | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **Primary Enforcer Breach Portals** | `3.60 × 2.80 m` | `360 × 280 uu` | `(X = ±10.75 m, Y = 0.00 m)` | Steel Ice `#7EC8E3` trim + optional `#D97706` breach door leaf |
| **Secondary Flank Breach Doors** | `1.80 × 2.50 m` | `180 × 250 uu` | `(X = ±10.75 m, Y = ±10.90 m)` | 4 side doors (NE/NW/SE/SW) preventing single-funnel spawn camping |
| **Vault Double Breach Doors** | `3.00 × 2.80 m` | `300 × 280 uu` | `(±6.65, 0.00)` & `(0.00, ±6.15)` | 4 symmetrical central doors connecting Vault Core to both Vestibules & flanking halls |
| **Vestibule Cross-Rotation Doors** | `1.80 × 2.50 m` | `180 × 250 uu` | `(±8.65 m, ±6.15 m)` | 4 corner links connecting North/South Vestibules directly to West Hall & East Server Room |
| **Amber Exit Shutters** *(Section 4)* | `5.00 × 3.20 m` | `500 × 320 uu` | `(0.00 m, ±15.75 m)` | Roll-up exit shutters opening straight onto Green Staging Bays |

### Tactical Interior Cover Barriers *(Fortnite Crouch vs. Standing)*
- **Low / Crouch Half-Cover (`#525B66`):** **`1.10 m` H × `0.40 m` T × `1.80–2.80 m` L** (`110 × 40 × 180–280 uu`). Fully shields crouched operators (`~110 cm`), permits standing peek/ADS and tactical mantle-over pushes.
  - *Vault Core:* 4 angled/rect low consoles (`1.10 × 0.40 × 1.80 m`) centered at **`(±4.50 m, ±3.50 m)`** — clears `r = 4.00 m` pad by `>= 1.02 m` and clears room partitions by `>= 1.60 m`.
  - *Loading Hall West / Server Room East:* Low pallet/UPS desks (`1.10 m` H) staggered outside shutter sightlines.
- **High / Standing Full-Cover (`#525B66`):** **`2.10 m` H × `0.60 m` T × `2.20–4.00 m` L** (`210 × 60 × 220–400 uu`). Fully breaks line of sight for standing Fortnite operators (`~190–210 cm`).
  - *Server Room East:* 2 parallel rows of `2.10 m` tall server rack blocks aligned N–S with **`>= 2.00 m` (`200 uu`) aisles** between racks and outer walls.
  - *Loading Hall West:* 4 stacked industrial crate/column blocks (`2.10 m` H) breaking direct sightlines from flank doors straight out the West Amber Shutter.
- **Anti-Mantle-Out Rule:** Keep all low cover (`1.10 m`) and climbable props **`>= 2.00 m` (`200 uu`) away** from exterior `3.80 m` perimeter walls so players cannot step-mantle over the open-roof cutaway.
- **NPC Navmesh Clearance:** Maintain **`>= 1.60 m` (`160 uu`)** clear floor gap around every freestanding cover piece.

### Exterior Enforcer Breach Curbs (`#7EC8E3` Steel Ice Accents)
- **North Entry Sidewalk / Curb:** `X ∈ [+11.00 m, +15.00 m]` (`4.00 m / 400 uu` deep) × `Y ∈ [-16.00 m, +16.00 m]` (`32.00 m / 3,200 uu` wide), curb height **`0.16 m` (`16 uu`)**. Paint `#7EC8E3` breach stripe across `Y ∈ [-4.00 m, +4.00 m]`. Place 2 waist-high concrete staging bollards (`1.10 m H × 0.80 m T × 2.40 m L`) at `(+13.50 m, ±5.00 m)`. Place `EnforcersPrimerTeleporter` (North) at `(+13.20 m, 0.00 m)`.
- **South Perimeter Sidewalk / Curb:** Mirror symmetric at `X ∈ [-15.00 m, -11.00 m]`, `0.16 m` high, `#7EC8E3` stripe across `Y ∈ [-4.00 m, +4.00 m]`, staging bollards at `(-13.50 m, ±5.00 m)`, `EnforcersPrimerTeleporter` (South) at `(-13.20 m, 0.00 m)`.
- Add flush `1:10` curb chamfer ramps (`1.60 m` run for `0.16 m` rise) strictly at bay transitions so vehicles never snag.

---

## 4. Amber Exit Shutters (`#D97706`) & Green Vehicle Staging Bays (`#34D399`)

### Native Fortnite Vehicle Reference Footprints *(Design Envelopes)*
- **Getaway Sedan (Rats, ×2):** `~5.0 m L × 2.2 m W × 1.6 m H` (`500 × 220 × 160 uu`).
- **Interceptor SUV (Enforcers, ×2):** `~5.4 m L × 2.4 m W × 2.0 m H` (`540 × 240 × 200 uu`).

### Amber Roll-Up Exit Shutters (`#D97706`)
| Property | Metric (`m`) | Unreal (`uu`) | Detail |
| :--- | :--- | :--- | :--- |
| **Clear Opening Width × Height** | `5.00 × 3.20 m` | `500 × 320 uu` | Two operators sprint side-by-side effortlessly; reads cleanly from 90° view |
| **Overhead Roll-Drum Housing** | `5.40 W × 0.60 H × 0.60 D` | `540 × 60 × 60 uu` | Sits `Z = 3.20..3.80 m` in `#334155` slate with `#D97706` hazard lip |
| **West Shutter Center** | `(0.00, -15.75, 0.00)` | `(0, -1,575, 0)` | Opens directly West into `West Loading Dock` Green Bay |
| **East Shutter Center** | `(0.00, +15.75, 0.00)` | `(0, +1,575, 0)` | Opens directly East into `East Alley Garage` Green Bay |
| **Open Translation** | `+3.10 m` (`+Z`) | `+310 uu` | Leaves `0.10 m` visible Amber bottom lip so raised state reads immediately |
| **Threshold Step** | `0.00 m` (flush) | `0 uu` | Smooth sprint from Primer interior straight to car near edge (`~4.4 m` from outer shutter face `Y = ±16.00 m`) |

### Flanking Green Vehicle Staging Bays (`#34D399`)
Each bay spans the **full N–S depth of building + breach curbs (`30.00 m`)**, connecting directly out to **`Avenue North`** (`X = +15.00 m`) and **`Canal South`** (`X = -15.00 m`):

- **West Loading Dock Bay:** `Y ∈ [-27.00 m, -16.00 m]` (**`11.00 m / 1,100 uu` wide**) × `X ∈ [-15.00 m, +15.00 m]` (**`30.00 m / 3,000 uu` deep**). Outer West curb wall (`1.00 m` H, `#525B66`) closes `Y = -27.00 m` so cars cannot drift West.
- **East Alley Garage Bay:** `Y ∈ [+16.00 m, +27.00 m]` (**`11.00 m / 1,100 uu` wide**) × `X ∈ [-15.00 m, +15.00 m]` (**`30.00 m / 3,000 uu` deep**). Open Eastbound edge feeds clean corner aprons into both streets.
- **Painted Green Pad (`#34D399`):** Central **`9.00 × 14.00 m` (`900 × 1,400 uu`)** marked pad (`X ∈ [-7.00, +7.00]`) leaving **`8.00 m` (`800 uu`) North & South drive-out aprons** to turn cleanly onto either street (`min sedan turning circle fits comfortably inside 11.0 m bay + 12–14 m street width`).
- **Rat Sedan Spawners (`vehicle_spawner_device` ×2, `Respawn on Destroy = Off`):**
  - West Bay Sedan: `(X = 0.00 m, Y = -21.50 m, Z = 0.00 m)`, `Yaw = 0°` *(nose facing North toward `Avenue North`; broadside gives shortest `~4.4 m` sprint from shutter face to door edge + maximum top-down silhouette)*.
  - East Bay Sedan: `(X = 0.00 m, Y = +21.50 m, Z = 0.00 m)`, `Yaw = 0°`. *(Pull forward onto `Avenue North` or reverse/swing South onto `Canal South`, turning **Eastbound `+Y`** in both cases.)*
- **`VehicleTransitionZone` (`volume_device`):** Covers both Green Bays (`X ∈ [-15.0, +15.0]`, `Y ∈ [-27.0, -16.0]` and `[+16.0, +27.0]`, `Z ∈ [0, 4.0]`).
- **`RatsGetawayTeleporter` *(Standalone Getaway Mode only)*:** Placed beside/behind sedan at `(X = -3.80 m, Y = -21.50 m)` / `(+21.50 m)`.

### Enforcer Interceptor SUV Curb Staging Slots (`#7EC8E3` Steel Ice)
- **North Interceptor Curb Slot:** Along South curb of `Avenue North` (`14.00 m` wide here) centered at **`(X = +16.80 m, Y = +4.00 m, Z = 0.00 m)`**, facing **Eastbound (`Yaw = +90°`)**. Painted `3.20 × 8.00 m` (`320 × 800 uu`) Steel Ice dashed bracket leaves **`10.60 m` clear passing lane** for getaway sedans. Sprint from `NORTH ENTRY` portal (`+11.00, 0.00`): `~7.0 m`.
- **South Interceptor Curb Slot:** Along North curb of `Canal South` (`12.00 m` wide at launch block) centered at **`(X = -16.80 m, Y = +4.00 m, Z = 0.00 m)`**, facing **Eastbound (`Yaw = +90°`)**. Painted `3.20 × 8.00 m` bracket leaves **`8.60 m` clear passing lane**. Sprint from `SOUTH PERIMETER` portal (`-11.00, 0.00`): `~7.0 m`.
- **`EnforcersGetawayTeleporter` *(Standalone Getaway Mode only)*:** `(X = ±13.80 m, Y = +1.00 m)` right on the breach curb behind each SUV.
- **Hard One-Way West Closure (`Y = -30.00 m`):** Solid `1.20 m` H concrete jersey walls + `#D97706 / #525B66` diagonal chevron end-cap block both `Avenue North` and `Canal South` `3.00 m` west of the West Loading Dock bay edge — **physically blocks Westbound escapes and circular loops**.

---

## 5. One-Way Urban Corridors & Safehouse Extraction Garage

> **Hard Identity Constraints:** Strictly **point-to-point linear one-way Eastbound (`+Y`)** corridors converging on one extraction point. **ZERO circular loops, ZERO cross-cut connector roads between corridors, ZERO boost pads, ZERO overhead racing gantries, ZERO lap gates.**

*Straight-line distance from East edge of Relay block (`Y = +27.00 m`) to Safehouse entrance (`Y = +407.00 m`) = **`380.0 m` (`38,000 uu`)** exact (matches `SAFEHOUSE EXFIL · 380M` in [ui-style-guide.md](ui-style-guide.md)).*

### Corridor Summary Comparison
| Spec | Corridor A: **Avenue North** | Corridor B: **Canal South** |
| :--- | :--- | :--- |
| **Tactical Profile** | Wide city arterial · fast sightlines · open flanking | Tighter industrial canal frontage · ambush weaves |
| **Roadway Width** | **`14.00 m`** (`1,400 uu`) + `3.50 m` sidewalks each side | **`12.00 m`** at Relay launch, tapers over `20 m` (`Y=+27..+47m`) to **`9.50 m`** (`950 uu`) + `2.00 m` utility curbs |
| **Centerline Length** *(`Y = +27 m → +407 m`)* | **`396.3 m`** (`~396 m` / `39,600 uu`) | **`415.2 m`** (`~415 m` / `41,500 uu`) |
| **Min Centerline Turn Radius** | **`25.0 m`** (`2,500 uu`) · sweeping curves | **`16.0 m`** (`1,600 uu`, `11.25 m` inner curb) · technical bends |
| **Branch Trigger (`volume_device`)** | `NorthBranchTrigger`: `Y = +60..+72 m`, `X = +15..+29 m` | `SouthBranchTrigger`: `Y = +60..+72 m`, `X = -27..-15 m` |
| **Cross-Streets / Intersections** | **3 blocked cross-street stubs** (`Y = +110, +182, +290 m`, `12 m` W, barricaded `15 m` out) | **Alley notches only** (`1.2 m` concrete canal wall on South outer edge guarding non-drivable storm canal trench) |
| **Ambush Cover / Blockers** | 1 median island (`1.5 × 18 m` at `Y = +217..+235 m`) + 2 staggered utility-van blockers leaving `>= 8.0 m` open drive lanes | Staggered `1.1 m` jersey walls & cargo dumpsters (`Y = +170..+245 m`) forming **`6.2 m` minimum weave gates** |
| **Lane Markings (Grounded Tactical)** | `#CBD5E1` dashed center line (`0.15 m W × 3 m dash / 5 m gap`), solid edge lines, flat white Eastbound chevrons every `40 m`, subtle `#7EC8E3` curb reflectors at blocked cross-streets | Single worn `#CBD5E1` edge lines, yellow/amber `#D97706` hazard paint on canal wall curves and weave barriers, flat Eastbound chevrons every `40 m` |

### Exact Centerline Waypoints *(All Segments Verified)*

**Avenue North (`P0 → P4 = 396.3 m`):**
1. `P0 (+22.0 m, +27.0 m)` → `P1 (+22.0 m, +147.0 m)` — **`120.0 m`** straight boulevard (keeps Relay Building visible behind!).
2. `P1 (+22.0 m, +147.0 m)` → `P2 (+46.0 m, +217.0 m)` — **`74.0 m`** sweep (`ΔX = +24, ΔY = +70`).
3. `P2 (+46.0 m, +217.0 m)` → `P3 (+46.0 m, +327.0 m)` — **`110.0 m`** civic straightaway (median + staggered cover).
4. `P3 (+46.0 m, +327.0 m)` → `P4 (0.0 m, +407.0 m)` — **`92.3 m`** converging sweep (`ΔX = -46, ΔY = +80`; final `60 m` carries Burnished Gold `#E5A93C` ground stencils).

**Canal South (`Q0 → Q5 = 415.2 m`):**
1. `Q0 (-21.0 m, +27.0 m)` → `Q1 (-21.0 m, +97.0 m)` — **`70.0 m`** industrial launch straight (tapers `12 m → 9.5 m`; Relay Building visible behind!).
2. `Q1 (-21.0 m, +97.0 m)` → `Q2 (-75.0 m, +167.0 m)` — **`88.4 m`** switchback South (`ΔX = -54, ΔY = +70`).
3. `Q2 (-75.0 m, +167.0 m)` → `Q3 (-75.0 m, +247.0 m)` — **`80.0 m`** ambush chokepoint straight (`6.2 m` weave gates).
4. `Q3 (-75.0 m, +247.0 m)` → `Q4 (-43.0 m, +322.0 m)` — **`81.5 m`** industrial jog (`ΔX = +32, ΔY = +75`).
5. `Q4 (-43.0 m, +322.0 m)` → `Q5 (0.0 m, +407.0 m)` — **`95.3 m`** final converge (`ΔX = +43, ΔY = +85`; final `60 m` carries `#E5A93C` approach stencils).

> **Corridor Isolation & Pacing Note:** Between `Y = +27 m` and `Y = +360 m`, place tall low-poly `#525B66` neutral city/warehouse block silhouettes across the `~104–121 m` centerline gap separating the two corridors (**no cross-cut streets**). *Tuning sanity check:* Fortnite sedans run ~`20–25 m/s` uncontested; if 2-client playtests show chases ending too fast, lengthen `P1/P3` and `Q1/Q3` modularly during Slice 1 — never add loops or boost pads.

### Safehouse Extraction Garage (`#E5A93C` Burnished Gold)
- **Merge Plaza:** `X ∈ [-16.00 m, +16.00 m]` (`32.0 m`), `Y ∈ [+375.00 m, +407.00 m]` (`32.0 m`). Both roads open cleanly into the plaza with anti-ram perimeter bollards flanking the garage throat.
- **Garage Structure:** `X ∈ [-14.00 m, +14.00 m]` (**`28.0 m / 2,800 uu` W**) × `Y ∈ [+407.00 m, +431.00 m]` (**`24.0 m / 2,400 uu` D**), closed concrete roof at **`Z = 5.00 m` (`500 uu`)**.
- **Open Entry Throat (West-facing):** **`14.00 m W × 4.20 m H`** (`1,400 × 420 uu`, `X ∈ [-7.00 m, +7.00 m]`, `Y = +407.00 m`) — flanked by matte **`#E5A93C` Burnished Gold** vertical pillar strips and subtle upward tactical flare/beacon lighting.
- **`ExtractionZone` (`volume_device`):** `15.0 m × 22.0 m × 4.0 m` (`1,500 × 2,200 × 400 uu`) centered at **`(0.00 m, +418.50 m, +2.00 m)`**.
- **End Stop:** `1.10 m` tire-stop curb (`#D97706` hazard paint) at `Y = +428.00 m` in front of solid back wall (`Y = +431.00 m`).

---

## 6. `OverheadCommandCamera` Placement & True `90°` Framing Math

**Device:** `gameplay_camera_fixed_point_device` (`Add to Players on Start = Off`, `Priority = 20`, matching [greybox-slice-plan.md](greybox-slice-plan.md)).  
**Target Coverage Box:** Full Relay Block (`X ∈ [-27, +29] = 56.0 m` N–S; `Y ∈ [-27, +27] = 54.0 m` E–W) centered at **`(X = +1.00 m, Y = 0.00 m, Z = 0.00 m)`**, plus **HUD breathing margin** (`~12–15%` top/bottom inside 90% TV/console title-safe area → **`D_target ≈ 72 m` N–S**) and visible Eastbound street launch stubs.

### Exact 16:9 Straight-Down Ground Footprint Formula
At `Pitch = -90°`, `Yaw = 0°`, `Roll = 0°` and camera height `H` above `Z = 0.00 m`:
- **Horizontal span (`W`, East–West along `Y`):** $W = 2 H \tan(\text{HFOV}/2)$
- **Vertical span (`D`, North–South along `X` on 16:9):** $D = \frac{9}{16} W = \frac{9}{8} H \tan(\text{HFOV}/2)$

| `HFOV` *(16:9)* | Derived `VFOV` | Camera Height `H` (`m` / `uu`) | Visible Width `W` *(E–W, `Y`)* | Visible Depth `D` *(N–S, `X`)* | N–S Margin Outside Streets (`56 m`) | Recommendation |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **`80°`** | `50.5°` | `65.0 m` (`6,500 uu`) | `109.1 m` | `61.4 m` | `+2.7 m` N / `+2.7 m` S | Slightly tight behind Planning header/footer |
| **`80°`** | `50.5°` | **`76.0 m` (`7,600 uu`)** | **`127.5 m`** | **`71.7 m`** | **`+7.9 m` N / `+7.9 m` S** | **Use if device locks to `80°` HFOV** |
| **`85°`** | `54.5°` | **`70.0 m` (`7,000 uu`)** | **`128.3 m`** | **`72.2 m`** | **`+8.1 m` N / `+8.1 m` S** | Clean balanced option |
| **`90°`** | `58.7°` | **`65.0 m` (`6,500 uu`)** | **`130.0 m`** | **`73.1 m`** | **`+8.6 m` N / `+8.6 m` S** | **Primary spec** *(matches `~65 m` in [greybox-slice-plan.md](greybox-slice-plan.md))* |

- **Exact Transform (Primary `90°` HFOV):** Location = **`(+100 uu, 0 uu, +6,500 uu)`**; Rotation = **`Pitch = -90.0°`, `Yaw = 0.0°`, `Roll = 0.0°`** *(if UE5 Euler gimbal snaps `Yaw/Roll`, use `Pitch = -89.9°` and visually confirm `Avenue North` is at top edge and `East Alley Garage` is at right edge)*.
- **Parallax Check:** At `H = 65 m` (`90°` HFOV), the `3.80 m` outer walls at `r = 16 m` E–W shift only `0.94 m` radially (`0.80 m` at `H = 76 m`) — doorway openings, Vault Core pad, Amber shutters, and parked sedans stay cleanly legible.
- **Line-of-Sight Clearance:** Keep sky volume, tall streetlamps, cranes, or collision roofs strictly **absent** inside `X ∈ [-36, +38 m], Y ∈ [-65, +65 m], Z ∈ [4.1, 76.0 m]`. Verify 16:10 / 4:3 devices keep `D >= 73 m` (Hor+ scales taller vertically).
- **Live Simulation:** Switching into `OverheadCommandCamera` must **never** pause multiplayer, apply slow-mo, or split simulation state ([feasibility-matrix.md](feasibility-matrix.md)).

---

## 7. Quick UEFN Greybox Build Order *(5 Steps)* & Memory Discipline

1. **Project, Grid & Palette Setup** — Create a brand-new **Blank** UEFN project at `C:\Games\Target Acquisition\` *(never touch `C:\Target Acquisition`)*. Switch viewport snap to **Metric (`100 uu = 1 m`)**, apply `Island Settings` from [greybox-slice-plan.md](greybox-slice-plan.md) (`Max Players = 12`, `Teams = 2`, `Allow Building = None`, `Environment Damage = Off`, `Total Rounds = 4`, `Join in Progress = Spawn on Next Round`), and author the 5 base greybox material instances (+ tarmac).
2. **Block Out Relay Building, Amber Shutters & Green Bays** — Lay `Z = 0` slab, raise the `22 × 32 m` open-roof concrete shell (`3.80 m` H + `0.40 m` parapet cap), carve partitions/doors (`3.6 m` / `3.0 m` / `1.8 m`), place `1.10 m` crouch & `2.10 m` standing cover (`>= 2.0 m` from outer walls), install `5.0 × 3.2 m` `#D97706` shutters, flank with `11 × 30 m` `#34D399` staging bays, add `4.0 m` North/South `#7EC8E3` breach curbs, and seal `Y = -30 m` West closure wall.
3. **Extrude One-Way Corridors & Safehouse Garage** — Build modular road slabs along the exact waypoints for **Avenue North** (`~396 m`, `14.0 m` W) and **Canal South** (`~415 m`, `9.5 m` W + canal wall + `6.2 m` weave blockers) converging onto the `32 × 32 m` plaza and `28 × 24 m` Gold **Safehouse Extraction Garage** (`Y = +407..+431 m`). Add neutral `#525B66` block occluders between corridors and flat Eastbound chevrons (zero loops, zero boost pads, zero racing gantries).
4. **Place UEFN Devices & `OverheadCommandCamera`** — Drop `capture_area_device` (`r = 4 m`) at `(0,0,0)`, 4 `vehicle_spawner_device`s (2 Rat sedans in Green bays, 2 Enforcer SUVs in North/South curb slots), `VehicleTransitionZone`, `NorthBranchTrigger`/`SouthBranchTrigger` (`Y = +60..+72 m`), `ExtractionZone` (`Y = +407.5..+429.5 m`), NPC spawners, teleporters, score/round devices, and `OverheadCommandCamera` (`Pitch = -90°`, `Z = 65 m` at `90°` HFOV or `76 m` at `80°` HFOV). Wire every `@editable` slot per [greybox-slice-plan.md](greybox-slice-plan.md).
5. **Drive Check, Framing Check & Memory Gate** — Solo-drive from both West/East bays down both corridors (confirm unobstructed rear-view of Relay Building for ~100 m, smooth curb transitions, and zero West/loop escapes), inspect 90° camera framing against the 90% title-safe UI overlay ([ui-style-guide.md](ui-style-guide.md)), run **Launch Memory Calculation**, and record findings in [usage-receipts.md](usage-receipts.md) before proceeding to Gate A 2-client playtesting.

### Memory Discipline Reminder (`< 35,000` Greybox Target)
- Epic enforces a hard **`100,000`-unit** island memory limit for publishing. Target **`< 35,000` units** across all of Sector 01 during greybox — reserving `65,000+` units for Slice 2 art pass, lighting, props, audio, and future sectors.
- Build strictly from a **minimal instanced primitive kit** (`1` wall box, `1` floor slab, `1` road slab, `1` jersey barrier, `1` cover block, `1` shutter leaf) sharing the 5+1 matte material instances; avoid heavy prebuilt Fortnite city galleries, unique per-block meshes, overlapping decals, or high-res textures during Milestone 2.
