import Foundation

public enum QuestEngine {
    public static func spawnCurrentStoryQuest(state: inout GameState, rng: inout SeededRandom) {
        guard state.mode == .story else { return }
        let chapters = StoryCatalog.storyChapters(for: state.captainID)
        guard state.storyChapter <= chapters.count else { return }
        let template = chapters[state.storyChapter - 1]
        let questID = "story_\(state.captainID.rawValue)_ch\(template.chapter)"
        guard !state.activeQuests.contains(where: { $0.id == questID }),
              !state.completedQuestIDs.contains(questID) else { return }

        let targetPort = pickTargetPort(for: template.kind, state: state, rng: &rng)
        let flavorPortID = targetPort ?? pickFriendlyNeighbor(state: state, rng: &rng)
        let portName = PortCatalog.definition(for: flavorPortID).name
        let preCompleted = (template.kind == .liberatePort && targetPort == nil) ? template.quantity : 0

        let quest = Quest(
            id: questID,
            actNumber: template.act,
            title: "Ch.\(template.chapter): \(template.title)",
            briefing: StoryEngine.replaceTokens(template.briefing, portName: portName, state: state),
            completionText: template.completionText,
            isMainStory: true,
            chapterIndex: template.chapter,
            kind: template.kind,
            originPortID: state.currentPortID,
            targetPortID: targetPort,
            commodity: template.commodity,
            requiredQuantity: template.quantity,
            progressCount: preCompleted,
            goldReward: template.goldReward,
            reputationReward: template.repReward,
            unlocksCommodity: template.unlocksCommodity,
            unlocksShipClass: template.unlocksShipClass,
            nemesisSpec: template.nemesisSpec
        )
        state.activeQuests.insert(quest, at: 0)
        evaluatePassiveQuests(state: &state)
    }

    public static func activeTavernIntelQuest(at portID: String, state: GameState) -> Quest? {
        state.activeQuests.first { q in
            q.kind == .gatherIntel && (q.targetPortID == nil || q.targetPortID == portID)
        }
    }

    @discardableResult
    public static func completeTavernIntel(at portID: String, state: inout GameState, rng: inout SeededRandom) -> String? {
        guard let idx = state.activeQuests.firstIndex(where: {
            $0.kind == .gatherIntel && ($0.targetPortID == nil || $0.targetPortID == portID)
        }) else { return nil }
        state.activeQuests[idx].progressCount = state.activeQuests[idx].requiredQuantity
        let qid = state.activeQuests[idx].id
        return turnIn(questID: qid, state: &state, rng: &rng)
    }

    public static func refreshSideTaskIfNeeded(for portID: String, state: inout GameState, rng: inout SeededRandom) {
        guard let port = state.ports[portID], !port.isPirateHeld, port.hasBuilding(.governor) else { return }
        if state.availableSideTaskByPort[portID] != nil { return }
        let otherPorts = state.activePortIDs.filter { $0 != portID && state.ports[$0]?.isPirateHeld == false }
        guard !otherPorts.isEmpty else { return }

        let targetID = otherPorts[rng.nextInt(in: 0...(otherPorts.count - 1))]
        let targetName = PortCatalog.definition(for: targetID).name
        let roll = rng.nextInt(in: 0...2)
        let tierBoost = 1 + state.ship.shipClass.tierIndex

        let task: Quest
        if roll == 0 {
            let goods = Array(state.unlockedCommodities).sorted { $0.minPrice < $1.minPrice }
            let good = goods[rng.nextInt(in: 0...(max(0, goods.count - 1)))]
            let qty = rng.nextInt(in: 6...16)
            let reward = max(2_000, Int(Double(good.maxPrice * qty) * 0.45))
            task = Quest(id: "side_\(portID)_\(state.totalWeeks)_\(rng.next() % 999)", title: "Cargo Contract: \(good.displayName)", briefing: "Deliver \(qty) crates of \(good.displayName) to the Governor of \(targetName).", completionText: "The Governor of \(targetName) pays your merchant commission in full.", isMainStory: false, chapterIndex: 0, kind: .deliverGoods, originPortID: portID, targetPortID: targetID, commodity: good, requiredQuantity: qty, goldReward: reward, reputationReward: 8)
        } else if roll == 1 {
            task = Quest(id: "side_\(portID)_\(state.totalWeeks)_\(rng.next() % 999)", title: "Diplomatic Dispatch", briefing: "Carry sealed colonial dispatches swiftly to \(targetName).", completionText: "Dispatches received safely in \(targetName).", isMainStory: false, chapterIndex: 0, kind: .deliverDispatch, originPortID: portID, targetPortID: targetID, requiredQuantity: 1, goldReward: 2_500 * tierBoost, reputationReward: 6)
        } else {
            let hunts = rng.nextInt(in: 1...2)
            task = Quest(id: "side_\(portID)_\(state.totalWeeks)_\(rng.next() % 999)", title: "Bounty Patrol", briefing: "Defeat \(hunts) pirate squadron(s) raiding local shipping lanes.", completionText: "The merchant council rewards your valor at sea.", isMainStory: false, chapterIndex: 0, kind: .huntPirates, originPortID: portID, targetPortID: portID, requiredQuantity: hunts, goldReward: 6_000 * tierBoost * hunts, reputationReward: 12)
        }
        state.availableSideTaskByPort[portID] = task
    }

    public static func acceptSideTask(at portID: String, state: inout GameState) -> Bool {
        guard state.activeQuests.filter({ !$0.isMainStory }).count < 3,
              let task = state.availableSideTaskByPort.removeValue(forKey: portID) else { return false }
        state.activeQuests.append(task)
        return true
    }

    public static func canTurnIn(_ quest: Quest, state: GameState) -> Bool {
        switch quest.kind {
        case .deliverGoods:
            guard let good = quest.commodity else { return false }
            let atPort = quest.targetPortID == nil || quest.targetPortID == state.currentPortID
            return atPort && state.ship.quantity(of: good) >= quest.requiredQuantity
        case .deliverDispatch:
            return quest.targetPortID == state.currentPortID
        case .gatherIntel:
            let atPort = quest.targetPortID == nil || quest.targetPortID == state.currentPortID
            return atPort && quest.progressCount >= quest.requiredQuantity
        case .huntPirates, .huntNemesis:
            return quest.progressCount >= quest.requiredQuantity
        case .liberatePort:
            if let target = quest.targetPortID {
                return state.liberatedPortIDs.contains(target) || quest.progressCount >= quest.requiredQuantity
            }
            let anyPirateLeft = state.activePortIDs.contains { state.ports[$0]?.isPirateHeld == true }
            return !anyPirateLeft || quest.progressCount >= quest.requiredQuantity
        case .amassWealth:
            return state.netWorth >= quest.requiredQuantity
        }
    }

    public static func turnIn(questID: String, state: inout GameState, rng: inout SeededRandom) -> String? {
        guard let idx = state.activeQuests.firstIndex(where: { $0.id == questID }) else { return nil }
        let quest = state.activeQuests[idx]
        guard canTurnIn(quest, state: state) else { return nil }

        if state.story.pendingScene != nil {
            StoryEngine.resolvePendingScene(state: &state)
        }

        if quest.kind == .deliverGoods, let good = quest.commodity {
            let remaining = state.ship.quantity(of: good) - quest.requiredQuantity
            if remaining > 0 { state.ship.cargo[good] = remaining } else { state.ship.cargo.removeValue(forKey: good) }
        }

        let paidGold = Int((Double(quest.goldReward) * StoryEngine.questGoldMultiplier(for: state)).rounded())
        state.gold += paidGold
        state.reputation += quest.reputationReward
        if let good = quest.unlocksCommodity { state.unlockedCommodities.insert(good) }
        if let hull = quest.unlocksShipClass {
            state.unlockedShipClasses.insert(hull)
            ShipyardEngine.refreshOffers(state: &state, rng: &rng)
        }
        if let item = quest.grantsItem { state.ownedItems.insert(item) }

        state.activeQuests.remove(at: idx)
        state.completedQuestIDs.insert(quest.id)
        state.eventLog.insert(GameLogEntry(week: state.totalWeeks, title: "Charter Complete", message: "\(quest.title): +\(paidGold)g.", category: .quest), at: 0)

        if quest.isMainStory {
            let chapters = StoryCatalog.storyChapters(for: state.captainID)
            let completedTemplate = (quest.chapterIndex >= 1 && quest.chapterIndex <= chapters.count)
                ? chapters[quest.chapterIndex - 1]
                : nil
            if state.storyChapter >= chapters.count {
                state.story.chronicleEntries.insert("Completed \(quest.title).", at: 0)
                if let sceneTemplate = completedTemplate?.completionScene {
                    let pName = PortCatalog.definition(for: quest.targetPortID ?? state.currentPortID).name
                    state.story.pendingScene = StoryEngine.instantiateScene(sceneTemplate, portName: pName, state: state)
                } else {
                    state.isVictory = true
                }
            } else {
                state.storyChapter += 1
                spawnCurrentStoryQuest(state: &state, rng: &rng)
                if let sceneTemplate = completedTemplate?.completionScene {
                    let nextPortID = state.activeQuests.first(where: \.isMainStory)?.targetPortID ?? quest.targetPortID ?? state.currentPortID
                    let pName = PortCatalog.definition(for: nextPortID).name
                    state.story.pendingScene = StoryEngine.instantiateScene(sceneTemplate, portName: pName, state: state)
                }
            }
        }
        return quest.completionText
    }

    public static func recordPirateVictory(state: inout GameState) {
        for idx in state.activeQuests.indices where state.activeQuests[idx].kind == .huntPirates {
            state.activeQuests[idx].progressCount += 1
        }
    }

    public static func recordNemesisVictory(questID: String?, state: inout GameState) {
        state.story.nemesisDefeats += 1
        for idx in state.activeQuests.indices where state.activeQuests[idx].kind == .huntNemesis {
            if questID == nil || state.activeQuests[idx].id == questID {
                state.activeQuests[idx].progressCount += 1
            }
        }
    }

    public static func recordPortLiberated(portID: String, state: inout GameState) {
        for idx in state.activeQuests.indices where state.activeQuests[idx].kind == .liberatePort {
            if state.activeQuests[idx].targetPortID == nil || state.activeQuests[idx].targetPortID == portID {
                state.activeQuests[idx].progressCount += 1
            }
        }
    }

    public static func autoCompleteCombatStoryChapterIfReady(state: inout GameState, rng: inout SeededRandom) {
        if let storyQuest = state.activeQuests.first(where: {
            $0.isMainStory && ($0.kind == .huntPirates || $0.kind == .huntNemesis || $0.kind == .liberatePort) && canTurnIn($0, state: state)
        }) {
            _ = turnIn(questID: storyQuest.id, state: &state, rng: &rng)
        }
    }

    public static func evaluatePassiveQuests(state: inout GameState) {
        for idx in state.activeQuests.indices where state.activeQuests[idx].kind == .amassWealth {
            state.activeQuests[idx].progressCount = max(0, state.netWorth)
        }
    }

    private static func pickTargetPort(for kind: QuestKind, state: GameState, rng: inout SeededRandom) -> String? {
        switch kind {
        case .liberatePort:
            return state.activePortIDs.first { state.ports[$0]?.isPirateHeld == true }
        case .gatherIntel:
            let tavernPorts = state.activePortIDs.filter {
                $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false && state.ports[$0]?.hasBuilding(.alehouse) == true
            }
            if !tavernPorts.isEmpty { return tavernPorts[rng.nextInt(in: 0...(tavernPorts.count - 1))] }
            let anyTavern = state.activePortIDs.filter { state.ports[$0]?.isPirateHeld == false && state.ports[$0]?.hasBuilding(.alehouse) == true }
            return anyTavern.first ?? state.currentPortID
        case .deliverGoods, .deliverDispatch, .huntNemesis:
            return pickFriendlyNeighbor(state: state, rng: &rng)
        case .huntPirates, .amassWealth:
            return nil
        }
    }

    private static func pickFriendlyNeighbor(state: GameState, rng: inout SeededRandom) -> String {
        let govPorts = state.activePortIDs.filter {
            $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false && state.ports[$0]?.hasBuilding(.governor) == true
        }
        if !govPorts.isEmpty { return govPorts[rng.nextInt(in: 0...(govPorts.count - 1))] }
        let friendly = state.activePortIDs.filter { $0 != state.currentPortID && state.ports[$0]?.isPirateHeld == false }
        return friendly.isEmpty ? state.currentPortID : friendly[rng.nextInt(in: 0...(friendly.count - 1))]
    }
}
