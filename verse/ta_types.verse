# Target Acquisition — Fortnite Edition
# File: ta_types.verse
# Track: Systems (Verse + Switch)
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.

using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

# Dedicated diagnostic log channel for all Target Acquisition systems.
ta_log_channel<public> := class(log_channel){}

# Converts a runtime string into a Verse UI message.
StringToMessage<localizes><public>(Text : string) : message = "{Text}"

# Authoritative phase contract shared by full matches and standalone Getaway.
match_phase<public> := enum:
    Planning
    Primer
    VehicleTransition
    LinearGetaway
    Results

# Competing fictional factions.
faction_id<public> := enum:
    Unassigned
    Enforcers
    Rats

# Up to three logical sub-squads per faction (tracked in Verse; verify scale in playtests).
squad_id<public> := enum:
    Alpha
    Bravo
    Charlie

# Active camera mode per player (stock third-person is the Slice 1 safe baseline).
camera_mode<public> := enum:
    StockThirdPerson
    FirstPersonOnFoot
    OverheadCommand

# One-way branching point-to-point Getaway route selector (never circular laps).
route_branch<public> := enum:
    Undecided
    NorthExpress
    SouthIndustrial

# Coherent UI palette matching docs/ui-style-guide.md and docs/ui-samples.html.
ta_theme<public> := module:
    NeutralPanel<public>() : color = MakeColorFromHex("#0B0E14")
    NeutralSurface<public>() : color = MakeColorFromHex("#161B22")
    NeutralGreybox<public>() : color = MakeColorFromHex("#525B66")
    AmberInteractive<public>() : color = MakeColorFromHex("#D97706")
    CyanObjective<public>() : color = MakeColorFromHex("#7EC8E3")
    GoldObjective<public>() : color = MakeColorFromHex("#E5A93C")
    GreenTransition<public>() : color = MakeColorFromHex("#34D399")
    EnforcerAccent<public>() : color = MakeColorFromHex("#7EC8E3")
    RatAccent<public>() : color = MakeColorFromHex("#E5A93C")
    TextPrimary<public>() : color = MakeColorFromHex("#F1F5F9")
    TextMuted<public>() : color = MakeColorFromHex("#94A3B8")
    HairlineBorder<public>() : color = MakeColorFromHex("#334155")
    CornerTick<public>() : color = MakeColorFromHex("#F1F5F9")

# Data-driven scenario configuration exposed in UEFN Details panel.
scenario_config<public> := class<concrete>:
    @editable
    ScenarioId<public> : string = "sector_01_relay"

    @editable
    DisplayName<public> : string = "Relay Vault Breakout"

    @editable
    PrimerObjectiveLabel<public> : string = "Secure Relay Core"

    @editable
    GetawayDestinationLabel<public> : string = "Outer Dock Extraction"

    @editable
    PlanningSeconds<public> : float = 45.0

    @editable
    PrimerSeconds<public> : float = 210.0

    @editable
    TransitionSeconds<public> : float = 45.0

    @editable
    GetawaySeconds<public> : float = 240.0

    @editable
    ResultsSeconds<public> : float = 30.0

    @editable
    AllowStandaloneGetaway<public> : logic = true

# Per-player authoritative match state.
player_match_state<public> := class:
    var Faction<public> : faction_id = faction_id.Unassigned
    var Squad<public> : squad_id = squad_id.Alpha
    var ActiveCamera<public> : camera_mode = camera_mode.StockThirdPerson
    var InVehicle<public> : logic = false
    var IsCommandOpen<public> : logic = false
    var IsReady<public> : logic = false
    var PreferredBranch<public> : route_branch = route_branch.Undecided

# Single server-authoritative snapshot rendered across all 5 UI surfaces.
match_snapshot<public> := class:
    var Phase<public> : match_phase = match_phase.Planning
    var ScenarioId<public> : string = "sector_01_relay"
    var ScenarioName<public> : string = "Relay Vault Breakout"
    var RemainingSeconds<public> : int = 45
    var EnforcersScore<public> : int = 0
    var RatsScore<public> : int = 0
    var PrimerWinner<public> : faction_id = faction_id.Unassigned
    var MatchWinner<public> : faction_id = faction_id.Unassigned
    var ActiveBranch<public> : route_branch = route_branch.Undecided
    var EnforcerCallout<public> : string = "Hold the Primer sector."
    var RatCallout<public> : string = "Secure the Primer objective."
    var StatusLine<public> : string = "Planning open — pick faction, squad, and ready up."
    var IsStandaloneGetaway<public> : logic = false

# Event payload wrappers for clean decoupling between UI and Match Director.
faction_choice<public> := class:
    Player<public> : player
    Faction<public> : faction_id

squad_choice<public> := class:
    Player<public> : player
    Squad<public> : squad_id

branch_choice<public> := class:
    Player<public> : player
    Branch<public> : route_branch

command_callout<public> := class:
    Player<public> : player
    CalloutText<public> : string

# Formatting helpers so UI labels stay uniform everywhere.
PhaseToLabel<public>(Phase : match_phase) : string =
    case(Phase):
        match_phase.Planning => "PLANNING"
        match_phase.Primer => "TACTICAL PRIMER"
        match_phase.VehicleTransition => "VEHICLE TRANSITION"
        match_phase.LinearGetaway => "LINEAR GETAWAY"
        match_phase.Results => "RESULTS"

FactionToLabel<public>(Faction : faction_id) : string =
    case(Faction):
        faction_id.Unassigned => "UNASSIGNED"
        faction_id.Enforcers => "ENFORCERS"
        faction_id.Rats => "RATS"

FactionAccent<public>(Faction : faction_id) : color =
    case(Faction):
        faction_id.Enforcers => ta_theme.EnforcerAccent()
        faction_id.Rats => ta_theme.RatAccent()
        faction_id.Unassigned => ta_theme.AmberInteractive()

SquadToLabel<public>(Squad : squad_id) : string =
    case(Squad):
        squad_id.Alpha => "ALPHA"
        squad_id.Bravo => "BRAVO"
        squad_id.Charlie => "CHARLIE"

BranchToLabel<public>(Branch : route_branch) : string =
    case(Branch):
        route_branch.Undecided => "UNDECIDED"
        route_branch.NorthExpress => "AVENUE NORTH"
        route_branch.SouthIndustrial => "CANAL SOUTH"

EnforcerStagingLabel<public>(Branch : route_branch) : string =
    case(Branch):
        route_branch.Undecided => "UNASSIGNED"
        route_branch.NorthExpress => "NORTH ENTRY"
        route_branch.SouthIndustrial => "SOUTH PERIMETER"

RatStagingLabel<public>(Branch : route_branch) : string =
    case(Branch):
        route_branch.Undecided => "UNASSIGNED"
        route_branch.NorthExpress => "WEST LOADING DOCK"
        route_branch.SouthIndustrial => "EAST ALLEY GARAGE"

StagingPlanLabel<public>(Faction : faction_id, Branch : route_branch) : string =
    if (Faction = faction_id.Enforcers):
        return EnforcerStagingLabel(Branch)
    return RatStagingLabel(Branch)
