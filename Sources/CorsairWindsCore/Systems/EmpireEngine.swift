import Foundation

/// Free Trade late game: port charters (shares), dividends and the Lord of the Caribbean goal.
public enum EmpireEngine {
    static let dividendRate = 0.004
    static let sellBackRate = 0.7
    static let buyoutMultiplier = 2
    static let perksShareCount = 3

    public static func isActive(_ state: GameState) -> Bool { state.mode == .freeTrade }

    /// Ports whose charters can be traded: active and not pirate-held.
    public static func charterPortIDs(_ state: GameState) -> [String] {
        state.activePortIDs.filter { state.ports[$0]?.isPirateHeld == false }
    }

    /// Port size comes from its harbor dues: dearer harbors are the bigger ports.
    public static func basePrice(for portID: String, state: GameState) -> Int {
        switch state.ports[portID]?.dockingFee ?? 40 {
        case ..<39: return 150_000
        case ..<53: return 300_000
        default: return 500_000
        }
    }

    public static func sharePrice(for portID: String, state: GameState) -> Int {
        let sold = state.empire.charter(for: portID).soldShares
        return Int((Double(basePrice(for: portID, state: state)) * (1 + 0.12 * Double(sold))).rounded())
    }

    public static func weeklyDividendPerShare(for portID: String, state: GameState) -> Int {
        Int((Double(sharePrice(for: portID, state: state)) * dividendRate).rounded())
    }

    /// Raids, blockades and war shut the exchange: no dividends that week.
    public static func isDisrupted(_ portID: String, state: GameState) -> Bool {
        [.hurricane, .blockade, .navalWar].contains(state.ports[portID]?.activeEvent ?? .none)
    }

    public static func majorityPortIDs(_ state: GameState) -> [String] {
        state.empire.charters.filter(\.value.playerHasMajority).map(\.key).sorted()
    }

    public static func lordMajorityGoal(_ state: GameState) -> Int {
        max(4, Int((Double(charterPortIDs(state).count) * 0.6).rounded(.up)))
    }

    public static func waivesDockingFee(at portID: String, state: GameState) -> Bool {
        state.empire.charter(for: portID).playerShares >= perksShareCount
    }

    /// Equilibrium stock multiplier for a port's export goods: +5% per player share once 3+ are held.
    static func exportStockBoost(for portID: String, state: GameState) -> Double {
        let shares = state.empire.charter(for: portID).playerShares
        return shares >= perksShareCount ? 1.0 + 0.05 * Double(shares) : 1.0
    }

    /// Shares at 70% of current price plus convoy ships at half their price.
    static func assetValue(of state: GameState) -> Int {
        let shares = state.empire.charters.reduce(0) { acc, pair in
            acc + Int(Double(pair.value.playerShares * sharePrice(for: pair.key, state: state)) * sellBackRate)
        }
        return shares + state.empire.convoys.reduce(0) { $0 + $1.shipClass.basePrice / 2 }
    }

    public static func buyShare(state: inout GameState) throws {
        let portID = try tradablePort(state)
        guard state.empire.charter(for: portID).freeShares > 0 else { throw EmpireError.noFreeShares }
        let price = sharePrice(for: portID, state: state)
        guard state.gold >= price else { throw EmpireError.insufficientGold }
        state.gold -= price
        state.empire.charters[portID, default: PortCharter()].playerShares += 1
        logCharter("Charter Share Bought", "Bought a share of \(portName(portID)) for \(price)g.", state: &state)
        checkLordVictory(state: &state)
    }

    public static func buyOutShare(state: inout GameState) throws {
        let portID = try tradablePort(state)
        let charter = state.empire.charter(for: portID)
        guard charter.freeShares == 0, let house = charter.buyoutTarget else { throw EmpireError.noBuyoutTarget }
        let cost = sharePrice(for: portID, state: state) * buyoutMultiplier
        guard state.gold >= cost else { throw EmpireError.insufficientGold }
        state.gold -= cost
        state.empire.treasuries[house, default: 0] += cost
        state.empire.charters[portID]?.houseShares[house, default: 0] -= 1
        state.empire.charters[portID]?.playerShares += 1
        logCharter("Charter Buyout", "Bought out a \(house.displayName) share of \(portName(portID)) for \(cost)g.", state: &state)
        checkLordVictory(state: &state)
    }

    public static func sellShare(state: inout GameState) throws {
        let portID = try tradablePort(state)
        guard state.empire.charter(for: portID).playerShares > 0 else { throw EmpireError.noSharesOwned }
        let payout = Int(Double(sharePrice(for: portID, state: state)) * sellBackRate)
        state.empire.charters[portID]?.playerShares -= 1
        state.gold += payout
        logCharter("Charter Share Sold", "Sold a share of \(portName(portID)) for \(payout)g.", state: &state)
    }

    /// Lord of the Caribbean: Free Trade (not the Compass loop) majority in 60% of charter ports, once.
    static func checkLordVictory(state: inout GameState) {
        guard isActive(state), state.compass == nil, !state.empire.lordDeclared else { return }
        guard majorityPortIDs(state).count >= lordMajorityGoal(state) else { return }
        state.empire.lordDeclared = true
        state.isVictory = true
        logCharter("Lord of the Caribbean", "Your charters command \(majorityPortIDs(state).count) harbors. The sea answers to you.", state: &state)
    }

    /// Runs once per voyage week, right after the markets tick. Returns notes for the voyage ledger.
    static func tickWeek(state: inout GameState, rng: inout SeededRandom) -> EmpireWeekReport {
        guard isActive(state) else { return EmpireWeekReport() }
        var report = EmpireWeekReport()
        for (portID, charter) in state.empire.charters where charter.playerShares > 0 && !isDisrupted(portID, state: state) {
            report.dividends += charter.playerShares * weeklyDividendPerShare(for: portID, state: state)
        }
        state.gold += report.dividends
        report.convoyNet = runConvoys(state: &state, rng: &rng)
        report.rivalMoves = runRivals(state: &state, rng: &rng)
        return report
    }

    static func tradablePort(_ state: GameState) throws -> String {
        guard isActive(state), state.ports[state.currentPortID]?.isPirateHeld == false else { throw EmpireError.unavailable }
        return state.currentPortID
    }

    static func portName(_ portID: String) -> String { PortCatalog.definition(for: portID).name }

    static func logCharter(_ title: String, _ message: String, state: inout GameState) {
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: title, message: message, category: .finance), at: 0)
    }
}

/// What the empire earned and what rivals did over the weeks of one voyage.
public struct EmpireWeekReport: Sendable, Equatable {
    public var dividends = 0
    public var convoyNet = 0
    public var rivalMoves: [String] = []

    public init() {}

    mutating func add(_ other: EmpireWeekReport) {
        dividends += other.dividends
        convoyNet += other.convoyNet
        rivalMoves += other.rivalMoves
    }

    /// One ledger line for the arrival toast, or nil when the empire did nothing.
    var summary: String? {
        guard dividends != 0 || convoyNet != 0 || !rivalMoves.isEmpty else { return nil }
        let money = "Empire: dividends +\(dividends)g, convoys \(convoyNet >= 0 ? "+" : "")\(convoyNet)g."
        return ([money] + rivalMoves).joined(separator: " ")
    }
}
