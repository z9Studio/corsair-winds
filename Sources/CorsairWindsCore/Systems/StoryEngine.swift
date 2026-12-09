import Foundation

public enum StoryEngine {
    public static func instantiateScene(_ scene: StoryScene, portName: String, state: GameState) -> StoryScene {
        let beats = scene.beats.map { beat in
            let speaker = (state.captainID == .custom && beat.speakerName == "Free Captain")
                ? state.captainDisplayName
                : replaceTokens(beat.speakerName, portName: portName, state: state)
            return StoryBeat(
                speakerName: speaker,
                speakerRole: replaceTokens(beat.speakerRole, portName: portName, state: state),
                artKey: beat.artKey,
                dialogue: replaceTokens(beat.dialogue, portName: portName, state: state)
            )
        }
        return StoryScene(
            id: scene.id,
            actLabel: scene.actLabel,
            title: replaceTokens(scene.title, portName: portName, state: state),
            beats: beats,
            choices: scene.choices,
            triggersVictoryOnClose: scene.triggersVictoryOnClose
        )
    }

    public static func replaceTokens(_ text: String, portName: String, state: GameState) -> String {
        text
            .replacingOccurrences(of: "{PORT}", with: portName)
            .replacingOccurrences(of: "{CAPTAIN}", with: state.captainDisplayName)
            .replacingOccurrences(of: "{SHIP}", with: state.ship.name)
    }

    @discardableResult
    public static func resolvePendingScene(choiceID: String? = nil, state: inout GameState) -> String? {
        guard let scene = state.story.pendingScene else { return nil }
        state.story.pendingScene = nil

        var summaryNote: String?
        if !scene.choices.isEmpty {
            let chosen = scene.choices.first(where: { $0.id == choiceID }) ?? scene.choices[0]
            applyChoice(chosen, state: &state)
            summaryNote = chosen.outcomeText
        }

        if scene.triggersVictoryOnClose {
            state.isVictory = true
        }
        return summaryNote
    }

    private static func applyChoice(_ choice: StoryChoice, state: inout GameState) {
        let fx = choice.effect
        switch fx.alignment {
        case .crown: state.story.crownScore += 1
        case .merchant: state.story.merchantScore += 1
        case .corsair: state.story.corsairScore += 1
        }
        state.story.chosenOptionIDs.append(choice.id)
        state.story.chronicleEntries.insert(choice.chronicleNote, at: 0)

        state.gold = max(0, state.gold + fx.goldDelta)
        state.bankBalance = max(0, state.bankBalance + fx.bankDelta)
        state.debt = max(0, state.debt + fx.debtDelta)
        state.reputation = max(0, state.reputation + fx.reputationDelta)

        if let ammo = fx.grantAmmo, fx.ammoCount > 0 {
            let cur = state.ship.ammoCount(of: ammo)
            state.ship.specialAmmo[ammo] = min(ammo.maxCarry, cur + fx.ammoCount)
        }
        if let item = fx.grantItem {
            state.ownedItems.insert(item)
        }
        if let good = fx.grantCommodity, fx.commodityCount > 0 {
            let fit = min(fx.commodityCount, state.ship.availableCargoSlots)
            if fit > 0 {
                state.ship.cargo[good, default: 0] += fit
            }
            let overflow = fx.commodityCount - fit
            if overflow > 0 {
                let cashEquiv = overflow * ((good.minPrice + good.maxPrice) / 2)
                state.bankBalance += cashEquiv
            }
        }

        state.eventLog.insert(
            GameLogEntry(week: state.totalWeeks, title: choice.label, message: choice.outcomeText, category: .quest),
            at: 0
        )
    }

    public static func dockingFeeMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .crown) ? 0.75 : 1.0
    }

    public static func questGoldMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .crown) ? 1.10 : 1.0
    }

    public static func bankYieldMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .merchant) ? 1.15 : 1.0
    }

    public static func sellPriceMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .merchant) ? 1.03 : 1.0
    }

    public static func combatBountyMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .corsair) ? 1.15 : 1.0
    }

    public static func customsRiskMultiplier(for state: GameState) -> Double {
        (state.story.hasActiveAlignmentPerk && state.currentAlignment == .corsair) ? 0.80 : 1.0
    }
}
