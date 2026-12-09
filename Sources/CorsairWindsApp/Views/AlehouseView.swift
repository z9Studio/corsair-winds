import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box wood-and-parchment Tavern & Wandering Trader scene ("The Blue Anchor", "The Velvet Galleon").
public struct AlehouseView: View {
    private enum TavernMode { case bartender, trader }

    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var mode: TavernMode = .bartender
    @State private var talkTick: Int = 0
    @State private var dialogueLine: String = ""

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var persona: PortPersona {
        PortPersonaCatalog.persona(for: state.currentPortID)
    }

    private var availableTraderOffer: SpecialItemDefinition? {
        guard let itemID = state.currentPort?.traderItemOffer, !state.ownedItems.contains(itemID) else {
            return nil
        }
        return ItemCatalog.definition(for: itemID)
    }

    private var activeIntelQuest: Quest? {
        QuestEngine.activeTavernIntelQuest(at: state.currentPortID, state: state)
    }

    public var body: some View {
        VStack(spacing: 14) {
            topConversationBox
            bottomActionBox
        }
        .onAppear { resetGreeting() }
        .onChange(of: state.currentPortID) { _, _ in resetGreeting() }
    }

    private var topConversationBox: some View {
        WoodParchmentBox(padding: 20, seed: 71) {
            HStack(alignment: .top, spacing: 26) {
                OvalPortraitFrame(
                    artKey: mode == .trader ? "npc_trader" : persona.bartenderArtKey,
                    width: 138,
                    height: 162,
                    showBottomScrolls: false
                )
                .padding(.leading, 8)
                .padding(.vertical, 6)

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Spacer()
                        ScrollRibbonHeader(
                            title: mode == .trader ? persona.traderName : persona.tavernName,
                            fontSize: 18,
                            minWidth: 215,
                            arched: false
                        )
                        Spacer()
                    }

                    TypewriterDialogueView(dialogueLine)

                    if mode == .trader, let offer = availableTraderOffer {
                        traderOfferCard(offer)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .frame(minHeight: 196, alignment: .top)
        }
        .frame(width: 685)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func traderOfferCard(_ def: SpecialItemDefinition) -> some View {
        HStack(spacing: 12) {
            ArtImageView(def.artKey, fallbackSymbol: "sparkles")
                .frame(width: 50, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 7))
                .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(MaritimeTheme.inkDark, lineWidth: 1.4))
                .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: 2) {
                Text(def.name)
                    .font(MaritimeTheme.displayFont(14, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkCrimson)
                Text(def.description)
                    .font(MaritimeTheme.bodyFont(12))
                    .foregroundStyle(MaritimeTheme.inkDark)
                Text("Price: \(def.price.goldFormatted) Gold")
                    .font(MaritimeTheme.numberFont(12.5, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkEmerald)
            }
            Spacer(minLength: 0)
        }
        .padding(9)
        .background(RoundedRectangle(cornerRadius: 6).fill(MaritimeTheme.parchmentDark.opacity(0.28)))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(MaritimeTheme.inkDark.opacity(0.38), lineWidth: 1))
    }

    private var bottomActionBox: some View {
        let drinkCost = GameEngine.alehouseDrinkCost(for: state)
        return WoodParchmentBox(padding: 20, seed: 73) {
            VStack(spacing: 10) {
                if mode == .bartender {
                    if let intel = activeIntelQuest {
                        wideActionButton("Meet Covert Contact (\(intel.title))", variant: .crimson) {
                            SoundEngine.shared.play(.coinTrade)
                            closeScene()
                            controller.mutateState { s, rng in
                                QuestEngine.completeTavernIntel(at: s.currentPortID, state: &s, rng: &rng)
                            }
                        }
                    }

                    wideActionButton("Talk to the Bartender") {
                        talkTick += 1
                        SoundEngine.shared.play(.coinTrade)
                        dialogueLine = PortPersonaCatalog.bartenderTip(for: state, tick: talkTick)
                    }

                    wideActionButton("Buy a Round of Drinks (\(drinkCost.goldFormatted)g)", disabled: state.gold < drinkCost) {
                        var heardText: String?
                        controller.mutateState { s, rng in
                            guard let rumor = GameEngine.buyRoundOfDrinks(state: &s, rng: &rng) else { return nil }
                            heardText = rumor.text
                            return nil
                        }
                        if let heardText {
                            SoundEngine.shared.play(.coinTrade)
                            dialogueLine = "A weathered quartermaster raises his tankard to \(state.captainDisplayName) and whispers: \"\(heardText)\""
                        }
                    }

                    if let offer = availableTraderOffer {
                        wideActionButton("Talk to \(persona.traderName)") {
                            SoundEngine.shared.play(.coinTrade)
                            mode = .trader
                            dialogueLine = "Ah, Captain \(state.captainDisplayName)! Step closer to the lantern. I carry a rare curio from across the Spanish Main—\(offer.name). Care to claim its blessing before I sail?"
                        }
                    }
                } else {
                    if let offer = availableTraderOffer {
                        wideActionButton("Buy \(offer.name) (\(offer.price.goldFormatted)g)", disabled: state.gold < offer.price) {
                            var purchased: SpecialItemDefinition?
                            controller.mutateState { s, _ in
                                purchased = GameEngine.buyTraderItem(state: &s)
                                return purchased.map { "Acquired \($0.name)!" }
                            }
                            if let purchased {
                                SoundEngine.shared.play(.coinTrade)
                                mode = .bartender
                                dialogueLine = "\(persona.traderName) tips his tricorn hat: \"A wise investment, Captain! May \(purchased.name) guard your voyages.\""
                            }
                        }
                    }

                    wideActionButton("Back to \(persona.bartenderName)", variant: .skyBlue) {
                        SoundEngine.shared.play(.coinTrade)
                        resetGreeting()
                    }
                }

                Button(action: closeScene) {
                    Text("Leave")
                        .frame(width: 120)
                }
                .buttonStyle(ScrollButtonStyle(.gold))
                .keyboardShortcut(.escape, modifiers: [])
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 530)
    }

    private func wideActionButton(
        _ title: String,
        variant: ScrollButtonStyle.Variant = .gold,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .frame(width: 280)
        }
        .buttonStyle(ScrollButtonStyle(variant))
        .disabled(disabled)
    }

    private func resetGreeting() {
        mode = .bartender
        let quotes = persona.greetingQuotes
        let index = abs(state.totalWeeks) % max(1, quotes.count)
        dialogueLine = quotes[index]
    }

    private func closeScene() {
        if let onClose {
            onClose()
        } else {
            controller.closeBuildingModal()
        }
    }
}
