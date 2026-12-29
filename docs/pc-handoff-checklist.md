# Windows PC Handoff Checklist (UEFN Bring-Up)

Use this checklist when you are back at your Windows PC with **UEFN** and **Fortnite** installed.

> **Important:** Leave `C:\Target Acquisition` completely untouched as a read-only reference.

---

## Step 1 — Launch UEFN & Create the Separate Project
1. Since you already have **Unreal Engine (latest)** and **Fortnite** installed, open **Epic Games Launcher** and confirm **Unreal Editor for Fortnite (UEFN)** is installed and launched (separate free Epic Launcher entry from standard UE5).
2. Choose **Project Templates → Blank** (clean island, no competing template logic).
3. Save the new project in the separate folder **`C:\Games\Target Acquisition\`** (never inside `C:\Target Acquisition`).
4. Optional but recommended: open `C:\Target Acquisition` read-only in a second window to fill out the **Browser Prototype Inspection Checklist** in [feasibility-matrix.md](feasibility-matrix.md).

## Step 2 — Bring In This Foundation Repo
1. Clone the repo into a staging folder (or pull directly after creating the UEFN project) using:
   ```powershell
   git clone -b foundation-scaffold https://github.com/DemetreJanness/Target-Acquisition-FN.git "C:\Games\Target Acquisition\Target-Acquisition-FN"
   ```
   *(Switch to `main` after PR #1 is merged.)* Place `AGENTS.md` and `docs/` at `C:\Games\Target Acquisition\` and copy the six `ta_*.verse` files from `verse/` into the confirmed UEFN 44.10 `.lore` project Verse source folder: `C:\Games\Target Acquisition\TargetAcquisitionFN\Content\` (keep `C:\Target Acquisition` untouched).
2. *(Recommended to avoid manual copy-pasting)* Open a **local** Antigravity workspace/project pointed at `C:\Games\Target Acquisition\` — the local agent discovers `AGENTS.md`, can edit files and run Windows commands/git directly, and can read UEFN logs directly. UEFN 44.10 also exposes a built-in local Unreal MCP server at `http://localhost:8000/mcp` if you choose to add it under **Plugins → MCP Servers**.

## Step 3 — Compile Verse & Fix Any Version-Specific Minor Diagnostics
1. In UEFN top menu: **Verse → Build Verse Code**.
2. Review any compiler notes (for example, if your installed UEFN release tweaks a widget constructor property name or optional specifier).
3. Confirm **0 errors** before placing devices. *(Remember: these files were written in a remote Linux VM with no Verse compiler available, so Step 3 is the first true compile check.)*

## Step 4 — Run Milestone 1B (Isolated 2-Client Camera Proof)
1. Place the devices listed in [feasibility-matrix.md#2-milestone-1b--2-client-first-person--vehicle-proof-test-protocol](feasibility-matrix.md).
2. Drag `ta_camera_proof_device` into the level and assign its `@editable` references in the Details panel.
3. Launch a UEFN session with **2 clients** and run tests `CAM-01` through `CAM-06`.
4. Record Pass/Fail directly inside `docs/feasibility-matrix.md`. Leave `EnableFirstPersonProof := false` on `ta_match_director` unless all 6 tests pass cleanly.

## Step 5 — Greybox Slice & Private Playtest (Milestone 2)
1. Block out the color-coded Tactical Ops greybox island from [greybox-slice-plan.md](greybox-slice-plan.md) (`Concrete #525B66`, `Amber #D97706`, `Steel Ice #7EC8E3`, `Burnished Gold #E5A93C`, `Green Bay #34D399`) with the physical building-to-car breakout and **no circular race loops**.
2. Configure **Island Settings** exactly as listed in [greybox-slice-plan.md#4-recommended-island-settings-slice-1](greybox-slice-plan.md).
3. Place `ta_match_director` in the level and wire every `@editable` slot using the table in `docs/greybox-slice-plan.md`.
4. Run **Gate A (2-client private Fortnite session across 2 consecutive rounds)** and check off every box.
5. Check **Project → Launch Memory Calculation** to confirm you are well under Epic's **100,000-unit** cap.
6. Only after Gate A passes and you approve, invite 1 eligible cross-platform friend for **Gate B**.

## Step 6 — Log Usage & Evidence
Update [usage-receipts.md](usage-receipts.md) with actual compile results, playtest outcomes, elapsed time, and your Antigravity `Settings > Usage` delta if measured.
