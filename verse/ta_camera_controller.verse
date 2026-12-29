# Target Acquisition — Fortnite Edition
# File: ta_camera_controller.verse
# Track: Systems (Verse + Switch)
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.
#
# Verified Epic Constraint:
#   gameplay_camera_first_person_device does NOT support driving vehicles and
#   reverts players to third-person on entry. Slice 1 keeps EnableFirstPersonProof
#   = false (Stock Third-Person) until Milestone 1B passes on 2 clients.

using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Simulation }

ta_camera_controller<public> := class:
    FirstPersonCamera<public> : gameplay_camera_first_person_device
    OverheadCommandCamera<public> : gameplay_camera_fixed_point_device
    Logger<public> : log
    var EnableFirstPersonProof<public> : logic = false
    var AllowOverheadWhileDriving<public> : logic = false

    # Applies the appropriate on-foot camera for a single agent without affecting others.
    ApplyOnFootCamera<public>(Agent : agent, State : player_match_state) : void =
        OverheadCommandCamera.RemoveFrom(Agent)
        set State.IsCommandOpen = false
        if (EnableFirstPersonProof = true and State.InVehicle = false):
            FirstPersonCamera.AddTo(Agent)
            set State.ActiveCamera = camera_mode.FirstPersonOnFoot
        else:
            FirstPersonCamera.RemoveFrom(Agent)
            set State.ActiveCamera = camera_mode.StockThirdPerson

    # Always strip FP and overhead cameras when entering a native Fortnite vehicle.
    OnPlayerEnteredVehicle<public>(Agent : agent, State : player_match_state) : void =
        set State.InVehicle = true
        set State.IsCommandOpen = false
        FirstPersonCamera.RemoveFrom(Agent)
        OverheadCommandCamera.RemoveFrom(Agent)
        set State.ActiveCamera = camera_mode.StockThirdPerson
        Logger.Print("Camera: entered vehicle -> forced StockThirdPerson")

    # Restores on-foot camera policy when exiting a vehicle.
    OnPlayerExitedVehicle<public>(Agent : agent, State : player_match_state, Phase : match_phase) : void =
        set State.InVehicle = false
        if (State.IsCommandOpen = false):
            if (EnableFirstPersonProof = true and (Phase = match_phase.Primer or Phase = match_phase.VehicleTransition)):
                FirstPersonCamera.AddTo(Agent)
                set State.ActiveCamera = camera_mode.FirstPersonOnFoot
            else:
                FirstPersonCamera.RemoveFrom(Agent)
                set State.ActiveCamera = camera_mode.StockThirdPerson
        Logger.Print("Camera: exited vehicle -> restored on-foot mode")

    # Toggles live overhead command camera for one player without pausing multiplayer.
    # Returns true if the requested camera state was applied.
    SetOverheadCommand<public>(
        Agent : agent,
        State : player_match_state,
        Open : logic,
        Phase : match_phase
    ) : logic =
        if (Open = true):
            if (State.InVehicle = true and AllowOverheadWhileDriving = false):
                Logger.Print("Camera: blocked overhead command while driving")
                return false
            FirstPersonCamera.RemoveFrom(Agent)
            OverheadCommandCamera.AddTo(Agent)
            set State.IsCommandOpen = true
            set State.ActiveCamera = camera_mode.OverheadCommand
            return true
        else:
            OverheadCommandCamera.RemoveFrom(Agent)
            set State.IsCommandOpen = false
            if (EnableFirstPersonProof = true and State.InVehicle = false and (Phase = match_phase.Primer or Phase = match_phase.VehicleTransition)):
                FirstPersonCamera.AddTo(Agent)
                set State.ActiveCamera = camera_mode.FirstPersonOnFoot
            else:
                FirstPersonCamera.RemoveFrom(Agent)
                set State.ActiveCamera = camera_mode.StockThirdPerson
            return true

    # Clears both custom cameras from one player.
    ResetPlayerCamera<public>(Agent : agent, State : player_match_state) : void =
        FirstPersonCamera.RemoveFrom(Agent)
        OverheadCommandCamera.RemoveFrom(Agent)
        set State.IsCommandOpen = false
        set State.InVehicle = false
        set State.ActiveCamera = camera_mode.StockThirdPerson

    # Clears custom cameras globally at round reset.
    ResetAllCameras<public>(States : [player]player_match_state) : void =
        FirstPersonCamera.RemoveFromAll()
        OverheadCommandCamera.RemoveFromAll()
        for (TrackedPlayer -> State : States):
            set State.IsCommandOpen = false
            set State.InVehicle = false
            set State.ActiveCamera = camera_mode.StockThirdPerson
