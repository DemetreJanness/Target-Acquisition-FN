# UI Style Guide — Target Acquisition (Fortnite Edition)

**Owner Track:** UX & QA (Hudson + Glitch)  
**Interactive Sample Board:** Open [ui-samples.html](ui-samples.html) in a browser to compare **3 grown-up AAA tactical directions** over dusk UE5-style camera plates before locking final Verse/UMG layouts.

> **Status:** Direction **pending Demetre's selection**. Both the legacy boxed-dashboard look and the bright cartoon-arcade draft were retired. Once you pick Direction 1, 2, or 3 (or a blend), `verse/ta_ui_controller.verse` will be finalized to match.

---

## 1. Target Tone & Three Candidate Directions

Designed for players who enjoy **Rainbow Six Siege, Battlefield Hardline, Call of Duty, and SWAT** — serious, restrained, grown-up tactical craft (not adult themes, not bright cartoon arcade, not an arcade race game).

| Direction | Feel & Shape Language | When It Fits Best | UEFN Implementation Path |
| :--- | :--- | :--- | :--- |
| **1 · Tactical Ops** *(Rainbow Six / SWAT)* | Matte obsidian glass (`rgba(10,14,20,0.86)`), `1px` slate hairlines, crisp L-bracket corner ticks, tabular monospace numerals, Steel Ice vs. Burnished Gold accents | Crisp CQB planning & clear status legibility inside dim industrial interiors | UMG bordered cards + corner-tick textures + Verse `ta_types.verse` bindings |
| **2 · Field Command** *(Battlefield / Hardline)* | Translucent dark smoke (`rgba(14,19,27,0.84)`), `3px` left faction accent rules, bold uppercase tactical headers, ruler-tick degree compass | High-contrast readability across both interior gunfights and dusk urban pursuits | UMG left-accent bars + compass ruler widget + Verse data bindings |
| **3 · Minimal Spec-Ops** *(Modern CoD / Cinema)* | Borderless floating alabaster typography (`#F1F5F9`) with crisp dark drop shadows, hairline `1px` tracks, ~92% unobstructed world view | Maximum immersion and screen clarity during driving and breaches | Lightweight Verse `player_ui` strips + native Fortnite beacons/map markers |

---

## 2. Five-Screen Tactical Contract (Applies to Every Direction)

1. **Pre-Op Planning (`1 · Planning`):**
   - Full-bleed **90° overhead site plate** of the Relay building, flanking Green car bays, and North/South streets.
   - **Asymmetric choices** (zero contradiction): Enforcers pick Squad (`ALPHA`/`BRAVO`/`CHARLIE`) + **Perimeter Entry** (`NORTH ENTRY` / `SOUTH PERIMETER`); Rats pick Squad + **Stashed Car Bay** (`WEST LOADING DOCK` / `EAST ALLEY GARAGE`).
2. **Tactical Primer HUD (`2 · Primer`):**
   - Inside-vs-perimeter state indicator (`PRIMER · INSIDE` vs. `PRIMER · PERIMETER`), top **Compass Bearing Strip** (`NW · 330 · N · 015 · NE`), slim score/timer strip, clickable/world-space `VAULT CORE · 24M` reticle, vertical-pip squad bar (`YOU · P2 · AI`), and bottom-right `[ E ] OPEN AMBER SHUTTER` + `[ TAB ] 90° TOP-DOWN`.
3. **90° Top-Down Command (`3 · Top-Down`):**
   - Edge-to-edge **true 90° straight-down live view** (`● LIVE · NO PAUSE`) showing open-roof rooms, exterior parked getaway sedans, and perimeter interceptors.
   - Discrete **faction-specific** command orders (`BREACH NORTH`, `SEAL WEST BAY`, `CUT AVE NORTH`, `CUT CANAL SOUTH` vs. `CRACK VAULT`, `BLOW SHUTTER`, `BOARD STASHED CAR`, `BREAK AVE NORTH`).
4. **True Getaway HUD (`4 · Getaway`):**
   - **Stage 1 (`EXIT → CAR`):** Ground-level exit through the raised Amber shutter straight to the idling vehicle in the Green bay (`[ E ] BOARD VEHICLE`).
   - **Stage 2 (`URBAN PURSUIT`):** Dusk street chase with the original Relay Building receding behind; **Compass Bearing Strip** with directional objective distance (`SAFEHOUSE EXFIL · 380M` / `SUSPECT VEHICLE · 65M`) + quiet bottom-right **4-seat Crew Pips & Chassis Integrity Bar** (pure pursuit HUD — no race-track chrome, speedometer, or laps).
5. **After-Action Debrief (`5 · Results`):**
   - Editorial headline (`EXTRACTION COMPLETE` / `SUSPECTS CONTAINED`), clean Primer + Pursuit score pillars, corridor summary (`AVENUE NORTH · NO LAPS`), and quiet `NEXT SECTOR` timer bar.

---

## 3. Grown-Up Tactical Palette (`ta_theme` Parity)

| Element | Hex | Verse Helper (`ta_theme`) |
| :--- | :--- | :--- |
| Obsidian Panel / Surface | `#0B0E14` / `#161B22` | `ta_theme.NeutralPanel()` / `NeutralSurface()` |
| Neutral Concrete | `#525B66` | `ta_theme.NeutralGreybox()` |
| Amber Interactive Shutters | `#D97706` | `ta_theme.AmberInteractive()` |
| Steel Ice (Objective / Enforcers) | `#7EC8E3` | `ta_theme.CyanObjective()` / `EnforcerAccent()` |
| Burnished Gold (Exfil / Rats) | `#E5A93C` | `ta_theme.GoldObjective()` / `RatAccent()` |
| Green Vehicle Staging Bays | `#34D399` | `ta_theme.GreenTransition()` |
| Alabaster Primary / Slate Muted | `#F1F5F9` / `#94A3B8` | `ta_theme.TextPrimary()` / `TextMuted()` |

---

## 4. Accessibility & Cross-Platform Rules
- Always pair color with explicit short labels (`ENF`, `RAT`, `AVENUE NORTH`, `CANAL SOUTH`, `AI`) and tabular numerals (`>= 12px`).
- Keep floating perimeter panels inside the 90% TV/console title-safe margin so console overscan and mobile touch controls never clip text.
- Use `ui_input_mode.None` during combat and driving; switch to `ui_input_mode.All` strictly for Planning and Top-Down Command button docks.
- Keep `match_snapshot` and `player_match_state` in [../verse/ta_types.verse](../verse/ta_types.verse) unchanged when swapping from Slice 1 Verse `player_ui` to Slice 2 UMG Widget Blueprints.
