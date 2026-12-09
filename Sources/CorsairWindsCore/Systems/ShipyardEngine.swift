import Foundation

public enum ShipyardError: Error, LocalizedError, Equatable, Sendable {
    case shipyardUnavailable
    case noShipOfferAvailable
    case shipClassLocked
    case insufficientGold
    case maxCannonsReached
    case noCannonsToSell
    case notEnoughCargoSpaceForCannon
    case hullAlreadyFull
    case cargoExceedsNewShipCapacity
    case ammoLimitReached

    public var errorDescription: String? {
        switch self {
        case .shipyardUnavailable: return "This port has no shipyard."
        case .noShipOfferAvailable: return "No vessel is currently on offer at this shipyard."
        case .shipClassLocked: return "Complete more governor charters to unlock this hull class."
        case .insufficientGold: return "Insufficient gold for this shipyard purchase."
        case .maxCannonsReached: return "Your ship's gun deck is already at maximum capacity."
        case .noCannonsToSell: return "You have no cannons to sell."
        case .notEnoughCargoSpaceForCannon: return "Each cannon requires 5 free cargo slots. Clear cargo first."
        case .hullAlreadyFull: return "Your hull is already in pristine condition."
        case .cargoExceedsNewShipCapacity: return "Clear cargo so your crates fit into the new vessel's hold."
        case .ammoLimitReached: return "You are already carrying the maximum allowed amount of this munition."
        }
    }
}

public enum ShipyardEngine {
    public static func refreshOffers(state: inout GameState, rng: inout SeededRandom) {
        let unlocked = ShipClass.allCases.filter { state.unlockedShipClasses.contains($0) }
        let traits: [ShipTrait] = [.none, .reinforcedOak, .storageHull, .massiveHull, .speedCannon, .heavyCannon, .evasiveManeuvers, .featherLight]
        for portID in state.activePortIDs {
            guard var port = state.ports[portID], port.hasBuilding(.shipyard), !port.isPirateHeld else { continue }
            let shipClass = unlocked[rng.nextInt(in: 0...(max(0, unlocked.count - 1)))]
            let trait = rng.chance(0.55) ? traits[rng.nextInt(in: 1...(traits.count - 1))] : .none
            let variance = 0.90 + rng.nextDouble() * 0.22
            let traitPremium = trait == .none ? 1.0 : 1.12
            let price = Int((Double(shipClass.basePrice) * variance * traitPremium).rounded())
            port.shipyardOffer = ShipyardOffer(shipClass: shipClass, trait: trait, price: price)
            state.ports[portID] = port
        }
    }

    public static func tradeInValue(for ship: PlayerShip) -> Int {
        Int((Double(ship.shipClass.basePrice) * 0.52).rounded())
    }

    public static func repairCost(for state: GameState) -> Int {
        let missing = max(0, state.ship.maxHull(with: state.ownedItems) - state.ship.currentHull)
        let base = Double(missing * state.ship.shipClass.repairCostPerHullPoint)
        let discount = state.ownedItems.contains(.necklaceOfSwiftness) ? 0.85 : 1.0
        return Int((base * discount).rounded())
    }

    public static func repairHull(state: inout GameState) throws -> Int {
        guard state.currentPort?.hasBuilding(.shipyard) == true else { throw ShipyardError.shipyardUnavailable }
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        guard state.ship.currentHull < maxHP else { throw ShipyardError.hullAlreadyFull }
        let cost = repairCost(for: state)
        guard state.gold >= cost else { throw ShipyardError.insufficientGold }
        state.gold -= cost
        state.ship.currentHull = maxHP
        return cost
    }

    public static func buyCannon(state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.shipyard) == true else { throw ShipyardError.shipyardUnavailable }
        guard state.ship.cannons < state.ship.shipClass.maxGuns else { throw ShipyardError.maxCannonsReached }
        guard state.ship.availableCargoSlots >= PlayerShip.cargoSlotsPerCannon else {
            throw ShipyardError.notEnoughCargoSpaceForCannon
        }
        guard state.gold >= PlayerShip.cannonBuyPrice else { throw ShipyardError.insufficientGold }
        state.gold -= PlayerShip.cannonBuyPrice
        state.ship.cannons += 1
    }

    public static func sellCannon(state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.shipyard) == true else { throw ShipyardError.shipyardUnavailable }
        guard state.ship.cannons > 0 else { throw ShipyardError.noCannonsToSell }
        state.ship.cannons -= 1
        state.gold += PlayerShip.cannonSellPrice
    }

    public static func buySpecialAmmo(_ ammo: SpecialAmmo, state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.shipyard) == true else { throw ShipyardError.shipyardUnavailable }
        let current = state.ship.ammoCount(of: ammo)
        guard current < ammo.maxCarry else { throw ShipyardError.ammoLimitReached }
        guard state.gold >= ammo.price else { throw ShipyardError.insufficientGold }
        state.gold -= ammo.price
        state.ship.specialAmmo[ammo] = current + 1
    }

    public static func buyOfferedShip(state: inout GameState) throws -> Int {
        guard let port = state.ports[state.currentPortID], port.hasBuilding(.shipyard) else {
            throw ShipyardError.shipyardUnavailable
        }
        guard let offer = port.shipyardOffer else { throw ShipyardError.noShipOfferAvailable }
        guard state.unlockedShipClasses.contains(offer.shipClass) else { throw ShipyardError.shipClassLocked }

        let keptCannons = min(state.ship.cannons, offer.shipClass.maxGuns)
        let excessCannons = max(0, state.ship.cannons - keptCannons)
        let candidate = PlayerShip(
            name: state.ship.name,
            shipClass: offer.shipClass,
            trait: offer.trait,
            cannons: keptCannons,
            ownedItems: state.ownedItems
        )
        let netCargoCap = candidate.totalCargoCapacity - candidate.cannonCargoFootprint
        guard state.ship.usedCargoSlots <= netCargoCap else {
            throw ShipyardError.cargoExceedsNewShipCapacity
        }

        let credit = tradeInValue(for: state.ship) + excessCannons * PlayerShip.cannonSellPrice
        let netCost = max(0, offer.price - credit)
        guard state.gold >= netCost else { throw ShipyardError.insufficientGold }

        state.gold -= netCost
        var upgraded = candidate
        upgraded.cargo = state.ship.cargo
        upgraded.specialAmmo = state.ship.specialAmmo
        state.ship = upgraded
        state.ports[state.currentPortID]?.shipyardOffer = nil
        return netCost
    }
}
