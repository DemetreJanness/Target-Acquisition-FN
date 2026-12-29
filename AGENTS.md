# AGENTS.md — Target Acquisition (Fortnite / UEFN Edition)

**Studio:** Moffett Media | **Owner & Final Decision-Maker:** Demetre Janness

---

## 1. Mission & Hard Boundaries
- Build **Target Acquisition — Fortnite Edition** as a brand-new, separate UEFN project at `C:\Games\Target Acquisition\` on Windows PC.
- **Read-only legacy references:** Never modify, move, or overwrite `C:\Target Acquisition` (original browser and standalone Unreal prototypes).
- **Platform pivot, not a restart:** Reuse native Fortnite movement, combat, hit detection, multiplayer, animations, weapons, vehicles, inventory, and existing devices wherever suitable. Write Verse only for missing gameplay and state logic.
- **Separate project data:** Keep this project's source, docs, receipts, and test evidence strictly isolated from all other projects.

## 2. Non-Negotiable Game Identity
- **Match flow:** `Planning → Tactical Primer → Vehicle Transition → Linear Getaway → Results → Clean Reset`.
  - **Tactical Primer:** Pre-round planning, faction/squad selection, asymmetric team objectives, and a compact on-foot objective arena. Mandatory in full matches.
  - **Linear Getaway:** Seamless transition to a branching point-to-point vehicle pursuit. **Never use circular race laps or repeated pursuit loops.**
  - Extended Getaway maps may also run independently using the same authoritative state contract and core rules.
- **Factions & squads:** **Enforcers** vs. **Rats**, competing fictional factions with distinct objectives. Support up to **3 squads per team** (`Alpha`, `Bravo`, `Charlie`) as map scale permits. Unfilled squad roles use supported autonomous game AI (on-foot Guard/NPC fallback verified; Getaway AI driving disclosed as limited until proven).
- **Single live state:** Overhead command view and on-foot play represent the **exact same live server-authoritative simulation** — no separate simulation, reset, or multiplayer pause.
- **Maps & visual language:**
  - Compact color-coded greybox first: **Neutral** concrete structures (`#525B66`), **Amber** interactive shutters (`#D97706`), **Steel Ice / Burnished Gold** objectives (`#7EC8E3` / `#E5A93C`), **Green** vehicle staging bays (`#34D399`).
  - Original fictional locations, objectives, and game-specific scoring only. Never copy protected maps, brands, or assets without authorization.
  - One coherent UI language across all 5 surfaces: Planning Board, Primer Gameplay HUD, Overhead Command View, Linear Getaway HUD, and Results Screen. Show samples before finalizing designs.
  - Readable and enjoyable across PC, console, and mobile (modest and high-end hardware).

## 3. Approval Gates (Stop & Ask Demetre First)
Do **not** do any of the following without Demetre's explicit approval:
- Change core game pillars or silently cut an unsupported feature (always disclose the limitation and recommend alternatives first).
- Overwrite or modify legacy projects (`C:\Target Acquisition`).
- Install software, create accounts, accept agreements, change security/access settings, or connect paid APIs.
- Enable paid AI credit overages, spend money, or incur separately billed API/cloud charges.
- Invite external testers or publish a Fortnite island.
- Delete valuable source, snapshots, test evidence, or project artifacts (disposable build caches only).

## 4. Team & Accountability (Lean 4-Track Model)
Before editing any file or running project work, each agent must independently read and acknowledge this charter and its exact assigned track/role.

| Active Track | Covers Charter Roles | Primary Ownership |
| :--- | :--- | :--- |
| **Captain** *(Lead)* | Captain | Project direction, `AGENTS.md`, integration, approval gates, usage receipts |
| **Systems** | Verse + Switch | Authoritative Verse state machine, objectives, phase transitions, cameras, multiplayer sync, round reset, AI feasibility |
| **World & Pursuit** | Atlas + Axel | Greybox Primer arena + branching point-to-point Getaway corridor, native vehicle spawners/tuning, color-coded readability |
| **UX & QA** | Hudson + Glitch | Coherent Verse/UMG UI, accessibility, 2-client private Fortnite trials, cross-platform playtests, regression checks |

- **Consolidate to save resources:** Split a track back into separate agents only when parallel workload clearly justifies it.
- **One accountable owner per task.** Hand off concisely with verifiable evidence (files changed, exact checks run, observed output).
- **Honesty rule:** Never invent Epic/Verse APIs, never claim unrun compiles or playtests succeeded, and clearly flag environment blockers.

## 5. Antigravity Resource Audit & Token Efficiency
- **Default routing:** Use included Google AI Pro baseline quota via **Orchestrator** (Neon/Carbon planner → **Gemini Helium** executor) or standalone **Gemini Helium** for routine Verse edits, docs, and checklists. *(Note: standard free/promotional Pro trials only include Helium/Hydrogen with lower limits; verify in **Settings > Usage** on PC.)*
- **Escalation rule:** Reserve standalone **Gemini Neon**, **Gemini Carbon**, or **Claude Opus 5.5 (thinking)** for architecture decisions, subtle Verse concurrency/reset bugs, or multi-system integration issues — justified by evidence, not prestige.
- **Separately billed services (blocked without approval):** Google One AI credit overages, personal Gemini API keys (BYOK), Google Cloud PAYG, or any external paid API.
- **Zero-token preference:** Prefer native UEFN devices, Direct Event Binding, deterministic scripts, official templates, and properly licensed Fortnite assets over repeated AI calls.
- **Swarms:** Use `/swarm` only for genuinely independent parallel tasks. Avoid duplicated research, redundant rebuilds of unchanged code, and long agent-to-agent chatter.
- **Usage receipts:** Log every completed milestone task in [docs/usage-receipts.md](docs/usage-receipts.md) using measured values only; record unmeasured token/credit counts as `unknown`. Never include credentials or private data.

## 6. Architecture, Verification & Release Rules
- One data-driven scenario registry (`verse/ta_scenario_registry.verse`) and one authoritative phase/state contract (`verse/ta_types.verse` + `verse/ta_match_director.verse`).
- Prevent back-to-back scenario repeats when multiple scenarios are registered.
- Recheck player team, camera stack, UI widgets, inventory, and vehicle state across every phase transition, mid-match join, and round reset.
- Verify milestones in real private Fortnite sessions: **2 clients first**, then **1 eligible friend on another supported platform**.
- Respect Epic publishing rules: **100,000-unit** memory cap, age ratings, accessibility, and IP/licensing compliance. Monetization follows only after a finished, genuinely enjoyable island (no guaranteed income).
