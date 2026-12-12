import Foundation

public enum TradeError: Error, LocalizedError, Equatable, Sendable {
    case portMissing
    case marketplaceUnavailable
    case commodityLocked
    case insufficientGold
    case insufficientCargoSpace
    case insufficientPortStock
    case insufficientCargoOwned
    case invalidQuantity

    public var errorDescription: String? {
        switch self {
        case .portMissing: return "Current port could not be found."
        case .marketplaceUnavailable: return "This port has no marketplace."
        case .commodityLocked: return "You do not yet hold a charter for this commodity."
        case .insufficientGold: return "Not enough gold to complete this purchase."
        case .insufficientCargoSpace: return "Not enough cargo space left in your hold."
        case .insufficientPortStock: return "The market does not have enough stock."
        case .insufficientCargoOwned: return "You do not carry that many crates."
        case .invalidQuantity: return "Quantity must be greater than zero."
        }
    }
}

public enum EconomyEngine {
    public static func initialMarket(
        for definition: PortDefinition,
        rng: inout SeededRandom
    ) -> [Commodity: PortMarketEntry] {
        var market: [Commodity: PortMarketEntry] = [:]
        for good in Commodity.allCases {
            let isContraband = good.canBeContraband && rng.chance(0.26)
            let stockRatio = definition.exports.contains(good)
                ? 0.85 + rng.nextDouble() * 0.45
                : (definition.imports.contains(good) ? 0.30 + rng.nextDouble() * 0.35 : 0.55 + rng.nextDouble() * 0.40)
            let maxStock = good.baseStock
            let stock = max(5, min(maxStock, Int((Double(maxStock) * stockRatio).rounded())))
            let price = computePrice(
                for: good,
                definition: definition,
                stock: stock,
                maxStock: maxStock,
                isContraband: isContraband,
                event: .none,
                noise: rng.nextDouble()
            )
            market[good] = PortMarketEntry(
                price: price,
                previousPrice: price,
                stock: stock,
                maxStock: maxStock,
                isContraband: isContraband
            )
        }
        return market
    }

    public static func tickWeeklyMarkets(state: inout GameState, rng: inout SeededRandom) {
        let followsChronicle = state.difficulty == .compassLoop
        if followsChronicle { ChronicleEngine.applyMarketEvents(state: &state) }
        for portID in state.activePortIDs {
            guard var port = state.ports[portID] else { continue }
            let def = PortCatalog.definition(for: portID)

            if followsChronicle {
                // Events already set from the chronicle above.
            } else if port.eventWeeksRemaining > 0 {
                port.eventWeeksRemaining -= 1
                if port.eventWeeksRemaining == 0 { port.activeEvent = .none }
            } else if !port.isPirateHeld && rng.chance(0.08) {
                let events: [RegionalEventKind] = [.hurricane, .blockade, .festival, .navalWar, .tradeBoom, .harvestSurplus]
                port.activeEvent = events[rng.nextInt(in: 0...(events.count - 1))]
                port.eventWeeksRemaining = rng.nextInt(in: 2...4)
            }

            for good in Commodity.allCases {
                guard var entry = port.market[good] else { continue }
                entry.previousPrice = entry.price
                let equilibrium = equilibriumStock(for: good, definition: def, event: port.activeEvent)
                let delta = Int((Double(equilibrium - entry.stock) * 0.32).rounded())
                let jitter = rng.nextInt(in: -8...8)
                entry.stock = max(4, min(entry.maxStock, entry.stock + delta + jitter))

                if good.canBeContraband && rng.chance(0.07) {
                    entry.isContraband.toggle()
                }
                entry.price = computePrice(
                    for: good,
                    definition: def,
                    stock: entry.stock,
                    maxStock: entry.maxStock,
                    isContraband: entry.isContraband,
                    event: port.activeEvent,
                    noise: rng.nextDouble()
                )
                port.market[good] = entry
            }
            state.ports[portID] = port
        }
    }

    public static func effectiveBuyPrice(state: GameState, commodity: Commodity, basePrice: Int) -> Int {
        let discount = state.ownedItems.contains(.solisCompass) ? 0.95 : 1.0
        return max(1, Int((Double(basePrice) * discount).rounded()))
    }

    public static func effectiveSellPrice(state: GameState, commodity: Commodity, basePrice: Int) -> Int {
        // Dealers pay 15% under the posted price, so a same-port buy/sell loop always loses even with every bonus.
        let bonus = 0.85 * (state.ownedItems.contains(.solisCompass) ? 1.05 : 1.0) * StoryEngine.sellPriceMultiplier(for: state)
        return max(1, Int((Double(basePrice) * bonus).rounded()))
    }

    @discardableResult
    public static func buy(
        commodity: Commodity,
        quantity: Int,
        state: inout GameState
    ) throws -> Int {
        guard quantity > 0 else { throw TradeError.invalidQuantity }
        guard state.unlockedCommodities.contains(commodity) else { throw TradeError.commodityLocked }
        guard var port = state.ports[state.currentPortID] else { throw TradeError.portMissing }
        guard port.hasBuilding(.marketplace) else { throw TradeError.marketplaceUnavailable }
        guard var entry = port.market[commodity] else { throw TradeError.portMissing }
        guard entry.stock >= quantity else { throw TradeError.insufficientPortStock }
        guard state.ship.availableCargoSlots >= quantity else { throw TradeError.insufficientCargoSpace }

        let unitPrice = effectiveBuyPrice(state: state, commodity: commodity, basePrice: entry.price)
        let totalCost = unitPrice * quantity
        guard state.gold >= totalCost else { throw TradeError.insufficientGold }

        state.gold -= totalCost
        state.ship.cargo[commodity, default: 0] += quantity
        entry.stock -= quantity
        // No instant price lift here: a lifted price would pay the buyer back on an immediate sell.
        // Lower stock raises the price at the next weekly tick instead.
        port.market[commodity] = entry
        state.ports[state.currentPortID] = port
        return totalCost
    }

    @discardableResult
    public static func sell(
        commodity: Commodity,
        quantity: Int,
        state: inout GameState
    ) throws -> Int {
        guard quantity > 0 else { throw TradeError.invalidQuantity }
        guard var port = state.ports[state.currentPortID] else { throw TradeError.portMissing }
        guard port.hasBuilding(.marketplace) else { throw TradeError.marketplaceUnavailable }
        guard var entry = port.market[commodity] else { throw TradeError.portMissing }
        let owned = state.ship.quantity(of: commodity)
        guard owned >= quantity else { throw TradeError.insufficientCargoOwned }

        let unitPrice = effectiveSellPrice(state: state, commodity: commodity, basePrice: entry.price)
        let totalEarned = unitPrice * quantity
        state.gold += totalEarned
        let remaining = owned - quantity
        if remaining > 0 { state.ship.cargo[commodity] = remaining } else { state.ship.cargo.removeValue(forKey: commodity) }

        entry.stock = min(entry.maxStock, entry.stock + quantity)
        // Option B dynamic supply: dumping floods market and pushes price down.
        let depression = max(0.72, 1.0 - (Double(quantity) / Double(max(1, entry.maxStock))) * 0.60)
        entry.price = clampPrice(Int((Double(entry.price) * depression).rounded()), for: commodity, isContraband: entry.isContraband)
        port.market[commodity] = entry
        state.ports[state.currentPortID] = port
        return totalEarned
    }

    public static func runCustomsInspection(state: inout GameState, rng: inout SeededRandom) -> String? {
        guard let port = state.ports[state.currentPortID], !port.isPirateHeld else { return nil }
        let carriedContraband = Commodity.allCases.filter { good in
            state.ship.quantity(of: good) > 0 && (port.market[good]?.isContraband == true)
        }
        guard !carriedContraband.isEmpty else { return nil }

        let totalCrates = carriedContraband.reduce(0) { $0 + state.ship.quantity(of: $1) }
        var detectionChance = min(0.65, 0.24 + Double(totalCrates) * 0.004)
        if state.ownedItems.contains(.smugglersCrate) {
            detectionChance *= 0.40
        }
        detectionChance *= StoryEngine.customsRiskMultiplier(for: state)
        guard rng.chance(detectionChance) else { return nil }

        var confiscatedNames: [String] = []
        for good in carriedContraband {
            let qty = state.ship.quantity(of: good)
            state.ship.cargo.removeValue(forKey: good)
            confiscatedNames.append("\(qty) \(good.displayName)")
        }
        let fine = min(state.gold, max(250, totalCrates * 35))
        state.gold -= fine
        let summary = "Customs officers boarded your ship and seized \(confiscatedNames.joined(separator: ", ")) plus a \(fine)g fine!"
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Customs Raid", message: summary, category: .contraband), at: 0)
        return summary
    }

    private static func equilibriumStock(for good: Commodity, definition: PortDefinition, event: RegionalEventKind) -> Int {
        var factor = 0.58
        if definition.exports.contains(good) { factor = 0.86 }
        if definition.imports.contains(good) { factor = 0.30 }
        if event == .harvestSurplus && (good == .sugar || good == .cotton || good == .cocoa) { factor = 0.96 }
        if event == .blockade && (good == .arms || good == .wine || good == .tobacco) { factor = 0.14 }
        if event == .hurricane && (good == .timber || good == .fish) { factor = 0.18 }
        return max(5, Int((Double(good.baseStock) * factor).rounded()))
    }

    private static func computePrice(
        for good: Commodity,
        definition: PortDefinition,
        stock: Int,
        maxStock: Int,
        isContraband: Bool,
        event: RegionalEventKind,
        noise: Double
    ) -> Int {
        let low = isContraband ? (good.contrabandMinPrice ?? good.minPrice) : good.minPrice
        let high = isContraband ? (good.contrabandMaxPrice ?? good.maxPrice) : good.maxPrice
        let scarcity = 1.0 - (Double(stock) / Double(max(1, maxStock)))
        var normalized = scarcity * 0.72 + noise * 0.28
        if definition.exports.contains(good) { normalized -= 0.10 }
        if definition.imports.contains(good) { normalized += 0.10 }
        normalized += eventPriceShift(good: good, event: event)
        let clamped = min(max(normalized, 0.0), 1.0)
        return low + Int((Double(high - low) * clamped).rounded())
    }

    private static func eventPriceShift(good: Commodity, event: RegionalEventKind) -> Double {
        switch event {
        case .none: return 0
        case .hurricane: return (good == .timber || good == .fish) ? 0.26 : 0.04
        case .blockade: return (good == .arms || good == .wine || good == .tobacco) ? 0.28 : 0.08
        case .festival: return (good == .sugar || good == .cocoa || good == .wine || good == .textiles) ? 0.22 : 0
        case .navalWar: return good == .arms ? 0.34 : 0.04
        case .tradeBoom: return (good == .gems || good == .textiles || good == .wine) ? 0.24 : 0.06
        case .harvestSurplus: return (good == .sugar || good == .cotton || good == .cocoa) ? -0.28 : 0
        }
    }

    private static func clampPrice(_ raw: Int, for good: Commodity, isContraband: Bool) -> Int {
        let low = isContraband ? (good.contrabandMinPrice ?? good.minPrice) : good.minPrice
        let high = isContraband ? (good.contrabandMaxPrice ?? good.maxPrice) : good.maxPrice
        return min(max(raw, low), high)
    }
}
