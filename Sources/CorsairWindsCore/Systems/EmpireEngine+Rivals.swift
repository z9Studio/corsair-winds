import Foundation

/// Rival merchant houses: rubber-band income, weekly share buying, buyouts and privateers.
extension EmpireEngine {
    static let privateerChance = 0.12

    static func runRivals(state: inout GameState, rng: inout SeededRandom) -> [String] {
        let worth = max(0, state.netWorth)
        var moves: [String] = []
        for house in MerchantHouse.allCases {
            var income = 20_000 + Int(Double(worth) * 0.003)
            for (portID, charter) in state.empire.charters where !isDisrupted(portID, state: state) {
                income += charter.shares(of: house) * weeklyDividendPerShare(for: portID, state: state)
            }
            state.empire.treasuries[house, default: 0] += income
            if let move = rivalBuy(house, state: &state, rng: &rng) { moves.append(move) }
        }
        return moves
    }

    /// Targets ports where the player holds shares without a majority, else the richest open charter.
    static func rivalBuy(_ house: MerchantHouse, state: inout GameState, rng: inout SeededRandom) -> String? {
        let ports = charterPortIDs(state)
        let contested = ports.filter {
            let charter = state.empire.charter(for: $0)
            return charter.playerShares > 0 && !charter.playerHasMajority
        }
        let open = ports.filter { state.empire.charter(for: $0).freeShares > 0 }
        guard let portID = richest(contested.isEmpty ? open : contested, state: state, rng: &rng) else { return nil }
        let buyout = state.empire.charter(for: portID).freeShares == 0
        let cost = sharePrice(for: portID, state: state) * (buyout ? buyoutMultiplier : 1)
        guard state.empire.treasuries[house, default: 0] >= cost else { return nil }

        state.empire.treasuries[house, default: 0] -= cost
        state.empire.charters[portID, default: PortCharter()].houseShares[house, default: 0] += 1
        let message: String
        if buyout {
            state.empire.charters[portID]?.playerShares -= 1
            state.gold += cost
            message = "\(house.displayName) bought out your share in \(portName(portID)) for \(cost)g."
        } else {
            message = "\(house.displayName) bought a share of \(portName(portID))."
        }
        logCharter(buyout ? "Charter Buyout" : "Rival Move", message, state: &state)
        return message
    }

    /// Highest dividend means highest share price; ties are broken with the game rng.
    private static func richest(_ portIDs: [String], state: GameState, rng: inout SeededRandom) -> String? {
        guard let best = portIDs.map({ sharePrice(for: $0, state: state) }).max() else { return nil }
        let top = portIDs.filter { sharePrice(for: $0, state: state) == best }
        return top[rng.nextInt(in: 0...(top.count - 1))]
    }

    /// Rivals holding 3+ shares in a port each push the convoy raid chance up.
    static func rivalsEntrenched(in portIDs: [String], state: GameState) -> Int {
        MerchantHouse.allCases.filter { house in
            portIDs.contains { state.empire.charter(for: $0).shares(of: house) >= perksShareCount }
        }.count
    }

    /// The house whose privateers guard this port, if any holds 3+ shares there.
    public static func privateerHouse(at portID: String, state: GameState) -> MerchantHouse? {
        guard isActive(state) else { return nil }
        let charter = state.empire.charter(for: portID)
        return MerchantHouse.allCases
            .filter { charter.shares(of: $0) >= perksShareCount }
            .max { charter.shares(of: $0) < charter.shares(of: $1) }
    }

    public static func privateerHouse(of combat: CombatState) -> MerchantHouse? {
        MerchantHouse.allCases.first { house in combat.enemies.contains { $0.id.hasPrefix("privateer_\(house.rawValue)_") } }
    }

    /// The bounty paid for beating a privateer comes out of its house's treasury.
    static func claimPrivateerBounty(from combat: CombatState, state: inout GameState) {
        guard combat.playerWon, let house = privateerHouse(of: combat) else { return }
        state.empire.treasuries[house] = max(0, state.empire.treasuries[house, default: 0] - combat.totalBounty)
        logCharter("Privateer Sunk", "\(house.displayName) paid \(combat.totalBounty)g for its lost privateers.", state: &state)
    }
}

extension CombatEngine {
    /// A house privateer squadron scaled to the player's ship tier; its bounty is the house's war chest.
    public static func generatePrivateerBattle(for house: MerchantHouse, state: GameState) -> CombatState {
        let tier = state.ship.shipClass.tierIndex
        let treasury = state.empire.treasuries[house, default: 0]
        let bounty = min(treasury, 50_000 + treasury / 10)
        let enemies = (0..<min(3, 1 + tier / 2)).map { idx in
            EnemyVessel(
                id: "privateer_\(house.rawValue)_\(idx)", name: "\(house.displayName) Raider \(idx + 1)",
                kind: tier >= 4 && idx == 0 ? .pirateGalleon : .pirateBrig,
                maxHull: 60 + tier * 25, guns: 6 + tier * 2, reloadSeconds: 3.0,
                bounty: idx == 0 ? bounty : 0, slotIndex: idx
            )
        }
        return CombatState(title: "\(house.displayName) Privateers", isFortAssault: false, targetPortID: state.pendingDestinationPortID, enemies: enemies, playerReloadSeconds: state.ship.reloadSeconds, playerCannonCount: state.ship.cannons)
    }
}
