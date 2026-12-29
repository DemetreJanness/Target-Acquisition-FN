# Target Acquisition — Fortnite Edition
# File: ta_ui_controller.verse
# Track: UX & QA (Hudson + Glitch) / Systems
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.
#
# Uses one coherent Verse player_ui language across HUD, Planning Board,
# Overhead Command Panel (discrete tactical buttons — no fake 3D raycast claims),
# Linear Getaway HUD, and Results Screen.

using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

ta_ui_controller<public> := class:
    # Decoupled UI events consumed by ta_match_director.
    FactionSelectedEvent<public> : event(faction_choice) = event(faction_choice){}
    SquadSelectedEvent<public> : event(squad_choice) = event(squad_choice){}
    BranchSelectedEvent<public> : event(branch_choice) = event(branch_choice){}
    PlayerReadyEvent<public> : event(player) = event(player){}
    CommandCalloutEvent<public> : event(command_callout) = event(command_callout){}
    CloseCommandRequestedEvent<public> : event(player) = event(player){}

    var HudCanvasByPlayer<private> : [player]?canvas = map{}
    var HudAccentBarByPlayer<private> : [player]color_block = map{}
    var HudPhaseTextByPlayer<private> : [player]text_block = map{}
    var HudScoreTextByPlayer<private> : [player]text_block = map{}
    var HudStatusTextByPlayer<private> : [player]text_block = map{}
    var HudCalloutTextByPlayer<private> : [player]text_block = map{}
    var OverlayCanvasByPlayer<private> : [player]?canvas = map{}

    # Creates the persistent non-blocking HUD bar once per player and updates it.
    EnsureHud<public>(Player : player, Snapshot : match_snapshot, State : player_match_state) : void =
        if (Existing := HudCanvasByPlayer[Player], Existing?):
            RefreshHud(Player, Snapshot, State)
            return

        if (PlayerUI := GetPlayerUI[Player]):
            ActiveAccent := FactionAccent(State.Faction)

            AccentBar := color_block:
                DefaultColor := ActiveAccent
                DefaultOpacity := 1.0
                DefaultDesiredSize := vector2{X := 760.0, Y := 2.0}

            PhaseText := text_block:
                DefaultText := StringToMessage("{PhaseToLabel(Snapshot.Phase)} | {Snapshot.RemainingSeconds}s")
                DefaultTextColor := ta_theme.TextPrimary()
                DefaultTextSize := 16.0

            ScoreText := text_block:
                DefaultText := StringToMessage("ENFORCERS {Snapshot.EnforcersScore}  —  {Snapshot.RatsScore} RATS")
                DefaultTextColor := ta_theme.GoldObjective()
                DefaultTextSize := 16.0

            StatusText := text_block:
                DefaultText := StringToMessage(BuildPlayerStatusLine(Snapshot, State))
                DefaultTextColor := ta_theme.TextMuted()
                DefaultTextSize := 13.0

            CalloutText := text_block:
                DefaultText := StringToMessage(BuildFactionCallout(Snapshot, State))
                DefaultTextColor := ActiveAccent
                DefaultTextSize := 13.0

            HudContent := stack_box:
                Orientation := orientation.Vertical
                Slots := array:
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 24.0}
                                    Widget := PhaseText
                                stack_box_slot:
                                    Widget := ScoreText
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Top := 4.0}
                        Widget := StatusText
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Top := 2.0}
                        Widget := CalloutText

            HudBar := BuildTacticalOpsPanel(
                HudContent,
                AccentBar,
                760.0,
                88.0,
                0.86,
                margin{Top := 8.0, Left := 18.0, Right := 18.0, Bottom := 8.0}
            )

            NewHudCanvas := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.0}, Maximum := vector2{X := 0.5, Y := 0.0}}
                        Offsets := margin{Top := 16.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 0.5, Y := 0.0}
                        SizeToContent := true
                        Widget := HudBar

            PlayerUI.AddWidget(NewHudCanvas, player_ui_slot{InputMode := ui_input_mode.None})
            if (set HudCanvasByPlayer[Player] = option{NewHudCanvas}) {}
            if (set HudAccentBarByPlayer[Player] = AccentBar) {}
            if (set HudPhaseTextByPlayer[Player] = PhaseText) {}
            if (set HudScoreTextByPlayer[Player] = ScoreText) {}
            if (set HudStatusTextByPlayer[Player] = StatusText) {}
            if (set HudCalloutTextByPlayer[Player] = CalloutText) {}

    # Updates live HUD text and faction accent color without rebuilding widgets.
    RefreshHud<public>(Player : player, Snapshot : match_snapshot, State : player_match_state) : void =
        ActiveAccent := FactionAccent(State.Faction)
        if (AccentBar := HudAccentBarByPlayer[Player]):
            AccentBar.SetColor(ActiveAccent)
        if (PhaseText := HudPhaseTextByPlayer[Player]):
            PhaseText.SetText(StringToMessage("{PhaseToLabel(Snapshot.Phase)} | {Snapshot.RemainingSeconds}s"))
        if (ScoreText := HudScoreTextByPlayer[Player]):
            ScoreText.SetText(StringToMessage("ENFORCERS {Snapshot.EnforcersScore}  —  {Snapshot.RatsScore} RATS"))
        if (StatusText := HudStatusTextByPlayer[Player]):
            StatusText.SetText(StringToMessage(BuildPlayerStatusLine(Snapshot, State)))
        if (CalloutText := HudCalloutTextByPlayer[Player]):
            CalloutText.SetText(StringToMessage(BuildFactionCallout(Snapshot, State)))
            CalloutText.SetTextColor(ActiveAccent)

    # Interactive Planning Board (ui_input_mode.All) — asymmetric by faction.
    ShowPlanningBoard<public>(Player : player, Snapshot : match_snapshot, State : player_match_state) : void =
        ClearOverlay(Player)
        if (PlayerUI := GetPlayerUI[Player]):
            EnforcersButton := button_loud{DefaultText := StringToMessage("JOIN ENFORCERS")}
            RatsButton := button_loud{DefaultText := StringToMessage("JOIN RATS")}
            AlphaButton := button_loud{DefaultText := StringToMessage("SQUAD ALPHA")}
            BravoButton := button_loud{DefaultText := StringToMessage("SQUAD BRAVO")}
            CharlieButton := button_loud{DefaultText := StringToMessage("SQUAD CHARLIE")}
            NorthPlanLabel := if (State.Faction = faction_id.Enforcers) then "ENTRY: NORTH BREACH" else "EXFIL BAY: WEST DOCK"
            SouthPlanLabel := if (State.Faction = faction_id.Enforcers) then "ENTRY: SOUTH PERIMETER" else "EXFIL BAY: EAST ALLEY"
            NorthButton := button_loud{DefaultText := StringToMessage(NorthPlanLabel)}
            SouthButton := button_loud{DefaultText := StringToMessage(SouthPlanLabel)}
            ReadyButton := button_loud{DefaultText := StringToMessage("LOCK DEPLOYMENT")}

            EnforcersButton.OnClick().Subscribe(OnPickEnforcersClick)
            RatsButton.OnClick().Subscribe(OnPickRatsClick)
            AlphaButton.OnClick().Subscribe(OnPickAlphaClick)
            BravoButton.OnClick().Subscribe(OnPickBravoClick)
            CharlieButton.OnClick().Subscribe(OnPickCharlieClick)
            NorthButton.OnClick().Subscribe(OnPickNorthClick)
            SouthButton.OnClick().Subscribe(OnPickSouthClick)
            ReadyButton.OnClick().Subscribe(OnReadyClick)

            RoleSubtitle := if (State.Faction = faction_id.Enforcers) then "PERIMETER ENTRY" else "STASHED CAR BAY"
            PanelContent := stack_box:
                Orientation := orientation.Vertical
                Slots := array:
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 6.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("PRE-OP BRIEFING — {Snapshot.ScenarioName}")
                            DefaultTextColor := ta_theme.TextPrimary()
                            DefaultTextSize := 22.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 12.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("{FactionToLabel(State.Faction)} | {SquadToLabel(State.Squad)} | {RoleSubtitle}: {StagingPlanLabel(State.Faction, State.PreferredBranch)}")
                            DefaultTextColor := ta_theme.TextMuted()
                            DefaultTextSize := 14.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 8.0}
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 12.0}
                                    Widget := EnforcersButton
                                stack_box_slot:
                                    Widget := RatsButton
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 8.0}
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 8.0}
                                    Widget := AlphaButton
                                stack_box_slot:
                                    Padding := margin{Right := 8.0}
                                    Widget := BravoButton
                                stack_box_slot:
                                    Widget := CharlieButton
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 12.0}
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 12.0}
                                    Widget := NorthButton
                                stack_box_slot:
                                    Widget := SouthButton
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Widget := ReadyButton

            Modal := BuildModalCard(PanelContent, FactionAccent(State.Faction), 680.0, 320.0)
            PlayerUI.AddWidget(Modal, player_ui_slot{InputMode := ui_input_mode.All})
            if (set OverlayCanvasByPlayer[Player] = option{Modal}) {}

    # Interactive 90° Top-Down Command Overlay — faction-specific discrete orders over live camera.
    ShowOverheadCommandOverlay<public>(Player : player, Snapshot : match_snapshot, State : player_match_state) : void =
        ClearOverlay(Player)
        if (PlayerUI := GetPlayerUI[Player]):
            CloseButton := button_loud{DefaultText := StringToMessage("RETURN TO ON-FOOT VIEW")}
            CloseButton.OnClick().Subscribe(OnCmdCloseClick)

            BtnA := if (State.Faction = faction_id.Enforcers) then button_loud{DefaultText := StringToMessage("BREACH NORTH ENTRY")} else button_loud{DefaultText := StringToMessage("SECURE VAULT CORE")}
            BtnB := if (State.Faction = faction_id.Enforcers) then button_loud{DefaultText := StringToMessage("SEAL LOADING DOCK")} else button_loud{DefaultText := StringToMessage("OPEN AMBER SHUTTER")}
            BtnC := if (State.Faction = faction_id.Enforcers) then button_loud{DefaultText := StringToMessage("CUT OFF AVENUE NORTH")} else button_loud{DefaultText := StringToMessage("BREAK AVENUE NORTH")}
            BtnD := if (State.Faction = faction_id.Enforcers) then button_loud{DefaultText := StringToMessage("CUT OFF CANAL SOUTH")} else button_loud{DefaultText := StringToMessage("BREAK CANAL SOUTH")}

            if (State.Faction = faction_id.Enforcers):
                BtnA.OnClick().Subscribe(OnCmdEnfBreachClick)
                BtnB.OnClick().Subscribe(OnCmdEnfSealDockClick)
                BtnC.OnClick().Subscribe(OnCmdEnfCutNorthClick)
                BtnD.OnClick().Subscribe(OnCmdEnfCutSouthClick)
            else:
                BtnA.OnClick().Subscribe(OnCmdRatVaultClick)
                BtnB.OnClick().Subscribe(OnCmdRatShutterClick)
                BtnC.OnClick().Subscribe(OnCmdRatBreakNorthClick)
                BtnD.OnClick().Subscribe(OnCmdRatBreakSouthClick)

            PanelContent := stack_box:
                Orientation := orientation.Vertical
                Slots := array:
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 4.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("90° TOP-DOWN COMMAND — LIVE (NO PAUSE)")
                            DefaultTextColor := ta_theme.GreenTransition()
                            DefaultTextSize := 16.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 8.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("{FactionToLabel(State.Faction)} | Active Corridor: {BranchToLabel(Snapshot.ActiveBranch)}")
                            DefaultTextColor := ta_theme.TextMuted()
                            DefaultTextSize := 13.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 6.0}
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 8.0}
                                    Widget := BtnA
                                stack_box_slot:
                                    Widget := BtnB
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 8.0}
                        Widget := stack_box:
                            Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot:
                                    Padding := margin{Right := 8.0}
                                    Widget := BtnC
                                stack_box_slot:
                                    Widget := BtnD
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Widget := CloseButton

            LiveTopBar := color_block:
                DefaultColor := ta_theme.GreenTransition()
                DefaultOpacity := 1.0
                DefaultDesiredSize := vector2{X := 660.0, Y := 2.0}

            Panel := BuildTacticalOpsPanel(
                PanelContent,
                LiveTopBar,
                660.0,
                190.0,
                0.88,
                margin{Top := 12.0, Left := 16.0, Right := 16.0, Bottom := 12.0}
            )

            BottomCanvas := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X := 0.5, Y := 1.0}, Maximum := vector2{X := 0.5, Y := 1.0}}
                        Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 28.0}
                        Alignment := vector2{X := 0.5, Y := 1.0}
                        SizeToContent := true
                        Widget := Panel

            PlayerUI.AddWidget(BottomCanvas, player_ui_slot{InputMode := ui_input_mode.All})
            if (set OverlayCanvasByPlayer[Player] = option{BottomCanvas}) {}

    # Non-blocking Results Summary Screen.
    ShowResultsOverlay<public>(Player : player, Snapshot : match_snapshot) : void =
        ClearOverlay(Player)
        if (PlayerUI := GetPlayerUI[Player]):
            WinnerAccent := FactionAccent(Snapshot.MatchWinner)
            HeadlineText := if (Snapshot.MatchWinner = faction_id.Enforcers) then "SUSPECTS CONTAINED — ENFORCERS WIN" else if (Snapshot.MatchWinner = faction_id.Rats) then "EXTRACTION COMPLETE — RATS WIN" else "ROUND COMPLETE — DRAW"

            ResultsContent := stack_box:
                Orientation := orientation.Vertical
                Slots := array:
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 6.0}
                        Widget := text_block:
                            DefaultText := StringToMessage(HeadlineText)
                            DefaultTextColor := WinnerAccent
                            DefaultTextSize := 22.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 6.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("Sector: {Snapshot.ScenarioName} | Corridor: {BranchToLabel(Snapshot.ActiveBranch)} · NO LAPS")
                            DefaultTextColor := ta_theme.TextPrimary()
                            DefaultTextSize := 15.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 6.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("Primer Winner: {FactionToLabel(Snapshot.PrimerWinner)}")
                            DefaultTextColor := ta_theme.CyanObjective()
                            DefaultTextSize := 15.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Padding := margin{Bottom := 10.0}
                        Widget := text_block:
                            DefaultText := StringToMessage("FINAL SCORE  |  ENFORCERS {Snapshot.EnforcersScore}  —  {Snapshot.RatsScore} RATS")
                            DefaultTextColor := ta_theme.TextPrimary()
                            DefaultTextSize := 18.0
                    stack_box_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        Widget := text_block:
                            DefaultText := StringToMessage("Resetting cleanly for next round in {Snapshot.RemainingSeconds}s...")
                            DefaultTextColor := ta_theme.TextMuted()
                            DefaultTextSize := 13.0

            Modal := BuildModalCard(ResultsContent, WinnerAccent, 640.0, 224.0)
            PlayerUI.AddWidget(Modal, player_ui_slot{InputMode := ui_input_mode.None})
            if (set OverlayCanvasByPlayer[Player] = option{Modal}) {}

    # Safely removes any active overlay (Planning, Command, Results).
    ClearOverlay<public>(Player : player) : void =
        if (PlayerUI := GetPlayerUI[Player], MaybeCanvas := OverlayCanvasByPlayer[Player], ActiveCanvas := MaybeCanvas?):
            PlayerUI.RemoveWidget(ActiveCanvas)
        if (set OverlayCanvasByPlayer[Player] = false) {}

    # Removes all HUD and overlay widgets for one player.
    RemovePlayerUI<public>(Player : player) : void =
        ClearOverlay(Player)
        if (PlayerUI := GetPlayerUI[Player], MaybeHud := HudCanvasByPlayer[Player], ActiveHud := MaybeHud?):
            PlayerUI.RemoveWidget(ActiveHud)
        if (set HudCanvasByPlayer[Player] = false) {}

    # Clears UI for every player on round reset.
    ResetAllUI<public>(Players : []player) : void =
        for (Player : Players):
            RemovePlayerUI(Player)

    # Locked Direction 1 · Tactical Ops panel frame:
    # 1px slate hairline, matte obsidian glass fill, 2px top accent rule, and L-bracket corner ticks.
    BuildTacticalOpsPanel<private>(
        Content : widget,
        TopAccentBar : color_block,
        Width : float,
        Height : float,
        PanelOpacity : float,
        ContentPadding : margin
    ) : overlay =
        return overlay:
            Slots := array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := color_block:
                        DefaultColor := ta_theme.HairlineBorder()
                        DefaultOpacity := 0.55
                        DefaultDesiredSize := vector2{X := Width, Y := Height}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Padding := margin{Top := 1.0, Left := 1.0, Right := 1.0, Bottom := 1.0}
                    Widget := color_block:
                        DefaultColor := ta_theme.NeutralPanel()
                        DefaultOpacity := PanelOpacity
                        DefaultDesiredSize := vector2{X := Width - 2.0, Y := Height - 2.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Widget := TopAccentBar
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Widget := color_block:
                        DefaultColor := ta_theme.CornerTick()
                        DefaultOpacity := 0.72
                        DefaultDesiredSize := vector2{X := 8.0, Y := 2.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Widget := color_block:
                        DefaultColor := ta_theme.CornerTick()
                        DefaultOpacity := 0.72
                        DefaultDesiredSize := vector2{X := 2.0, Y := 8.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Bottom
                    Widget := color_block:
                        DefaultColor := ta_theme.CornerTick()
                        DefaultOpacity := 0.72
                        DefaultDesiredSize := vector2{X := 8.0, Y := 2.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Bottom
                    Widget := color_block:
                        DefaultColor := ta_theme.CornerTick()
                        DefaultOpacity := 0.72
                        DefaultDesiredSize := vector2{X := 2.0, Y := 8.0}
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Padding := ContentPadding
                    Widget := Content

    BuildModalCard<private>(Content : widget, Accent : color, Width : float, Height : float) : canvas =
        TopBar := color_block:
            DefaultColor := Accent
            DefaultOpacity := 1.0
            DefaultDesiredSize := vector2{X := Width, Y := 2.0}

        Card := BuildTacticalOpsPanel(
            Content,
            TopBar,
            Width,
            Height,
            0.90,
            margin{Top := 20.0, Left := 24.0, Right := 24.0, Bottom := 20.0}
        )

        return canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{Minimum := vector2{X := 0.5, Y := 0.5}, Maximum := vector2{X := 0.5, Y := 0.5}}
                    Offsets := margin{Top := 0.0, Left := 0.0, Right := 0.0, Bottom := 0.0}
                    Alignment := vector2{X := 0.5, Y := 0.5}
                    SizeToContent := true
                    Widget := Card

    BuildPlayerStatusLine<private>(Snapshot : match_snapshot, State : player_match_state) : string =
        ModeLabel := if (Snapshot.IsStandaloneGetaway = true) then "STANDALONE GETAWAY" else Snapshot.ScenarioName
        RouteOrPlan := if (Snapshot.Phase = match_phase.Planning) then "Plan: {StagingPlanLabel(State.Faction, State.PreferredBranch)}" else "Corridor: {BranchToLabel(Snapshot.ActiveBranch)}"
        return "{ModeLabel} | {FactionToLabel(State.Faction)} · {SquadToLabel(State.Squad)} | {RouteOrPlan}"

    BuildFactionCallout<private>(Snapshot : match_snapshot, State : player_match_state) : string =
        if (State.Faction = faction_id.Enforcers):
            return "CMD: {Snapshot.EnforcerCallout}"
        if (State.Faction = faction_id.Rats):
            return "CMD: {Snapshot.RatCallout}"
        return Snapshot.StatusLine

    # Button click handlers emitting decoupled events.
    OnPickEnforcersClick<private>(Message : widget_message) : void =
        FactionSelectedEvent.Signal(faction_choice{Player := Message.Player, Faction := faction_id.Enforcers})

    OnPickRatsClick<private>(Message : widget_message) : void =
        FactionSelectedEvent.Signal(faction_choice{Player := Message.Player, Faction := faction_id.Rats})

    OnPickAlphaClick<private>(Message : widget_message) : void =
        SquadSelectedEvent.Signal(squad_choice{Player := Message.Player, Squad := squad_id.Alpha})

    OnPickBravoClick<private>(Message : widget_message) : void =
        SquadSelectedEvent.Signal(squad_choice{Player := Message.Player, Squad := squad_id.Bravo})

    OnPickCharlieClick<private>(Message : widget_message) : void =
        SquadSelectedEvent.Signal(squad_choice{Player := Message.Player, Squad := squad_id.Charlie})

    OnPickNorthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.NorthExpress})

    OnPickSouthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.SouthIndustrial})

    OnReadyClick<private>(Message : widget_message) : void =
        PlayerReadyEvent.Signal(Message.Player)

    OnCmdEnfBreachClick<private>(Message : widget_message) : void =
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Stack on North street curb — prepare breach on relay."})

    OnCmdEnfSealDockClick<private>(Message : widget_message) : void =
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Seal West Loading Dock — block parked Rat sedan."})

    OnCmdEnfCutNorthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.NorthExpress})
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Interceptor unit cut off AVENUE NORTH corridor."})

    OnCmdEnfCutSouthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.SouthIndustrial})
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Contain CANAL SOUTH perimeter exit lane."})

    OnCmdRatVaultClick<private>(Message : widget_message) : void =
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Hold central Vault Core until extraction unlocks."})

    OnCmdRatShutterClick<private>(Message : widget_message) : void =
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Raise Amber Shutter — clear line to idling sedan."})

    OnCmdRatBreakNorthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.NorthExpress})
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Break out via AVENUE NORTH — keep moving."})

    OnCmdRatBreakSouthClick<private>(Message : widget_message) : void =
        BranchSelectedEvent.Signal(branch_choice{Player := Message.Player, Branch := route_branch.SouthIndustrial})
        CommandCalloutEvent.Signal(command_callout{Player := Message.Player, CalloutText := "Break out via CANAL SOUTH — stay off main curb."})

    OnCmdCloseClick<private>(Message : widget_message) : void =
        CloseCommandRequestedEvent.Signal(Message.Player)
