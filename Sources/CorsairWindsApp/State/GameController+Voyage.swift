import Foundation
import CorsairWindsCore
import CorsairWindsMedia

public struct SailingVoyagePlan: Identifiable, Equatable {
    public let id: UUID
    public let originPortID: String
    public let destinationPortID: String
    public let route: [SeaWaypoint]
    public let ambushFraction: Double?
    public let isFortAssault: Bool

    public init(
        id: UUID = UUID(),
        originPortID: String,
        destinationPortID: String,
        route: [SeaWaypoint],
        ambushFraction: Double?,
        isFortAssault: Bool
    ) {
        self.id = id
        self.originPortID = originPortID
        self.destinationPortID = destinationPortID
        self.route = route
        self.ambushFraction = ambushFraction
        self.isFortAssault = isFortAssault
    }
}

public struct PendingEncounterAlert: Equatable {
    public let title: String
    public let subtitle: String
    public let enemyNames: [String]
    public let isFortAssault: Bool
}

@MainActor
public extension GameController {
    func sail(to destinationPortID: String) {
        guard let current = state,
              current.combat == nil,
              !isSailingAnimationActive,
              pendingEncounter == nil,
              destinationPortID != current.currentPortID else { return }

        activeBuildingModal = nil
        activeDrawerTab = nil
        workspaceMode = .seaChart
        if current.difficulty.autosaves { persistCurrentState() }

        var nextState = current
        guard let outcome = VoyageEngine.startVoyage(to: destinationPortID, state: &nextState, rng: &rng) else { return }

        let route = SeaRoutePlanner.curvedRoute(from: current.currentPortID, to: destinationPortID)
        let isFort = nextState.combat?.isFortAssault == true
        let ambushFrac: Double?
        if outcome.triggeredCombat {
            ambushFrac = isFort ? 0.86 : (0.46 + rng.nextDouble() * 0.22)
        } else {
            ambushFrac = nil
        }

        stagedVoyageState = nextState
        stagedVoyageOutcome = outcome
        isSailingAnimationActive = true
        sailingPlan = SailingVoyagePlan(
            originPortID: current.currentPortID,
            destinationPortID: destinationPortID,
            route: route,
            ambushFraction: ambushFrac,
            isFortAssault: isFort
        )
    }

    func handleAmbushSignalReached() {
        guard let nextState = stagedVoyageState, let combat = nextState.combat else {
            isSailingAnimationActive = false
            sailingPlan = nil
            return
        }
        SoundEngine.shared.play(.cannonFire)
        let destName = PortCatalog.definition(for: combat.targetPortID ?? nextState.currentPortID).name
        let count = combat.enemies.count
        let nemesisSpec = combat.linkedQuestID.flatMap { qid in
            nextState.activeQuests.first(where: { $0.id == qid })?.nemesisSpec
        }
        let alertTitle: String
        let subtitle: String
        if let spec = nemesisSpec {
            alertTitle = "Nemesis Sighted! \(spec.flagshipName)!"
            subtitle = "\(spec.commanderName) hails your deck via speaking-trumpet: \"\(spec.hailQuote)\""
        } else if combat.enemies.contains(where: { $0.id == CompassEngine.galleonID }) {
            alertTitle = "Spanish Silver Fleet!"
            subtitle = "A silver galleon rides at anchor off \(destName) under two brig escorts. Strike now and her strongroom is yours."
        } else if let house = EmpireEngine.privateerHouse(of: combat) {
            alertTitle = combat.title
            subtitle = "Privateers flying \(house.displayName) colors close on you off \(destName). Sink them and the house pays the bounty."
        } else if combat.isFortAssault {
            alertTitle = "Pirate Fortress Ahead!"
            subtitle = "The pirate garrison of \(destName) has spotted your sails and opened battery ports! Lock onto a target once battle begins."
        } else {
            alertTitle = "Sail Ho! Pirate Ambush!"
            subtitle = "Sail ho! \(count) hostile pirate \(count == 1 ? "vessel closes" : "vessels close") off your bow. Click a ship in combat to lock target before firing!"
        }
        pendingEncounter = PendingEncounterAlert(
            title: alertTitle,
            subtitle: subtitle,
            enemyNames: combat.enemies.map(\.name),
            isFortAssault: combat.isFortAssault
        )
    }

    func confirmEnterCombat() {
        guard var nextState = stagedVoyageState, let outcome = stagedVoyageOutcome else {
            pendingEncounter = nil
            isSailingAnimationActive = false
            sailingPlan = nil
            return
        }
        pendingEncounter = nil
        isSailingAnimationActive = false
        sailingPlan = nil
        stagedVoyageState = nil
        stagedVoyageOutcome = nil

        if let combat = nextState.combat {
            let destName = PortCatalog.definition(for: combat.targetPortID ?? nextState.currentPortID).name
            let logMsg = combat.isFortAssault
                ? "Approached \(destName) fortress batteries for an assault."
                : "Encountered pirates on the way to \(destName)."
            nextState.eventLog.insert(
                GameLogEntry(week: nextState.totalWeeks, title: combat.isFortAssault ? "Fortress Sighted" : "Pirates!", message: logMsg, category: .combat),
                at: 0
            )
        }

        state = nextState
        // Save at the start of the fight so quitting mid-combat cannot undo the ambush in ironman.
        if nextState.difficulty.autosaves { persistCurrentState() }
        if let storm = outcome.stormMessage {
            SoundEngine.shared.play(.stormThunder)
            showToast(title: "Tropical Squall!", message: storm, isWarning: true)
        }
        SoundEngine.shared.play(.cannonFire)
        syncMusicTrack()
    }

    func finishSailingAnimation(to destinationPortID: String) {
        isSailingAnimationActive = false
        sailingPlan = nil
        guard let nextState = stagedVoyageState, let outcome = stagedVoyageOutcome else { return }
        stagedVoyageState = nil
        stagedVoyageOutcome = nil
        state = nextState

        if let storm = outcome.stormMessage {
            SoundEngine.shared.play(.stormThunder)
            showToast(title: "Tropical Squall!", message: storm, isWarning: true)
        }
        workspaceMode = .portHarbor
        SoundEngine.shared.play(.shipBell)
        if let customs = outcome.customsMessage {
            SoundEngine.shared.play(.errorBuzz)
            showToast(title: "Customs Seizure!", message: customs, isWarning: true)
        } else if !outcome.monthlyNotes.isEmpty {
            showToast(title: "Voyage Ledger", message: outcome.monthlyNotes.joined(separator: " "))
        }
        if !(nextState.currentPort?.hasBuilding(selectedBuilding) ?? false) {
            selectedBuilding = nextState.currentPort?.buildings.first ?? .marketplace
        }
        if nextState.isVictory { recordVictoryMeta(for: nextState) }
        if nextState.difficulty.autosaves { persistCurrentState() }
    }
}
