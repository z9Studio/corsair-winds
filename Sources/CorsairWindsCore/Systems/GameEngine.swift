import Foundation

public enum GameEngine {
    public static func newGame(
        mode: GameMode,
        difficulty: DifficultyRule,
        captainID: CaptainID,
        customCaptainName: String? = nil,
        seed: UInt64 = UInt64.random(in: 1...UInt64.max)
    ) -> GameState {
        var rng = SeededRandom(seed: seed)
        let profile = CaptainProfile.profile(for: captainID)
        let activePorts = selectActivePorts(mode: mode, rng: &rng)
        let startPortID = activePorts.contains("port_royale") ? "port_royale" : activePorts[0]

        let pirateCount = mode == .story ? 2 : 3
        let pirateCandidates = activePorts.filter { $0 != startPortID }
        let piratePortIDs = Set(pickRandomSubset(from: pirateCandidates, count: pirateCount, rng: &rng))

        var portsMap: [String: PortState] = [:]
        for portID in activePorts {
            let def = PortCatalog.definition(for: portID)
            let isPirate = piratePortIDs.contains(portID)
            let buildings = portID == startPortID
                ? BuildingType.allCases
                : generatePortBuildings(isPirate: isPirate, rng: &rng)
            let market = EconomyEngine.initialMarket(for: def, rng: &rng)
            portsMap[portID] = PortState(
                id: portID,
                buildings: buildings,
                isPirateHeld: isPirate,
                fortStrength: isPirate ? rng.nextInt(in: 1...2) : 0,
                market: market,
                dockingFee: rng.nextInt(in: 25...65)
            )
        }

        let ownedItems: Set<SpecialItemID> = [profile.startingItem]
        let ship = PlayerShip(
            name: profile.startingShipName,
            shipClass: .sloop,
            trait: profile.startingTrait,
            cannons: 2,
            ownedItems: ownedItems
        )

        let unlockedGoods: Set<Commodity> = mode == .freeTrade
            ? Set(Commodity.allCases.filter { $0 != .gems })
            : Set(Commodity.allCases.filter(\.initiallyUnlockedInStory))
        let unlockedShips: Set<ShipClass> = mode == .freeTrade
            ? Set(ShipClass.allCases)
            : [.sloop]

        let displayName = (captainID == .custom && !(customCaptainName ?? "").trimmingCharacters(in: .whitespaces).isEmpty)
            ? customCaptainName!.trimmingCharacters(in: .whitespaces)
            : profile.name

        var state = GameState(
            seed: seed,
            mode: mode,
            difficulty: difficulty,
            captainID: captainID,
            captainDisplayName: displayName,
            totalWeeks: 0,
            gold: profile.startingGold,
            bankBalance: 0,
            debt: profile.startingDebt,
            reputation: 10,
            currentPortID: startPortID,
            lastPortID: nil,
            ship: ship,
            activePortIDs: activePorts,
            ports: portsMap,
            unlockedCommodities: unlockedGoods,
            unlockedShipClasses: unlockedShips,
            ownedItems: ownedItems,
            warehouse: WarehouseState(),
            activeQuests: [],
            availableSideTaskByPort: [:],
            completedQuestIDs: [],
            storyChapter: 1,
            liberatedPortIDs: [],
            rumors: [],
            combat: nil,
            pendingDestinationPortID: nil,
            eventLog: [
                GameLogEntry(
                    week: 0,
                    title: "Set Sail, \(displayName)!",
                    message: "Your \(ship.shipClass.displayName) '\(ship.name)' lies moored at \(PortCatalog.definition(for: startPortID).name).",
                    category: .voyage
                )
            ],
            isVictory: false,
            isGameOver: false,
            gameOverReason: nil
        )

        if difficulty == .compassLoop {
            state.compass = CompassState()
            ChronicleEngine.applyMarketEvents(state: &state)
        }
        ShipyardEngine.refreshOffers(state: &state, rng: &rng)
        VoyageEngine.refreshTraderOffers(state: &state, rng: &rng)
        if state.ports[startPortID]?.traderItemOffer == nil {
            state.ports[startPortID]?.traderItemOffer = ItemCatalog.traderItems.first(where: { !state.ownedItems.contains($0.id) })?.id
        }
        QuestEngine.spawnCurrentStoryQuest(state: &state, rng: &rng)
        if mode == .story {
            let firstTargetID = state.activeQuests.first(where: \.isMainStory)?.targetPortID ?? startPortID
            let firstTargetName = PortCatalog.definition(for: firstTargetID).name
            state.story.pendingScene = StoryCatalog.openingScene(for: state, firstTargetPortName: firstTargetName)
            state.story.chronicleEntries.append("Accepted royal audience at Port Royale Residency.")
        }
        QuestEngine.refreshSideTaskIfNeeded(for: startPortID, state: &state, rng: &rng)
        return state
    }

    public static func alehouseDrinkCost(for state: GameState) -> Int {
        let base = 120 + state.ship.shipClass.tierIndex * 80
        return state.ownedItems.contains(.solisCompass) ? base / 2 : base
    }

    public static func buyRoundOfDrinks(state: inout GameState, rng: inout SeededRandom) -> AlehouseRumor? {
        guard state.currentPort?.hasBuilding(.alehouse) == true else { return nil }
        let cost = alehouseDrinkCost(for: state)
        guard state.gold >= cost else { return nil }

        let otherPorts = state.activePortIDs.filter { $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false }
        guard !otherPorts.isEmpty else { return nil }
        state.gold -= cost

        // Surface real actionable arbitrage opportunities rather than meaningless filler.
        var bestText = "Sailors whisper that trade winds favor steady sugar routes."
        var bestPortID = otherPorts[0]
        var highestScore = -1.0

        for pid in otherPorts {
            guard let port = state.ports[pid] else { continue }
            if port.activeEvent != .none {
                bestPortID = pid
                bestText = "\(port.activeEvent.displayName) in \(PortCatalog.definition(for: pid).name)! \(port.activeEvent.marketImpactSummary)"
                highestScore = 10.0
                break
            }
            for good in state.unlockedCommodities {
                guard let entry = port.market[good] else { continue }
                let low = entry.isContraband ? (good.contrabandMinPrice ?? good.minPrice) : good.minPrice
                let high = entry.isContraband ? (good.contrabandMaxPrice ?? good.maxPrice) : good.maxPrice
                let ratio = Double(entry.price - low) / Double(max(1, high - low))
                if ratio > highestScore {
                    highestScore = ratio
                    bestPortID = pid
                    let tag = entry.isContraband ? " (Contraband!)" : ""
                    bestText = "Merchants in \(PortCatalog.definition(for: pid).name) are paying \(entry.price)g for \(good.displayName)\(tag)!"
                }
            }
        }

        if let vision = CompassEngine.revealFutureEvent(state: &state) {
            (bestPortID, bestText) = vision
        }
        let rumor = AlehouseRumor(
            portID: bestPortID,
            portName: PortCatalog.definition(for: bestPortID).name,
            text: bestText,
            weekCreated: state.totalWeeks
        )
        state.rumors.insert(rumor, at: 0)
        if state.rumors.count > 8 { state.rumors = Array(state.rumors.prefix(8)) }
        return rumor
    }

    public static func buyTraderItem(state: inout GameState) -> SpecialItemDefinition? {
        guard let port = state.ports[state.currentPortID],
              port.hasBuilding(.alehouse),
              let itemID = port.traderItemOffer,
              !state.ownedItems.contains(itemID) else { return nil }
        let def = ItemCatalog.definition(for: itemID)
        guard state.gold >= def.price else { return nil }

        state.gold -= def.price
        state.ownedItems.insert(itemID)
        state.ports[state.currentPortID]?.traderItemOffer = nil
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Relic Acquired", message: "Purchased \(def.name) for \(def.price)g.", category: .trade), at: 0)
        return def
    }

    public static func expandToFullCaribbean(state: inout GameState, rng: inout SeededRandom) {
        for def in PortCatalog.allPorts where state.ports[def.id] == nil {
            let buildings = generatePortBuildings(isPirate: false, rng: &rng)
            let market = EconomyEngine.initialMarket(for: def, rng: &rng)
            state.ports[def.id] = PortState(id: def.id, buildings: buildings, isPirateHeld: false, fortStrength: 0, market: market, dockingFee: rng.nextInt(in: 25...65))
            if !state.activePortIDs.contains(def.id) {
                state.activePortIDs.append(def.id)
            }
        }
        ShipyardEngine.refreshOffers(state: &state, rng: &rng)
        VoyageEngine.refreshTraderOffers(state: &state, rng: &rng)
    }

    private static func selectActivePorts(mode: GameMode, rng: inout SeededRandom) -> [String] {
        let allIDs = PortCatalog.allPorts.map(\.id)
        if mode == .freeTrade { return allIDs }
        var chosen: [String] = ["port_royale", "havana", "cartagena"]
        let rest = allIDs.filter { !chosen.contains($0) }
        chosen.append(contentsOf: pickRandomSubset(from: rest, count: 7, rng: &rng))
        return chosen
    }

    private static func generatePortBuildings(isPirate: Bool, rng: inout SeededRandom) -> [BuildingType] {
        if isPirate { return [.marketplace, .shipyard, .alehouse, .governor] }
        var result: [BuildingType] = [.marketplace]
        let optional: [BuildingType] = [.shipyard, .bank, .moneylender, .warehouse, .alehouse, .governor]
        let extraCount = rng.nextInt(in: 3...6)
        result.append(contentsOf: pickRandomSubset(from: optional, count: extraCount, rng: &rng))
        return BuildingType.allCases.filter { result.contains($0) }
    }

    private static func pickRandomSubset<T>(from array: [T], count: Int, rng: inout SeededRandom) -> [T] {
        var copy = array
        var picked: [T] = []
        let target = min(count, copy.count)
        for _ in 0..<target {
            let idx = rng.nextInt(in: 0...(copy.count - 1))
            picked.append(copy.remove(at: idx))
        }
        return picked
    }
}
