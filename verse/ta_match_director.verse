# Target Acquisition — Fortnite Edition
# File: ta_match_director.verse
# Track: Systems (Verse + Switch) / Captain integration
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.
#
# Single authoritative match phase machine:
#   Planning -> Tactical Primer -> Vehicle Transition -> Linear Getaway -> Results -> Clean Reset
# Standalone Getaway skips Tactical Primer while reusing the exact same state contract.

using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/Teams }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Simulation }

ta_match_director<public> := class(creative_device):
    Logger<private> : log = log{Channel := ta_log_channel}

    # --- Data-driven match configuration ---
    @editable
    Scenarios<public> : []scenario_config = array{}

    @editable
    StandaloneGetawayMode<public> : logic = false

    # Keep false (Stock Third-Person) until ta_camera_proof_device passes 2-client testing.
    @editable
    EnableFirstPersonProof<public> : logic = false

    @editable
    MinPlayersPerTeamBeforeNpcFill<public> : int = 2

    @editable
    PrimerScoreAward<public> : int = 250

    @editable
    GetawayScoreAward<public> : int = 500

    # --- Native UEFN devices (wired in Details panel per docs/greybox-slice-plan.md) ---
    @editable
    FirstPersonCamera<public> : gameplay_camera_first_person_device = gameplay_camera_first_person_device{}

    @editable
    OverheadCommandCamera<public> : gameplay_camera_fixed_point_device = gameplay_camera_fixed_point_device{}

    @editable
    CommandViewInputTrigger<public> : input_trigger_device = input_trigger_device{}

    @editable
    PrimerCaptureObjective<public> : capture_area_device = capture_area_device{}

    @editable
    VehicleTransitionZone<public> : volume_device = volume_device{}

    @editable
    GetawayVehicles<public> : []vehicle_spawner_device = array{}

    @editable
    NorthBranchTrigger<public> : volume_device = volume_device{}

    @editable
    SouthBranchTrigger<public> : volume_device = volume_device{}

    @editable
    ExtractionZone<public> : volume_device = volume_device{}

    @editable
    EnforcersNpcSpawners<public> : []npc_spawner_device = array{}

    @editable
    RatsNpcSpawners<public> : []npc_spawner_device = array{}

    @editable
    EnforcersPrimerTeleporter<public> : teleporter_device = teleporter_device{}

    @editable
    RatsPrimerTeleporter<public> : teleporter_device = teleporter_device{}

    @editable
    EnforcersGetawayTeleporter<public> : teleporter_device = teleporter_device{}

    @editable
    RatsGetawayTeleporter<public> : teleporter_device = teleporter_device{}

    @editable
    ScoreManagerEnforcers<public> : score_manager_device = score_manager_device{}

    @editable
    ScoreManagerRats<public> : score_manager_device = score_manager_device{}

    @editable
    RoundSettings<public> : round_settings_device = round_settings_device{}

    @editable
    EndGameDevice<public> : end_game_device = end_game_device{}

    # --- Runtime authoritative state ---
    ScenarioRegistry<private> : ta_scenario_registry = ta_scenario_registry{}
    Snapshot<private> : match_snapshot = match_snapshot{}
    UIController<private> : ta_ui_controller = ta_ui_controller{}
    var MaybeCameraController<private> : ?ta_camera_controller = false
    var PlayerStates<private> : [player]player_match_state = map{}

    # Internal phase completion signals
    PrimerCompletedEvent<private> : event(faction_id) = event(faction_id){}
    FirstVehicleBoardedEvent<private> : event(agent) = event(agent){}
    RatExtractedEvent<private> : event(agent) = event(agent){}
    AllPlayersReadyEvent<private> : event(logic) = event(logic){}
    var PrimerCompleted<private> : logic = false
    var VehicleBoarded<private> : logic = false
    var ExtractionComplete<private> : logic = false

    OnBegin<override>()<suspends> : void =
        CamCtrl := ta_camera_controller:
            FirstPersonCamera := FirstPersonCamera
            OverheadCommandCamera := OverheadCommandCamera
            Logger := Logger
            EnableFirstPersonProof := EnableFirstPersonProof
            AllowOverheadWhileDriving := false
        set MaybeCameraController = option{CamCtrl}

        Playspace := GetPlayspace()
        Playspace.PlayerAddedEvent().Subscribe(OnPlayerJoined)
        Playspace.PlayerRemovedEvent().Subscribe(OnPlayerLeft)

        # Subscribe to native devices
        CommandViewInputTrigger.PressedEvent.Subscribe(OnCommandTogglePressed)
        PrimerCaptureObjective.ControlChangeEvent.Subscribe(OnPrimerControlChanged)
        VehicleTransitionZone.AgentEntersEvent.Subscribe(OnAgentEnteredGreenZone)
        NorthBranchTrigger.AgentEntersEvent.Subscribe(OnAgentEnteredNorthBranch)
        SouthBranchTrigger.AgentEntersEvent.Subscribe(OnAgentEnteredSouthBranch)
        ExtractionZone.AgentEntersEvent.Subscribe(OnAgentEnteredExtractionZone)

        for (Spawner : GetawayVehicles):
            Spawner.AgentEntersVehicleEvent.Subscribe(OnAgentEnteredVehicle)
            Spawner.AgentExitsVehicleEvent.Subscribe(OnAgentExitedVehicle)

        # Start decoupled UI event listeners
        spawn{ListenFactionSelections()}
        spawn{ListenSquadSelections()}
        spawn{ListenBranchSelections()}
        spawn{ListenPlayerReady()}
        spawn{ListenCommandCallouts()}
        spawn{ListenCloseCommandRequests()}

        # Initialize all currently connected players
        for (Player : Playspace.GetPlayers()):
            EnsurePlayerRegistered(Player)

        # Run authoritative match sequence
        RunMatchSequence()

    # --- Authoritative Phase Sequence ---
    RunMatchSequence<private>()<suspends> : void =
        ResetPhaseDevicesForStart()

        ActiveScenario := ScenarioRegistry.SelectNextScenario(Scenarios, StandaloneGetawayMode)
        set Snapshot.ScenarioId = ActiveScenario.ScenarioId
        set Snapshot.ScenarioName = ActiveScenario.DisplayName
        set Snapshot.IsStandaloneGetaway = StandaloneGetawayMode
        set Snapshot.EnforcersScore = 0
        set Snapshot.RatsScore = 0
        set Snapshot.PrimerWinner = faction_id.Unassigned
        set Snapshot.MatchWinner = faction_id.Unassigned
        set Snapshot.ActiveBranch = route_branch.Undecided
        set Snapshot.EnforcerCallout = "Stand by for briefing."
        set Snapshot.RatCallout = "Stand by for briefing."
        set PrimerCompleted = false
        set VehicleBoarded = false
        set ExtractionComplete = false

        # Phase 1: Planning
        set Snapshot.Phase = match_phase.Planning
        set Snapshot.StatusLine = "Pre-op briefing — pick faction, squad, and entry/exfil plan."
        for (Player -> State : PlayerStates):
            set State.IsReady = false
            UIController.EnsureHud(Player, Snapshot, State)
            UIController.ShowPlanningBoard(Player, Snapshot, State)
        race:
            RunPhaseCountdown(ActiveScenario.PlanningSeconds)
            AllPlayersReadyEvent.Await()
        for (Player -> State : PlayerStates):
            UIController.ClearOverlay(Player)

        # Phase 2: Tactical Primer (mandatory in full matches; skipped only in Standalone Getaway)
        if (StandaloneGetawayMode = false):
            RunPrimerPhase(ActiveScenario)
        else:
            set Snapshot.StatusLine = "Standalone Getaway mode — advancing to Vehicle Staging."
            RefreshAllHud()

        # Phase 3: Vehicle Transition (Green Zone)
        RunVehicleTransitionPhase(ActiveScenario)

        # Phase 4: Linear Getaway (branching point-to-point, NEVER circular laps)
        RunLinearGetawayPhase(ActiveScenario)

        # Phase 5: Results & Clean Reset
        RunResultsAndResetPhase(ActiveScenario)

    RunPrimerPhase<private>(ActiveScenario : scenario_config)<suspends> : void =
        set Snapshot.Phase = match_phase.Primer
        set Snapshot.StatusLine = "Primer: {ActiveScenario.PrimerObjectiveLabel}"
        set Snapshot.EnforcerCallout = "Stage perimeter & contain the Relay Building."
        set Snapshot.RatCallout = "Inside target building — secure {ActiveScenario.PrimerObjectiveLabel}."

        TeleportAllPlayersToPrimer()
        ApplyOnFootCameraToAll()
        PrimerCaptureObjective.Enable()
        ApplyPrimerNpcFallback()
        RefreshAllHud()

        race:
            WaitForPrimerVictory()
            RunPhaseCountdown(ActiveScenario.PrimerSeconds)

        if (Snapshot.PrimerWinner = faction_id.Unassigned):
            set Snapshot.PrimerWinner = faction_id.Enforcers
            AwardFactionPoints(faction_id.Enforcers, PrimerScoreAward)
            set Snapshot.StatusLine = "Perimeter held — compromised blowout shutter open under pressure."

        PrimerCaptureObjective.Disable()
        RefreshAllHud()

    RunVehicleTransitionPhase<private>(ActiveScenario : scenario_config)<suspends> : void =
        set Snapshot.Phase = match_phase.VehicleTransition
        set Snapshot.StatusLine = "EXIT TO VEHICLES — Amber shutter raised onto Green staging bays."
        set Snapshot.EnforcerCallout = "Mount exterior interceptors and seal bay exits."
        set Snapshot.RatCallout = "Exit through Amber shutter and board idling sedan!"

        # Always reset vehicles for clean transition
        for (Spawner : GetawayVehicles):
            Spawner.RespawnVehicle()

        if (StandaloneGetawayMode = true):
            TeleportAllPlayersToGetaway()
            ApplyOnFootCameraToAll()

        RefreshAllHud()

        race:
            WaitForFirstVehicleBoarded()
            RunPhaseCountdown(ActiveScenario.TransitionSeconds)

    RunLinearGetawayPhase<private>(ActiveScenario : scenario_config)<suspends> : void =
        set Snapshot.Phase = match_phase.LinearGetaway
        set Snapshot.StatusLine = "URBAN PURSUIT -> {ActiveScenario.GetawayDestinationLabel} (No laps)"
        set Snapshot.EnforcerCallout = "Intercept suspect vehicle before {ActiveScenario.GetawayDestinationLabel}!"
        set Snapshot.RatCallout = "Clear the Relay block and reach {ActiveScenario.GetawayDestinationLabel}!"

        # Despawn Primer NPCs cleanly so unused guards do not idle during vehicle pursuit.
        DisableAllNpcSpawners()
        ExtractionZone.Enable()
        RefreshAllHud()

        race:
            WaitForRatExtraction()
            RunPhaseCountdown(ActiveScenario.GetawaySeconds)

        if (ExtractionComplete = false):
            AwardFactionPoints(faction_id.Enforcers, GetawayScoreAward)
            set Snapshot.StatusLine = "Getaway timer expired — Enforcers stopped the escape."

        ExtractionZone.Disable()

    RunResultsAndResetPhase<private>(ActiveScenario : scenario_config)<suspends> : void =
        set Snapshot.Phase = match_phase.Results
        if (Snapshot.EnforcersScore > Snapshot.RatsScore):
            set Snapshot.MatchWinner = faction_id.Enforcers
        else if (Snapshot.RatsScore > Snapshot.EnforcersScore):
            set Snapshot.MatchWinner = faction_id.Rats
        else:
            set Snapshot.MatchWinner = Snapshot.PrimerWinner

        set Snapshot.StatusLine = "Results — {FactionToLabel(Snapshot.MatchWinner)} take the round."
        for (Player -> State : PlayerStates):
            UIController.ShowResultsOverlay(Player, Snapshot)

        RunPhaseCountdown(ActiveScenario.ResultsSeconds)
        CleanupBeforeRoundEnd()

        # Pass an agent from the winning faction to RoundSettings.EndRound when available.
        var MaybeWinnerAgent : ?agent = false
        for (Player -> State : PlayerStates):
            if (not MaybeWinnerAgent?, State.Faction = Snapshot.MatchWinner):
                set MaybeWinnerAgent = option{Player}
        if (not MaybeWinnerAgent?):
            AllPlayers := GetPlayspace().GetPlayers()
            if (FirstPlayer := AllPlayers[0]):
                set MaybeWinnerAgent = option{FirstPlayer}

        if (WinnerAgent := MaybeWinnerAgent?):
            RoundSettings.EndRound(WinnerAgent)
        else:
            Logger.Print("Results: no connected agent to pass to RoundSettings.EndRound; cleanup complete.")

    # --- Countdown & race helpers ---
    RunPhaseCountdown<private>(DurationSeconds : float)<suspends> : void =
        var Remaining : int = 0
        if (Rounded := Round[DurationSeconds]):
            set Remaining = Rounded
        loop:
            set Snapshot.RemainingSeconds = Remaining
            RefreshAllHud()
            if (Remaining <= 0):
                break
            Sleep(1.0)
            set Remaining -= 1

    WaitForPrimerVictory<private>()<suspends> : void =
        Winner := PrimerCompletedEvent.Await()
        set Snapshot.PrimerWinner = Winner
        AwardFactionPoints(Winner, PrimerScoreAward)
        set Snapshot.StatusLine = "Primer objective taken by {FactionToLabel(Winner)}!"

    WaitForFirstVehicleBoarded<private>()<suspends> : void =
        FirstVehicleBoardedEvent.Await()
        set Snapshot.StatusLine = "Vehicle boarded — launching Linear Getaway!"

    WaitForRatExtraction<private>()<suspends> : void =
        RatExtractedEvent.Await()
        AwardFactionPoints(faction_id.Rats, GetawayScoreAward)
        set Snapshot.StatusLine = "Rats reached Extraction!"

    # --- Player lifecycle & faction balancing ---
    OnPlayerJoined<private>(Player : player) : void =
        EnsurePlayerRegistered(Player)

    OnPlayerLeft<private>(Player : player) : void =
        CommandViewInputTrigger.Unregister(Player)
        UIController.RemovePlayerUI(Player)
        if (CamCtrl := MaybeCameraController?, State := PlayerStates[Player]):
            CamCtrl.ResetPlayerCamera(Player, State)
        var RemainingStates : [player]player_match_state = map{}
        for (Key -> Val : PlayerStates):
            if (Key <> Player):
                if (set RemainingStates[Key] = Val) {}
        set PlayerStates = RemainingStates

    EnsurePlayerRegistered<private>(Player : player) : void =
        if (Existing := PlayerStates[Player]):
            UIController.EnsureHud(Player, Snapshot, Existing)
            return

        NewState := player_match_state{}
        AssignedFaction := ChooseBalancedFaction()
        set NewState.Faction = AssignedFaction
        if (set PlayerStates[Player] = NewState) {}
        AssignNativeTeam(Player, AssignedFaction)

        CommandViewInputTrigger.Register(Player)
        UIController.EnsureHud(Player, Snapshot, NewState)

        # Sync late joiners to the exact current live phase.
        if (Snapshot.Phase = match_phase.Planning):
            UIController.ShowPlanningBoard(Player, Snapshot, NewState)
        else if (Snapshot.Phase = match_phase.Results):
            UIController.ShowResultsOverlay(Player, Snapshot)
        else if (CamCtrl := MaybeCameraController?):
            CamCtrl.ApplyOnFootCamera(Player, NewState)

    ChooseBalancedFaction<private>() : faction_id =
        EnforcerCount := CountHumansOnFaction(faction_id.Enforcers)
        RatCount := CountHumansOnFaction(faction_id.Rats)
        if (EnforcerCount <= RatCount):
            return faction_id.Enforcers
        return faction_id.Rats

    CountHumansOnFaction<private>(TargetFaction : faction_id) : int =
        var Count : int = 0
        for (Player -> State : PlayerStates):
            if (State.Faction = TargetFaction):
                set Count += 1
        return Count

    AssignNativeTeam<private>(Player : player, TargetFaction : faction_id) : void =
        TeamCollection := GetPlayspace().GetTeamCollection()
        Teams := TeamCollection.GetTeams()
        TeamIdx := if (TargetFaction = faction_id.Enforcers) then 0 else 1
        if (TargetTeam := Teams[TeamIdx]):
            if (TeamCollection.AddToTeam[Player, TargetTeam]) {}

    # --- UI Event Listeners ---
    ListenFactionSelections<private>()<suspends> : void =
        loop:
            Choice := UIController.FactionSelectedEvent.Await()
            if (State := PlayerStates[Choice.Player]):
                set State.Faction = Choice.Faction
                AssignNativeTeam(Choice.Player, Choice.Faction)
                UIController.RefreshHud(Choice.Player, Snapshot, State)
                if (Snapshot.Phase = match_phase.Planning):
                    UIController.ShowPlanningBoard(Choice.Player, Snapshot, State)

    ListenSquadSelections<private>()<suspends> : void =
        loop:
            Choice := UIController.SquadSelectedEvent.Await()
            if (State := PlayerStates[Choice.Player]):
                set State.Squad = Choice.Squad
                UIController.RefreshHud(Choice.Player, Snapshot, State)
                if (Snapshot.Phase = match_phase.Planning):
                    UIController.ShowPlanningBoard(Choice.Player, Snapshot, State)

    ListenBranchSelections<private>()<suspends> : void =
        loop:
            Choice := UIController.BranchSelectedEvent.Await()
            if (State := PlayerStates[Choice.Player]):
                set State.PreferredBranch = Choice.Branch
                if (Snapshot.Phase <> match_phase.Planning):
                    set Snapshot.ActiveBranch = Choice.Branch
                RefreshAllHud()
                if (Snapshot.Phase = match_phase.Planning):
                    UIController.ShowPlanningBoard(Choice.Player, Snapshot, State)

    ListenPlayerReady<private>()<suspends> : void =
        loop:
            ReadyPlayer := UIController.PlayerReadyEvent.Await()
            if (State := PlayerStates[ReadyPlayer]):
                set State.IsReady = true
                UIController.ClearOverlay(ReadyPlayer)
            if (Snapshot.Phase = match_phase.Planning and AreAllPlayersReady() = true):
                AllPlayersReadyEvent.Signal(true)

    ListenCommandCallouts<private>()<suspends> : void =
        loop:
            Cmd := UIController.CommandCalloutEvent.Await()
            if (State := PlayerStates[Cmd.Player]):
                if (State.Faction = faction_id.Enforcers):
                    set Snapshot.EnforcerCallout = Cmd.CalloutText
                else if (State.Faction = faction_id.Rats):
                    set Snapshot.RatCallout = Cmd.CalloutText
                RefreshAllHud()

    ListenCloseCommandRequests<private>()<suspends> : void =
        loop:
            RequestPlayer := UIController.CloseCommandRequestedEvent.Await()
            if (CamCtrl := MaybeCameraController?, State := PlayerStates[RequestPlayer]):
                CamCtrl.SetOverheadCommand(RequestPlayer, State, false, Snapshot.Phase)
                UIController.ClearOverlay(RequestPlayer)

    AreAllPlayersReady<private>() : logic =
        var FoundAny : logic = false
        for (Player -> State : PlayerStates):
            set FoundAny = true
            if (State.IsReady = false):
                return false
        return FoundAny

    # --- Gameplay & Device Handlers ---
    OnCommandTogglePressed<private>(Agent : agent) : void =
        if (Snapshot.Phase = match_phase.Planning or Snapshot.Phase = match_phase.Results):
            return
        if (Player := player[Agent], State := PlayerStates[Player], CamCtrl := MaybeCameraController?):
            WantOpen := if (State.IsCommandOpen = true) then false else true
            Applied := CamCtrl.SetOverheadCommand(Agent, State, WantOpen, Snapshot.Phase)
            if (Applied = true):
                if (WantOpen = true):
                    UIController.ShowOverheadCommandOverlay(Player, Snapshot, State)
                else:
                    UIController.ClearOverlay(Player)

    OnPrimerControlChanged<private>(Agent : agent) : void =
        if (Snapshot.Phase <> match_phase.Primer or PrimerCompleted = true):
            return
        if (Player := player[Agent], State := PlayerStates[Player]):
            set PrimerCompleted = true
            PrimerCompletedEvent.Signal(State.Faction)

    OnAgentEnteredGreenZone<private>(Agent : agent) : void =
        if (Snapshot.Phase = match_phase.VehicleTransition):
            set Snapshot.StatusLine = "Player reached Green Vehicle Zone!"
            RefreshAllHud()

    OnAgentEnteredVehicle<private>(Agent : agent) : void =
        if (Player := player[Agent], State := PlayerStates[Player], CamCtrl := MaybeCameraController?):
            CamCtrl.OnPlayerEnteredVehicle(Agent, State)
            UIController.ClearOverlay(Player)
        if (Snapshot.Phase = match_phase.VehicleTransition and VehicleBoarded = false):
            set VehicleBoarded = true
            FirstVehicleBoardedEvent.Signal(Agent)

    OnAgentExitedVehicle<private>(Agent : agent) : void =
        if (Player := player[Agent], State := PlayerStates[Player], CamCtrl := MaybeCameraController?):
            CamCtrl.OnPlayerExitedVehicle(Agent, State, Snapshot.Phase)

    OnAgentEnteredNorthBranch<private>(Agent : agent) : void =
        if (Snapshot.Phase = match_phase.LinearGetaway):
            set Snapshot.ActiveBranch = route_branch.NorthExpress
            set Snapshot.StatusLine = "Active Pursuit Corridor: {BranchToLabel(route_branch.NorthExpress)}"
            RefreshAllHud()

    OnAgentEnteredSouthBranch<private>(Agent : agent) : void =
        if (Snapshot.Phase = match_phase.LinearGetaway):
            set Snapshot.ActiveBranch = route_branch.SouthIndustrial
            set Snapshot.StatusLine = "Active Pursuit Corridor: {BranchToLabel(route_branch.SouthIndustrial)}"
            RefreshAllHud()

    OnAgentEnteredExtractionZone<private>(Agent : agent) : void =
        if (Snapshot.Phase <> match_phase.LinearGetaway or ExtractionComplete = true):
            return
        if (Player := player[Agent], State := PlayerStates[Player]):
            if (State.Faction = faction_id.Rats):
                set ExtractionComplete = true
                RatExtractedEvent.Signal(Agent)

    # --- Helpers & Cleanup ---
    ApplyPrimerNpcFallback<private>() : void =
        if (CountHumansOnFaction(faction_id.Enforcers) < MinPlayersPerTeamBeforeNpcFill):
            for (Spawner : EnforcersNpcSpawners):
                Spawner.Enable()
        else:
            for (Spawner : EnforcersNpcSpawners):
                Spawner.Disable()

        if (CountHumansOnFaction(faction_id.Rats) < MinPlayersPerTeamBeforeNpcFill):
            for (Spawner : RatsNpcSpawners):
                Spawner.Enable()
        else:
            for (Spawner : RatsNpcSpawners):
                Spawner.Disable()

    DisableAllNpcSpawners<private>() : void =
        for (Spawner : EnforcersNpcSpawners):
            Spawner.Disable()
        for (Spawner : RatsNpcSpawners):
            Spawner.Disable()

    TeleportAllPlayersToPrimer<private>() : void =
        for (Player -> State : PlayerStates):
            if (State.Faction = faction_id.Enforcers):
                EnforcersPrimerTeleporter.Teleport(Player)
            else:
                RatsPrimerTeleporter.Teleport(Player)

    TeleportAllPlayersToGetaway<private>() : void =
        for (Player -> State : PlayerStates):
            if (State.Faction = faction_id.Enforcers):
                EnforcersGetawayTeleporter.Teleport(Player)
            else:
                RatsGetawayTeleporter.Teleport(Player)

    ApplyOnFootCameraToAll<private>() : void =
        if (CamCtrl := MaybeCameraController?):
            for (Player -> State : PlayerStates):
                CamCtrl.ApplyOnFootCamera(Player, State)

    AwardFactionPoints<private>(TargetFaction : faction_id, Points : int) : void =
        if (TargetFaction = faction_id.Enforcers):
            set Snapshot.EnforcersScore += Points
            ScoreManagerEnforcers.SetScoreAward(Points)
            ScoreManagerEnforcers.Activate()
        else if (TargetFaction = faction_id.Rats):
            set Snapshot.RatsScore += Points
            ScoreManagerRats.SetScoreAward(Points)
            ScoreManagerRats.Activate()

    RefreshAllHud<private>() : void =
        for (Player -> State : PlayerStates):
            UIController.RefreshHud(Player, Snapshot, State)

    ResetPhaseDevicesForStart<private>() : void =
        PrimerCaptureObjective.Disable()
        ExtractionZone.Disable()
        DisableAllNpcSpawners()

    CleanupBeforeRoundEnd<private>() : void =
        PrimerCaptureObjective.Disable()
        ExtractionZone.Disable()
        DisableAllNpcSpawners()
        for (Spawner : GetawayVehicles):
            Spawner.DestroyVehicle()
        if (CamCtrl := MaybeCameraController?):
            CamCtrl.ResetAllCameras(PlayerStates)
        UIController.ResetAllUI(GetPlayspace().GetPlayers())
