import Foundation

public struct VoyageOutcome: Sendable, Equatable {
    public let destinationPortID: String
    public let triggeredCombat: Bool
    public let stormMessage: String?
    public let customsMessage: String?
    public let monthlyNotes: [String]
    public let dockingFeePaid: Int
}

public enum VoyageEngine {
    public static func evasionProbability(for state: GameState) -> Double {
        let itemAvoid = state.ownedItems.contains(.seaMistTotem) ? 0.45 : 0.0
        let traitAvoid: Double
        switch state.ship.trait {
        case .evasiveManeuvers: traitAvoid = 0.35
        case .featherLight: traitAvoid = 0.25
        default: traitAvoid = 0.0
        }
        let combined = 1.0 - (1.0 - itemAvoid) * (1.0 - traitAvoid)
        return min(0.70, combined)
    }

    public static func startVoyage(
        to destinationPortID: String,
        state: inout GameState,
        rng: inout SeededRandom
    ) -> VoyageOutcome? {
        guard state.combat == nil,
              !state.isGameOver,
              destinationPortID != state.currentPortID,
              let destination = state.ports[destinationPortID] else {
            return nil
        }

        state.lastPortID = state.currentPortID
        state.pendingDestinationPortID = destinationPortID

        let weeksElapsed = PortCatalog.distance(from: state.currentPortID, to: destinationPortID) > 0.55 ? 2 : 1
        var monthlyNotes: [String] = []
        var empireReport = EmpireWeekReport()
        for _ in 0..<weeksElapsed {
            state.totalWeeks += 1
            EconomyEngine.tickWeeklyMarkets(state: &state, rng: &rng)
            empireReport.add(EmpireEngine.tickWeek(state: &state, rng: &rng))
            if state.totalWeeks % 4 == 0 {
                monthlyNotes.append(contentsOf: FinanceEngine.applyMonthlySettlement(state: &state, rng: &rng))
                ShipyardEngine.refreshOffers(state: &state, rng: &rng)
                refreshTraderOffers(state: &state, rng: &rng)
            }
        }

        if let summary = empireReport.summary {
            monthlyNotes.append(summary)
            state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Empire Ledger", message: summary, category: .finance), at: 0)
        }
        let stormMessage = resolveStormIfAny(state: &state, rng: &rng)

        if destination.isPirateHeld {
            let assault = CombatEngine.generateFortAssault(for: destinationPortID, state: state, rng: &rng)
            state.combat = assault
            return VoyageOutcome(
                destinationPortID: destinationPortID,
                triggeredCombat: true,
                stormMessage: stormMessage,
                customsMessage: nil,
                monthlyNotes: monthlyNotes,
                dockingFeePaid: 0
            )
        }

        if let fleet = CompassEngine.silverFleet(at: destinationPortID, state: state) {
            state.compass?.lootedFleetIDs.insert(fleet.id)
            state.combat = CombatEngine.generateSilverFleetBattle(for: fleet, state: state)
            return VoyageOutcome(
                destinationPortID: destinationPortID,
                triggeredCombat: true,
                stormMessage: stormMessage,
                customsMessage: nil,
                monthlyNotes: monthlyNotes,
                dockingFeePaid: 0
            )
        }

        if let nemesisQuest = state.activeQuests.first(where: { $0.kind == .huntNemesis && $0.progressCount < $0.requiredQuantity }),
           let spec = nemesisQuest.nemesisSpec,
           destinationPortID == nemesisQuest.targetPortID || rng.chance(0.55) {
            state.combat = CombatEngine.generateNemesisBattle(for: nemesisQuest, spec: spec, destinationPortID: destinationPortID, state: state, rng: &rng)
            return VoyageOutcome(
                destinationPortID: destinationPortID,
                triggeredCombat: true,
                stormMessage: stormMessage,
                customsMessage: nil,
                monthlyNotes: monthlyNotes,
                dockingFeePaid: 0
            )
        }

        if let house = EmpireEngine.privateerHouse(at: destinationPortID, state: state), rng.chance(EmpireEngine.privateerChance) {
            state.combat = CombatEngine.generatePrivateerBattle(for: house, state: state)
            return VoyageOutcome(
                destinationPortID: destinationPortID,
                triggeredCombat: true,
                stormMessage: stormMessage,
                customsMessage: nil,
                monthlyNotes: monthlyNotes,
                dockingFeePaid: 0
            )
        }

        let baseAmbush = min(0.42, 0.20 + Double(state.ship.usedCargoSlots) * 0.0005 + Double(state.ship.shipClass.tierIndex) * 0.025)
        let effectiveAmbush = baseAmbush * (1.0 - evasionProbability(for: state))
        if rng.chance(effectiveAmbush) {
            state.combat = CombatEngine.generatePirateAmbush(state: state, rng: &rng)
            return VoyageOutcome(
                destinationPortID: destinationPortID,
                triggeredCombat: true,
                stormMessage: stormMessage,
                customsMessage: nil,
                monthlyNotes: monthlyNotes,
                dockingFeePaid: 0
            )
        }

        return completeArrival(
            at: destinationPortID,
            stormMessage: stormMessage,
            monthlyNotes: monthlyNotes,
            state: &state,
            rng: &rng
        )
    }

    public static func completeArrival(
        at destinationPortID: String,
        stormMessage: String? = nil,
        monthlyNotes: [String] = [],
        fromCombat: Bool = false,
        state: inout GameState,
        rng: inout SeededRandom
    ) -> VoyageOutcome {
        state.currentPortID = destinationPortID
        state.pendingDestinationPortID = nil

        let baseFee = state.ports[destinationPortID]?.dockingFee ?? 40
        let discountedFee = max(5, Int((Double(baseFee) * StoryEngine.dockingFeeMultiplier(for: state)).rounded()))
        let fee = EmpireEngine.waivesDockingFee(at: destinationPortID, state: state) ? 0 : min(state.gold, discountedFee)
        state.gold -= fee

        let customs = EconomyEngine.runCustomsInspection(state: &state, rng: &rng)
        QuestEngine.refreshSideTaskIfNeeded(for: destinationPortID, state: &state, rng: &rng)
        QuestEngine.evaluatePassiveQuests(state: &state)

        let portName = PortCatalog.definition(for: destinationPortID).name
        state.eventLog.insert(
            GameLogEntry(week: state.totalWeeks, title: "Docked at \(portName)", message: "Paid \(fee)g harbor dues.", category: .voyage),
            at: 0
        )
        trimLog(&state)
        checkBankruptcy(&state)
        CompassEngine.recordArrival(at: destinationPortID, state: &state)
        CompassEngine.checkLoopEnd(state: &state)
        EmpireEngine.checkLordVictory(state: &state)
        StoryHarborEncounters.triggerOnArrivalIfEligible(at: destinationPortID, fromCombat: fromCombat, state: &state, rng: &rng)

        return VoyageOutcome(
            destinationPortID: destinationPortID,
            triggeredCombat: false,
            stormMessage: stormMessage,
            customsMessage: customs,
            monthlyNotes: monthlyNotes,
            dockingFeePaid: fee
        )
    }

    public static func refreshTraderOffers(state: inout GameState, rng: inout SeededRandom) {
        let unowned = ItemCatalog.traderItems.filter { !state.ownedItems.contains($0.id) }
        for portID in state.activePortIDs {
            guard var port = state.ports[portID], port.hasBuilding(.alehouse), !port.isPirateHeld else { continue }
            if !unowned.isEmpty && rng.chance(0.45) {
                port.traderItemOffer = unowned[rng.nextInt(in: 0...(unowned.count - 1))].id
            } else {
                port.traderItemOffer = nil
            }
            state.ports[portID] = port
        }
    }

    private static func resolveStormIfAny(state: inout GameState, rng: inout SeededRandom) -> String? {
        guard !state.ownedItems.contains(.marinersAstrolabe) else { return nil }
        let stormChance = state.ship.trait == .featherLight ? 0.16 : 0.09
        guard rng.chance(stormChance) else { return nil }

        let maxHP = state.ship.maxHull(with: state.ownedItems)
        let dmg = max(2, Int((Double(maxHP) * (0.06 + rng.nextDouble() * 0.08)).rounded()))
        state.ship.currentHull = max(1, state.ship.currentHull - dmg)
        let msg = "A fierce Caribbean squall battered your sails, dealing \(dmg) hull damage!"
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Tropical Squall", message: msg, category: .voyage), at: 0)
        return msg
    }

    private static func trimLog(_ state: inout GameState) {
        if state.eventLog.count > 60 {
            state.eventLog = Array(state.eventLog.prefix(60))
        }
    }

    private static func checkBankruptcy(_ state: inout GameState) {
        let totalLiquid = state.gold + state.bankBalance
        let cargoCount = state.ship.usedCargoSlots
        if totalLiquid == 0 && cargoCount == 0 && state.debt > max(200_000, state.ship.shipClass.basePrice * 3) {
            state.isGameOver = true
            state.gameOverReason = "Creditors seized your vessel and revoked your trading charter."
        }
    }
}
