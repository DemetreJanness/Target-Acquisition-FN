# UI Style Guide — Target Acquisition (Fortnite Edition)

**Owner Track:** UX & QA (Hudson + Glitch)  
**Interactive Sample Board:** Open [ui-samples.html](ui-samples.html) in a browser to compare **3 clutter-free Fortnite-native directions** before locking final Verse/UMG layouts.

> **Status:** Direction **pending Demetre's selection**. The initial dark boxed-dashboard look (carried over from the legacy prototype) was retired. Once you pick Style A, B, or C (or a mix), `verse/ta_ui_controller.verse` will be restyled to match.

---

## 1. Three Candidate Visual Directions

| Direction | Feel & Shape Language | When It Fits Best | UEFN Implementation Path |
| :--- | :--- | :--- | :--- |
| **A · Fortnite Arcade** | Slanted pills (`-skew-x-7` style), punchy condensed uppercase type, electric cyan vs. vivid gold-orange accents, dark frosted glass with bright edge lines | Classic Fortnite energy — loud, fast to read in combat, unmistakable team contrast | UMG skewed Material/Border shells + Verse data bindings (`ta_types.verse`) |
| **B · Clean Heist** | Unskewed razor-sharp geometric frosted light/charcoal pills, crisp negative space, hairline progress tracks, color pops strictly for active status | Sleek modern thriller vibe without military-dashboard clutter | UMG sharp rounded-4px widgets + clean light/dark contrast |
| **C · Ultra-Minimal** | Translucent bare numerals, world-space diamond waypoint, slim single-row floating strips leaving ~90% of the screen completely open | Maximum visibility during driving and gunfights; lean heavily on Fortnite's native HUD | Minimal Verse `player_ui` strips + native Fortnite beacons/map indicators |

---

## 2. Shared Design Rules (Applies to Every Direction)
- **Zero modal clutter:** No stacked form cards or explanatory paragraphs inside the game viewport — use short 1–3 word labels and icons.
- **Full-bleed world first:**
  1. **Planning:** Full-bleed split staging screen (tap left/right faction banners directly + slim bottom `A/B/C · NORTH/SOUTH · READY` dock).
  2. **Primer HUD:** Razor-slim top score/timer strip + floating world-space objective diamond + compact inline squad dots (`You · P2 · AI`).
  3. **Overhead Command:** Edge-to-edge live aerial camera with `● LIVE` pill and slim 4-button ping dock (`OBJ`, `VEHICLES`, `NORTH`, `SOUTH`, `EXIT`).
  4. **Linear Getaway HUD:** Single-line left-to-right progress bar with moving Enforcer/Rat pips (no laps) + compact speed/HP pill.
  5. **Results:** Full-bleed victory/defeat splash, two clean score pillars, and slim `NEXT` countdown pill.
- **Greybox Color Parity (Constant Across Styles):**

| Element | Hex | Verse Helper (`ta_theme`) |
| :--- | :--- | :--- |
| Neutral Panel / Surface | `#111827` / `#1F2937` | `ta_theme.NeutralPanel()` / `NeutralSurface()` |
| Amber Interactables | `#F59E0B` | `ta_theme.AmberInteractive()` |
| Cyan Objective / Enforcers | `#06B6D4` | `ta_theme.CyanObjective()` |
| Gold Objective / Rats | `#FACC15` | `ta_theme.GoldObjective()` |
| Green Vehicle Zone | `#22C55E` | `ta_theme.GreenTransition()` |
| Text Primary / Muted | `#F9FAFB` / `#9CA3AF` | `ta_theme.TextPrimary()` / `TextMuted()` |

---

## 3. Accessibility & Cross-Platform Rules
- Always pair color with explicit short labels (`ENF`, `RAT`, `NORTH`, `SOUTH`, `AI`).
- Keep floating perimeter pills inside the 90% TV/console title-safe margin so console overscan and mobile touch controls never clip text.
- Use `ui_input_mode.None` during combat and driving; switch to `ui_input_mode.All` strictly for Planning and Overhead Command button docks.
- Keep `match_snapshot` and `player_match_state` in [../verse/ta_types.verse](../verse/ta_types.verse) unchanged when swapping from Slice 1 Verse `player_ui` to Slice 2 UMG Widget Blueprints.
