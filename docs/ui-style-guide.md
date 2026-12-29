# UI Style Guide — Target Acquisition (Fortnite Edition)

**Owner Track:** UX & QA (Hudson + Glitch)  
**Interactive Sample Board:** Open [ui-samples.html](ui-samples.html) in a browser to review all 5 surfaces live before locking final UMG assets.

---

## 1. One Coherent UI Language Across All 5 Surfaces
Every screen shares the same dark tactical glass panel hierarchy, crisp semantic borders, uppercase condensed micro-headers, tabular numeric timers/scores, and color-coded accent bars:

1. **Planning Board** (`ui_input_mode.All`): Pre-round faction picker, squad selector (`Alpha`/`Bravo`/`Charlie`), route recon toggle (`North Express` / `South Industrial`), and `READY` lock-in.
2. **Primer Gameplay HUD** (`ui_input_mode.None`): Compact perimeter-anchored HUD — top phase/timer/score strip, objective progress bar, squad status pills (human vs. AI-fill), amber interactable callout, and command-view keybind hint.
3. **Overhead Command View** (`ui_input_mode.All`): Live top-down camera framing the greybox arena with `LIVE SIM — NO PAUSE` badge and discrete tactical command buttons (no fake 3D click-drag promises).
4. **Linear Getaway HUD** (`ui_input_mode.None`): Point-to-point linear corridor bar (`Stage → Split [North/South] → Rejoin → Extract`, zero laps), vehicle health/speed readout placeholder, and asymmetric Enforcers Intercept vs. Rats Extract objective text.
5. **Results Screen** (`ui_input_mode.None`): Winner banner, Primer & Getaway breakdown, active route summary, Enforcers vs. Rats final score cards, and next-round reset countdown.

---

## 2. Shared Color Palette (Verse `MakeColorFromHex` + Greybox Parity)

| Token | Hex | Verse Helper (`ta_theme`) | Usage |
| :--- | :--- | :--- | :--- |
| **Neutral Panel** | `#111827` | `ta_theme.NeutralPanel()` | Primary HUD & modal background (high contrast, translucent alpha where supported) |
| **Neutral Surface** | `#1F2937` | `ta_theme.NeutralSurface()` | Cards, secondary slots, greybox walls (`#6B7280` in world) |
| **Amber Interactive** | `#F59E0B` | `ta_theme.AmberInteractive()` | Interactive buttons, doors/terminals, recon switches |
| **Cyan Objective** | `#06B6D4` | `ta_theme.CyanObjective()` | Enforcers faction accent, active defense objective, timers |
| **Gold Objective** | `#FACC15` | `ta_theme.GoldObjective()` | Rats faction accent, primary target core, Extraction beacon |
| **Green Transition** | `#22C55E` | `ta_theme.GreenTransition()` | Vehicle staging zone, Ready confirmation, online/live indicator |
| **Text Primary** | `#F9FAFB` | `ta_theme.TextPrimary()` | Primary labels, scores, timers |
| **Text Muted** | `#9CA3AF` | `ta_theme.TextMuted()` | Secondary metadata, keybind hints, AI-fill tags |

---

## 3. Accessibility & Cross-Platform Rules
- **Color + Shape + Text:** Never rely on color alone to distinguish factions, objectives, or branches. Always pair accents with explicit labels (`ENFORCERS`, `RATS`, `NORTH EXPRESS`, `SOUTH INDUSTRIAL`, `AI FILL`).
- **Safe Zones:** Keep perimeter HUD elements inside the 90% TV/console title-safe margin so console overscan and mobile touch controls never clip text.
- **Minimum Readability:** Avoid tiny captions; target `>= 12px` equivalent in HTML samples and comfortable UEFN font sizes for 10-foot console viewing and phone screens.
- **Non-blocking Gameplay HUD:** Use `ui_input_mode.None` during active combat and driving; switch to `ui_input_mode.All` strictly inside Planning Board and Overhead Command overlays, and guarantee removal on phase end, elimination edge cases, and round reset.
- **Hardware Scaling:** Avoid heavy per-frame canvas rebuilds in Verse; create each player's HUD once in `EnsureHud(...)` and update only changed `text_block` values via `SetText(...)`.

---

## 4. Slice 1 → Production UI Upgrade Path
- **Slice 1 (Current Scaffold):** Pure Verse `player_ui` (`canvas`, `stack_box`, `overlay`, `color_block`, `text_block`, `button_loud`) — zero binary asset dependencies, fast iteration on PC.
- **Slice 2 (After Playtest Approval):** Swap visual shells for authored UMG Widget Blueprints + Viewmodel bindings (e.g., Custom Squad View) while keeping the **exact same** `match_snapshot` and `player_match_state` data contracts in `verse/ta_types.verse`.
