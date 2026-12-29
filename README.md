# Target Acquisition — Fortnite Edition

**Studio:** Moffett Media | **Owner:** Demetre Janness | **Repo:** https://github.com/DemetreJanness/Target-Acquisition-FN

Brand-new UEFN / Verse foundation scaffold for **Target Acquisition — Fortnite Edition**. This is a platform pivot using Fortnite's native combat, movement, weapons, vehicles, multiplayer, and devices — keeping legacy prototypes at `C:\Target Acquisition` strictly **read-only**.

> **Status:** Foundation scaffold authored in a remote Linux environment. **UEFN Verse compilation and Fortnite private playtests have NOT yet been run** — follow [docs/pc-handoff-checklist.md](docs/pc-handoff-checklist.md) on Windows PC to compile, run the 2-client camera proof, and launch the greybox slice.

## Project Layout

| Path | Purpose |
| :--- | :--- |
| [AGENTS.md](AGENTS.md) | Project charter, game identity, approval gates, 4-track team, and model-routing rules |
| [docs/feasibility-matrix.md](docs/feasibility-matrix.md) | Verified UEFN/Verse feasibility matrix, 2-client FP↔Vehicle proof protocol, and PC browser-prototype checklist |
| [docs/greybox-slice-plan.md](docs/greybox-slice-plan.md) | Milestone 2 ~10-minute greybox map layout, device wiring table, Island Settings, and playtest script |
| [docs/sector-01-build-blueprint.md](docs/sector-01-build-blueprint.md) | Exact UEFN dimensions, cover heights, bay clearances, one-way pursuit corridors, and `-90°` camera math for Sector 01 |
| [docs/loadouts-and-devices.md](docs/loadouts-and-devices.md) | Verified native UEFN loadout, vehicle, Amber shutter, beacon, and anti-clutter HUD device guide |
| [docs/ui-style-guide.md](docs/ui-style-guide.md) | Locked `1 · Tactical Ops` UI spec across all 5 surfaces (`MakeColorFromHex` palette, accessibility, UMG path) |
| [docs/ui-samples.html](docs/ui-samples.html) | Interactive standalone UI sample board (Planning, Primer HUD, Overhead Command, Getaway HUD, Results) |
| [docs/pc-handoff-checklist.md](docs/pc-handoff-checklist.md) | Step-by-step Windows PC UEFN import, Verse build, and private playtest guide |
| [docs/usage-receipts.md](docs/usage-receipts.md) | Lightweight task, model, verification, and usage receipt log |
| [verse/ta_types.verse](verse/ta_types.verse) | Authoritative enums, theme helpers, scenario config, player/match state contracts |
| [verse/ta_scenario_registry.verse](verse/ta_scenario_registry.verse) | Data-driven scenario registry with back-to-back repeat prevention |
| [verse/ta_camera_controller.verse](verse/ta_camera_controller.verse) | Per-player camera stack controller (Stock 3P, FP proof, live Overhead Command) |
| [verse/ta_ui_controller.verse](verse/ta_ui_controller.verse) | Coherent Verse `player_ui` manager across HUD, Planning, Command, and Results |
| [verse/ta_match_director.verse](verse/ta_match_director.verse) | Single authoritative phase machine (`Planning → Primer → VehicleTransition → LinearGetaway → Results`) |
| [verse/ta_camera_proof_device.verse](verse/ta_camera_proof_device.verse) | Isolated 2-client First-Person ↔ Vehicle proof test harness (Milestone 1B) |

## Quick Start When Back on PC
1. Open [docs/pc-handoff-checklist.md](docs/pc-handoff-checklist.md).
2. Create a fresh **Blank** UEFN project at `C:\Games\Target Acquisition\` (keep `C:\Target Acquisition` untouched).
3. Copy `AGENTS.md`, `docs/`, and `verse/*.verse` into the new project, compile Verse, and run the isolated 2-client camera proof before wiring the Milestone 2 greybox slice.
