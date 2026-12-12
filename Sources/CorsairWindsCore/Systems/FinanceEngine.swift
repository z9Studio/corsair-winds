import Foundation

public enum FinanceError: Error, LocalizedError, Equatable, Sendable {
    case buildingUnavailable
    case invalidAmount
    case insufficientFunds
    case loanLimitExceeded
    case warehouseNotOwned
    case warehouseAlreadyOwned
    case warehouseFull
    case insufficientStoredGoods
    case insufficientShipCargo

    public var errorDescription: String? {
        switch self {
        case .buildingUnavailable: return "This facility is not available in the current port."
        case .invalidAmount: return "Amount must be greater than zero."
        case .insufficientFunds: return "Insufficient funds for this transaction."
        case .loanLimitExceeded: return "Loan exceeds twice your current net worth."
        case .warehouseNotOwned: return "You must purchase a warehouse deed here first."
        case .warehouseAlreadyOwned: return "You already own a warehouse in this port."
        case .warehouseFull: return "Warehouse capacity reached (250 crates)."
        case .insufficientStoredGoods: return "Not enough crates stored in this warehouse."
        case .insufficientShipCargo: return "Not enough cargo space or crates aboard your ship."
        }
    }
}

public enum FinanceEngine {
    public static func annualBankRate(for state: GameState) -> Double {
        var rate = 0.04
        if state.ownedItems.contains(.ringOfGoodFortune) { rate *= 1.20 }
        if state.ownedItems.contains(.merchantsSeal) { rate *= 1.50 }
        rate *= StoryEngine.bankYieldMultiplier(for: state)
        return rate
    }

    public static func monthlyLoanRate(for state: GameState) -> Double {
        state.ownedItems.contains(.valdesSeal) ? 0.05 : 0.10
    }

    public static func maxAdditionalLoan(for state: GameState) -> Int {
        let cap = max(2_000, max(0, state.netWorth) * 2)
        return max(0, cap - state.debt)
    }

    public static func deposit(amount: Int, state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.bank) == true else { throw FinanceError.buildingUnavailable }
        guard amount > 0 else { throw FinanceError.invalidAmount }
        guard state.gold >= amount else { throw FinanceError.insufficientFunds }
        state.gold -= amount
        state.bankBalance += amount
    }

    public static func withdraw(amount: Int, state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.bank) == true else { throw FinanceError.buildingUnavailable }
        guard amount > 0 else { throw FinanceError.invalidAmount }
        guard state.bankBalance >= amount else { throw FinanceError.insufficientFunds }
        state.bankBalance -= amount
        state.gold += amount
    }

    public static func borrow(amount: Int, state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.moneylender) == true else { throw FinanceError.buildingUnavailable }
        guard amount > 0 else { throw FinanceError.invalidAmount }
        guard amount <= maxAdditionalLoan(for: state) else { throw FinanceError.loanLimitExceeded }
        state.gold += amount
        state.debt += amount
    }

    public static func repay(amount: Int, state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.moneylender) == true else { throw FinanceError.buildingUnavailable }
        guard amount > 0 else { throw FinanceError.invalidAmount }
        let payable = min(amount, state.debt)
        guard payable > 0, state.gold >= payable else { throw FinanceError.insufficientFunds }
        state.gold -= payable
        state.debt -= payable
    }

    public static func buyWarehouse(state: inout GameState) throws {
        guard state.currentPort?.hasBuilding(.warehouse) == true else { throw FinanceError.buildingUnavailable }
        guard !state.warehouse.ownedPortIDs.contains(state.currentPortID) else { throw FinanceError.warehouseAlreadyOwned }
        guard state.gold >= WarehouseState.purchasePrice else { throw FinanceError.insufficientFunds }
        state.gold -= WarehouseState.purchasePrice
        state.warehouse.ownedPortIDs.insert(state.currentPortID)
    }

    /// Throws unless the player owns a warehouse here with room for `quantity` more crates.
    static func requireWarehouseSpace(_ quantity: Int, state: GameState) throws {
        guard state.currentPort?.hasBuilding(.warehouse) == true else { throw FinanceError.buildingUnavailable }
        guard state.warehouse.ownedPortIDs.contains(state.currentPortID) else { throw FinanceError.warehouseNotOwned }
        guard state.warehouse.usedCapacity(in: state.currentPortID) + quantity <= WarehouseState.capacityPerPort else { throw FinanceError.warehouseFull }
    }

    public static func storeInWarehouse(commodity: Commodity, quantity: Int, state: inout GameState) throws {
        try requireWarehouseSpace(0, state: state)
        guard quantity > 0 else { throw FinanceError.invalidAmount }
        guard state.ship.quantity(of: commodity) >= quantity else { throw FinanceError.insufficientShipCargo }
        try requireWarehouseSpace(quantity, state: state)

        let left = state.ship.quantity(of: commodity) - quantity
        if left > 0 { state.ship.cargo[commodity] = left } else { state.ship.cargo.removeValue(forKey: commodity) }
        state.warehouse.goodsByPort[state.currentPortID, default: [:]][commodity, default: 0] += quantity
    }

    public static func retrieveFromWarehouse(commodity: Commodity, quantity: Int, state: inout GameState) throws {
        try requireWarehouseSpace(0, state: state)
        guard quantity > 0 else { throw FinanceError.invalidAmount }
        let stored = state.warehouse.quantity(of: commodity, in: state.currentPortID)
        guard stored >= quantity else { throw FinanceError.insufficientStoredGoods }
        guard state.ship.availableCargoSlots >= quantity else { throw FinanceError.insufficientShipCargo }

        let left = stored - quantity
        if left > 0 {
            state.warehouse.goodsByPort[state.currentPortID, default: [:]][commodity] = left
        } else {
            state.warehouse.goodsByPort[state.currentPortID]?.removeValue(forKey: commodity)
        }
        state.ship.cargo[commodity, default: 0] += quantity
    }

    public static func applyMonthlySettlement(state: inout GameState, rng: inout SeededRandom) -> [String] {
        var notes: [String] = []
        if state.bankBalance > 0 {
            let monthlyBankRate = annualBankRate(for: state) / 12.0
            let interest = max(1, Int((Double(state.bankBalance) * monthlyBankRate).rounded()))
            state.bankBalance += interest
            notes.append("Bank interest credited: +\(interest)g.")
        }
        if state.debt > 0 {
            let rate = monthlyLoanRate(for: state)
            let charge = max(1, Int((Double(state.debt) * rate).rounded()))
            state.debt += charge
            notes.append("Moneylender interest accrued: +\(charge)g debt.")
        }

        let crewWages = state.ship.monthlyUpkeep(with: state.ownedItems)
        let warehouseUpkeep = computeWarehouseStorageFee(state: state)
        let totalUpkeep = crewWages + warehouseUpkeep
        if totalUpkeep > 0 {
            deductUpkeep(totalUpkeep, state: &state)
            notes.append("Crew wages & storage upkeep paid: -\(totalUpkeep)g.")
        }

        if let raidNote = checkWarehouseInformantRaid(state: &state, rng: &rng) {
            notes.append(raidNote)
        }
        return notes
    }

    static func deductUpkeep(_ amount: Int, state: inout GameState) {
        if state.gold >= amount {
            state.gold -= amount
            return
        }
        let remainder = amount - state.gold
        state.gold = 0
        if state.bankBalance >= remainder {
            state.bankBalance -= remainder
        } else {
            let debtAdd = remainder - state.bankBalance
            state.bankBalance = 0
            state.debt += debtAdd
        }
    }

    private static func computeWarehouseStorageFee(state: GameState) -> Int {
        var totalValue = 0
        for portID in state.warehouse.ownedPortIDs {
            for (good, qty) in state.warehouse.goodsByPort[portID] ?? [:] {
                let avg = (good.minPrice + good.maxPrice) / 2
                totalValue += avg * qty
            }
        }
        return Int((Double(totalValue) * WarehouseState.monthlyStorageRate).rounded())
    }

    private static func checkWarehouseInformantRaid(state: inout GameState, rng: inout SeededRandom) -> String? {
        var messages: [String] = []
        for portID in state.warehouse.ownedPortIDs.sorted() {
            guard let port = state.ports[portID], !port.isPirateHeld else { continue }
            let stored = state.warehouse.goodsByPort[portID] ?? [:]
            let contrabandGoods = stored.keys.filter { port.market[$0]?.isContraband == true && (stored[$0] ?? 0) > 0 }
            if contrabandGoods.isEmpty {
                state.warehouse.contrabandWeeksByPort[portID] = 0
                continue
            }
            let weeks = (state.warehouse.contrabandWeeksByPort[portID] ?? 0) + 4
            state.warehouse.contrabandWeeksByPort[portID] = weeks
            // The counter grows 4 per monthly settlement, so > 4 spares goods stored since the last one.
            if weeks > 4 && rng.chance(state.ownedItems.contains(.smugglersCrate) ? 0.10 : 0.24) {
                for good in contrabandGoods {
                    let current = state.warehouse.quantity(of: good, in: portID)
                    let seized = max(1, current / 2)
                    state.warehouse.goodsByPort[portID]?[good] = current - seized
                }
                state.warehouse.contrabandWeeksByPort[portID] = 0
                let portName = PortCatalog.definition(for: portID).name
                let msg = "An informant tipped off Customs in \(portName)! Half of your stored contraband was confiscated."
                state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Warehouse Inspection", message: msg, category: .contraband), at: 0)
                messages.append(msg)
            }
        }
        return messages.isEmpty ? nil : messages.joined(separator: " ")
    }
}
