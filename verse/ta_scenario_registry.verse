# Target Acquisition — Fortnite Edition
# File: ta_scenario_registry.verse
# Track: Systems (Verse + Switch)
# NOTE: Authored in a remote Linux environment without UEFN installed.
#       Requires compilation via "Verse -> Build Verse Code" in UEFN on Windows PC.

using { /Verse.org/Random }

# Data-driven registry that avoids back-to-back scenario repeats when multiple
# scenarios are available.
ta_scenario_registry<public> := class:
    var LastScenarioId<private> : string = ""

    # Original fictional default scenarios so the slice runs even before
    # custom scenarios are added in the UEFN Details panel.
    BuildDefaultScenarios<public>() : []scenario_config =
        array:
            scenario_config:
                ScenarioId := "sector_01_relay"
                DisplayName := "Relay Vault Breakout"
                PrimerObjectiveLabel := "Secure Relay Core"
                GetawayDestinationLabel := "Outer Dock Extraction"
                PlanningSeconds := 45.0
                PrimerSeconds := 210.0
                TransitionSeconds := 45.0
                GetawaySeconds := 240.0
                ResultsSeconds := 30.0
                AllowStandaloneGetaway := true
            scenario_config:
                ScenarioId := "sector_02_depot"
                DisplayName := "Dockyard Signal Heist"
                PrimerObjectiveLabel := "Capture Signal Node"
                GetawayDestinationLabel := "East Bridge Extraction"
                PlanningSeconds := 45.0
                PrimerSeconds := 210.0
                TransitionSeconds := 45.0
                GetawaySeconds := 240.0
                ResultsSeconds := 30.0
                AllowStandaloneGetaway := true

    # Selects the next scenario while filtering out LastScenarioId whenever
    # more than one eligible scenario exists.
    SelectNextScenario<public>(
        ConfiguredScenarios : []scenario_config,
        RequireStandaloneGetaway : logic
    ) : scenario_config =
        var SourcePool : []scenario_config = ConfiguredScenarios
        if (SourcePool.Length = 0):
            set SourcePool = BuildDefaultScenarios()

        var Eligible : []scenario_config = array{}
        for (Candidate : SourcePool):
            if (RequireStandaloneGetaway = false or Candidate.AllowStandaloneGetaway = true):
                set Eligible += array{Candidate}

        if (Eligible.Length = 0):
            set Eligible = BuildDefaultScenarios()

        var NonRepeating : []scenario_config = array{}
        for (Candidate : Eligible):
            if (Candidate.ScenarioId <> LastScenarioId):
                set NonRepeating += array{Candidate}

        var FinalPool : []scenario_config = Eligible
        if (NonRepeating.Length > 0):
            set FinalPool = NonRepeating

        var Selected : scenario_config = scenario_config{}
        if (FinalPool.Length > 0):
            PickedIndex := GetRandomInt(0, FinalPool.Length - 1)
            if (Candidate := FinalPool[PickedIndex]):
                set Selected = Candidate

        set LastScenarioId = Selected.ScenarioId
        return Selected
