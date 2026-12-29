# Target Acquisition — Fortnite Edition
# File: ta_camera_proof_device.verse
# Track: Systems (Verse + Switch) / QA (Glitch)
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.
#
# Milestone 1B isolated proof harness for 2 independent Fortnite clients:
# verifies toggling First-Person on-foot <-> Stock Third-Person driving,
# exit restoration, simultaneous enter/exit, and round reset cleanup.

using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }

camera_proof_player_state<private> := class:
    var WantsFirstPerson : logic = false
    var InVehicle : logic = false

ta_camera_proof_device<public> := class(creative_device):
    Logger<private> : log = log{Channel := ta_log_channel}

    @editable
    FirstPersonCamera<public> : gameplay_camera_first_person_device = gameplay_camera_first_person_device{}

    @editable
    TestVehicles<public> : []vehicle_spawner_device = array{}

    @editable
    ToggleFirstPersonTrigger<public> : input_trigger_device = input_trigger_device{}

    @editable
    RoundResetButton<public> : button_device = button_device{}

    @editable
    RoundSettings<public> : round_settings_device = round_settings_device{}

    var States<private> : [player]camera_proof_player_state = map{}
    var DebugCanvasByPlayer<private> : [player]?canvas = map{}
    var DebugTextByPlayer<private> : [player]text_block = map{}

    OnBegin<override>()<suspends> : void =
        Playspace := GetPlayspace()
        Playspace.PlayerAddedEvent().Subscribe(OnPlayerJoined)
        Playspace.PlayerRemovedEvent().Subscribe(OnPlayerLeft)

        ToggleFirstPersonTrigger.PressedEvent.Subscribe(OnToggleFirstPersonPressed)
        RoundResetButton.InteractedWithEvent.Subscribe(OnRoundResetPressed)

        for (Spawner : TestVehicles):
            Spawner.AgentEntersVehicleEvent.Subscribe(OnAgentEnteredVehicle)
            Spawner.AgentExitsVehicleEvent.Subscribe(OnAgentExitedVehicle)

        for (Player : Playspace.GetPlayers()):
            RegisterProofPlayer(Player)

        Logger.Print("CameraProof: ready for 2-client tests CAM-01 through CAM-06")

    OnPlayerJoined<private>(Player : player) : void =
        RegisterProofPlayer(Player)

    OnPlayerLeft<private>(Player : player) : void =
        ToggleFirstPersonTrigger.Unregister(Player)
        FirstPersonCamera.RemoveFrom(Player)
        if (PlayerUI := GetPlayerUI[Player], MaybeCanvas := DebugCanvasByPlayer[Player], ActiveCanvas := MaybeCanvas?):
            PlayerUI.RemoveWidget(ActiveCanvas)
        if (set DebugCanvasByPlayer[Player] = false) {}

    RegisterProofPlayer<private>(Player : player) : void =
        if (not States[Player]):
            NewState := camera_proof_player_state{}
            if (set States[Player] = NewState) {}
        ToggleFirstPersonTrigger.Register(Player)
        EnsureDebugStrip(Player)
        UpdateDebugStrip(Player)

    OnToggleFirstPersonPressed<private>(Agent : agent) : void =
        if (Player := player[Agent], State := States[Player]):
            NewPref := if (State.WantsFirstPerson = true) then false else true
            set State.WantsFirstPerson = NewPref
            ApplyCameraPolicy(Agent, State)
            UpdateDebugStrip(Player)
            PrefLabel := if (NewPref = true) then "FP_ON" else "FP_OFF"
            Logger.Print("CameraProof: toggled preference -> {PrefLabel}")

    OnAgentEnteredVehicle<private>(Agent : agent) : void =
        if (Player := player[Agent], State := States[Player]):
            set State.InVehicle = true
            FirstPersonCamera.RemoveFrom(Agent)
            UpdateDebugStrip(Player)
            Logger.Print("CameraProof: entered vehicle -> removed FP camera (native 3P)")

    OnAgentExitedVehicle<private>(Agent : agent) : void =
        if (Player := player[Agent], State := States[Player]):
            set State.InVehicle = false
            ApplyCameraPolicy(Agent, State)
            UpdateDebugStrip(Player)
            Logger.Print("CameraProof: exited vehicle -> reapplied camera policy")

    OnRoundResetPressed<private>(Agent : agent) : void =
        Logger.Print("CameraProof: round reset pressed -> clearing all FP cameras and vehicles")
        FirstPersonCamera.RemoveFromAll()
        for (Spawner : TestVehicles):
            Spawner.DestroyVehicle()
        for (Player -> State : States):
            set State.WantsFirstPerson = false
            set State.InVehicle = false
            if (PlayerUI := GetPlayerUI[Player], MaybeCanvas := DebugCanvasByPlayer[Player], ActiveCanvas := MaybeCanvas?):
                PlayerUI.RemoveWidget(ActiveCanvas)
            if (set DebugCanvasByPlayer[Player] = false) {}
        RoundSettings.EndRound(Agent)

    ApplyCameraPolicy<private>(Agent : agent, State : camera_proof_player_state) : void =
        if (State.WantsFirstPerson = true and State.InVehicle = false):
            FirstPersonCamera.AddTo(Agent)
        else:
            FirstPersonCamera.RemoveFrom(Agent)

    EnsureDebugStrip<private>(Player : player) : void =
        if (Existing := DebugCanvasByPlayer[Player], Existing?):
            return
        if (PlayerUI := GetPlayerUI[Player]):
            DebugText := text_block:
                DefaultText := StringToMessage("CLIENT FP PROOF | PREF: 3P | VEHICLE: NO")
                DefaultTextColor := ta_theme.TextPrimary()
                DefaultTextSize := 14.0

            Strip := overlay:
                Slots := array:
                    overlay_slot:
                        HorizontalAlignment := horizontal_alignment.Fill
                        VerticalAlignment := vertical_alignment.Fill
                        Widget := color_block:
                            DefaultColor := ta_theme.NeutralPanel()
                            DefaultOpacity := 0.90
                            DefaultDesiredSize := vector2{X := 440.0, Y := 36.0}
                    overlay_slot:
                        HorizontalAlignment := horizontal_alignment.Center
                        VerticalAlignment := vertical_alignment.Center
                        Padding := margin{Top := 6.0, Left := 14.0, Right := 14.0, Bottom := 6.0}
                        Widget := DebugText

            Root := canvas:
                Slots := array:
                    canvas_slot:
                        Anchors := anchors{Minimum := vector2{X := 0.0, Y := 0.0}, Maximum := vector2{X := 0.0, Y := 0.0}}
                        Offsets := margin{Top := 16.0, Left := 16.0, Right := 0.0, Bottom := 0.0}
                        Alignment := vector2{X := 0.0, Y := 0.0}
                        SizeToContent := true
                        Widget := Strip

            PlayerUI.AddWidget(Root, player_ui_slot{InputMode := ui_input_mode.None})
            if (set DebugCanvasByPlayer[Player] = option{Root}) {}
            if (set DebugTextByPlayer[Player] = DebugText) {}

    UpdateDebugStrip<private>(Player : player) : void =
        if (State := States[Player], DebugText := DebugTextByPlayer[Player]):
            ModeText := if (State.WantsFirstPerson = true) then "FP" else "3P"
            VehText := if (State.InVehicle = true) then "YES (3P FORCED)" else "NO"
            DebugText.SetText(StringToMessage("CLIENT FP PROOF | PREF: {ModeText} | VEHICLE: {VehText}"))
