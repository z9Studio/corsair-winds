import SwiftUI
import CorsairWindsCore

/// Full-pane Corsair Winds wood-and-parchment Captain's Drawer board with curled scroll-arrow pagination.
public struct CaptainDrawerModalView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let tab: CaptainDrawerTab

    @State private var pageOffset: Int = 0

    public var body: some View {
        WoodParchmentBox(padding: 18, seed: 33) {
            VStack(spacing: 12) {
                ScrollRibbonHeader(title: headerTitle, fontSize: 18, minWidth: 200, arched: false)

                Group {
                    switch tab {
                    case .tasks: tasksBody
                    case .log: logBody
                    case .items: itemsBody
                    case .cargo: cargoBody
                    case .ship: shipBody
                    case .menu: menuBody
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Button { controller.activeDrawerTab = nil } label: { Text("Close").frame(width: 110) }
                    .buttonStyle(ScrollButtonStyle(.skyBlue))
                    .keyboardShortcut(.escape, modifiers: [])
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 6)
        .padding(.top, 6)
        .onChange(of: tab) { _, _ in pageOffset = 0 }
    }

    private var headerTitle: String {
        switch tab {
        case .tasks: return "TASKS"
        case .log: return "CAPTAIN'S LOG"
        case .items: return "ITEMS & RELICS"
        case .cargo: return "CARGO HOLD"
        case .ship: return state.ship.name
        case .menu: return "OPTIONS & LOGBOOK"
        }
    }

    private var tasksBody: some View {
        VStack(alignment: .leading, spacing: 8) {
            if state.mode == .story {
                let perkInfo = state.story.hasActiveAlignmentPerk ? state.currentAlignment.perkSummary : "Make 2 aligned choices to unlock faction perk"
                Text("Saga: Chapter \(min(state.storyChapter, 8))/8  •  Alignment: \(state.currentAlignment.displayName) (\(perkInfo))")
                    .font(MaritimeTheme.bodyFont(12, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkEmerald)
            }
            paginatedSheet(state.activeQuests, pageSize: 3, emptyText: "No active tasks right now. Visit any Governor's Residency to take on charters and contracts.") { quest in
                let ready = QuestEngine.canTurnIn(quest, state: state)
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(quest.title).font(MaritimeTheme.displayFont(15, weight: .bold)).foregroundStyle(MaritimeTheme.inkCrimson)
                        Spacer()
                        Text("Reward: \(quest.goldReward.goldFormatted) Gold").font(MaritimeTheme.numberFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkEmerald)
                    }
                    Text(quest.briefing).font(MaritimeTheme.bodyFont(13)).foregroundStyle(MaritimeTheme.inkDark).lineLimit(2)
                    HStack {
                        if let tid = quest.targetPortID {
                            let tag = quest.kind == .gatherIntel ? " Tavern" : (quest.kind == .huntNemesis ? " Waters" : "")
                            Text("Target: \(PortCatalog.definition(for: tid).name)\(tag)").font(MaritimeTheme.bodyFont(12, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
                        } else {
                            Text(questProgressText(quest)).font(MaritimeTheme.numberFont(12, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
                        }
                        Spacer()
                        if ready {
                            Button("Claim Reward") {
                                controller.activeDrawerTab = nil
                                controller.mutateState { s, rng in QuestEngine.turnIn(questID: quest.id, state: &s, rng: &rng) }
                            }
                            .buttonStyle(ScrollButtonStyle(.gold))
                        }
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 6).fill(MaritimeTheme.parchmentDark.opacity(0.35)))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(MaritimeTheme.inkDark.opacity(0.35), lineWidth: 1))
            }
        }
    }

    private var logBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !state.story.chronicleEntries.isEmpty {
                Text("Saga Decisions: \(state.story.chronicleEntries.prefix(2).joined(separator: " • "))")
                    .font(MaritimeTheme.bodyFont(11.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkCrimson).lineLimit(1)
            }
            paginatedSheet(state.eventLog, pageSize: 5, emptyText: "Your ship's logbook has no entries yet.") { entry in
                VStack(alignment: .leading, spacing: 2) {
                    Text("Week \(entry.week) — \(entry.title)").font(MaritimeTheme.displayFont(13, weight: .bold))
                        .foregroundStyle(entry.category == .contraband ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
                    Text(entry.message).font(MaritimeTheme.bodyFont(12)).foregroundStyle(MaritimeTheme.inkMuted).lineLimit(2)
                    Divider().overlay(MaritimeTheme.inkMuted.opacity(0.25))
                }
            }
        }
    }

    private var itemsBody: some View {
        let owned = ItemCatalog.allItems.filter { state.ownedItems.contains($0.id) }
        return paginatedSheet(owned, pageSize: 4, emptyText: "No relics or charms acquired yet. Visit port Alehouses to meet wandering relic traders.") { item in
            HStack(spacing: 12) {
                ArtImageView(item.artKey, fallbackSymbol: "sparkles")
                    .frame(width: 46, height: 46)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(MaritimeTheme.inkDark, lineWidth: 1.2))
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name).font(MaritimeTheme.displayFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
                    Text(item.description).font(MaritimeTheme.bodyFont(12)).foregroundStyle(MaritimeTheme.inkMuted).lineLimit(2)
                }
                Spacer()
            }
            .padding(.vertical, 2)
        }
    }

    private var cargoBody: some View {
        let carried = Commodity.allCases.filter { state.ship.quantity(of: $0) > 0 }
        let usable = state.ship.totalCargoCapacity - state.ship.cannonCargoFootprint
        return VStack(alignment: .leading, spacing: 10) {
            Text("Cargo Hold: \(state.ship.usedCargoSlots) / \(usable) crates (\(state.ship.cannonCargoFootprint) slots held by \(state.ship.cannons) cannons)")
                .font(MaritimeTheme.numberFont(13, weight: .bold))
                .foregroundStyle(MaritimeTheme.inkDark)

            paginatedSheet(carried, pageSize: 5, emptyText: "Your cargo hold is empty. Visit the Marketplace to load trade goods.") { good in
                let qty = state.ship.quantity(of: good)
                let localPrice = state.currentPort?.market[good]?.price ?? good.minPrice
                HStack(spacing: 10) {
                    ArtImageView(good.artKey, fallbackSymbol: "shippingbox.fill")
                        .frame(width: 38, height: 38)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(MaritimeTheme.inkDark.opacity(0.65), lineWidth: 1))
                    Text(good.displayName).font(MaritimeTheme.displayFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
                    Spacer()
                    Text("\(qty) crates • Local value \((qty * localPrice).goldFormatted)g")
                        .font(MaritimeTheme.numberFont(13, weight: .semibold))
                        .foregroundStyle(MaritimeTheme.inkEmerald)
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var shipBody: some View {
        let maxHP = state.ship.maxHull(with: state.ownedItems)
        let dmgStage = EnemyVessel.damageStage(current: state.ship.currentHull, maxHull: maxHP)
        return HStack(spacing: 26) {
            Spacer(minLength: 0)
            if let img = ShipDamageRenderer.image(for: state.ship.shipClass.artKey, damageStage: dmgStage) {
                Image(nsImage: img).resizable().aspectRatio(contentMode: .fit).frame(width: 240, height: 225)
            } else {
                ArtImageView(state.ship.shipClass.artKey, fallbackSymbol: "sailboat.fill", contentMode: .fit).frame(width: 240, height: 225)
            }
            VStack(alignment: .leading, spacing: 8) {
                statLine("Type:", state.ship.shipClass.displayName)
                statLine("Hull Strength:", "\(state.ship.currentHull) / \(maxHP)")
                statLine("Cannons:", "\(state.ship.cannons) / \(state.ship.shipClass.maxGuns)")
                statLine("Reload Speed:", String(format: "%.1fs", state.ship.reloadSeconds))
                statLine("Cargo Space:", "\(state.ship.totalCargoCapacity)")
                statLine("Special Ability:", state.ship.trait.displayName)
                statLine("Monthly Upkeep:", "\(state.ship.monthlyUpkeep(with: state.ownedItems).goldFormatted) Gold")
                statLine("Ordnance:", "Fire \(state.ship.ammoCount(of: .firePots)) • Chain \(state.ship.ammoCount(of: .chainShot)) • Idol \(state.ship.ammoCount(of: .idolBombs))")
            }
            Spacer(minLength: 0)
        }
    }

    private var menuBody: some View {
        VStack(spacing: 14) {
            Spacer(minLength: 0)
            HStack(spacing: 12) {
                Button(controller.isMusicMuted ? "Music: OFF" : "Music: ON") { controller.isMusicMuted.toggle() }.buttonStyle(ScrollButtonStyle(.gold))
                Button(controller.isMuted ? "Sound FX: OFF" : "Sound FX: ON") { controller.isMuted.toggle() }.buttonStyle(ScrollButtonStyle(.gold))
            }
            if state.difficulty == .standard {
                HStack(spacing: 10) {
                    ForEach(SaveManager.manualSlotIDs, id: \.self) { slot in
                        Button("Save \(slot.replacingOccurrences(of: "_", with: " ").capitalized)") { controller.saveManual(slotID: slot) }
                            .buttonStyle(ScrollButtonStyle(.parchment))
                    }
                }
            } else {
                Text("Ironman Mode active — your logbook auto-saves every voyage.")
                    .font(MaritimeTheme.bodyFont(13, weight: .semibold)).foregroundStyle(MaritimeTheme.inkCrimson)
            }
            Button("Return to Title Screen") {
                controller.closeBuildingModal()
                controller.screen = .title
                controller.refreshSaves()
            }
            .buttonStyle(ScrollButtonStyle(.crimson))
            Spacer(minLength: 0)
        }
    }

    private func paginatedSheet<Item: Identifiable, Row: View>(_ items: [Item], pageSize: Int, emptyText: String, @ViewBuilder row: @escaping (Item) -> Row) -> some View {
        let maxPage = items.isEmpty ? 0 : (items.count - 1) / pageSize
        let safePage = min(max(0, pageOffset), maxPage)
        let start = safePage * pageSize
        let slice = items.isEmpty ? [] : Array(items[start..<min(start + pageSize, items.count)])
        return HStack(alignment: .top, spacing: 12) {
            if slice.isEmpty {
                Text(emptyText).font(MaritimeTheme.bodyFont(14)).foregroundStyle(MaritimeTheme.inkMuted).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(slice, content: row)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            VStack {
                HandDrawnScrollArrowButton(pointsUp: true, enabled: safePage > 0) { pageOffset = max(0, safePage - 1) }.accessibilityLabel("Previous Page")
                Spacer()
                if maxPage > 0 {
                    Text("\(safePage + 1)/\(maxPage + 1)").font(MaritimeTheme.numberFont(11, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
                }
                Spacer()
                HandDrawnScrollArrowButton(pointsUp: false, enabled: safePage < maxPage) { pageOffset = min(maxPage, safePage + 1) }.accessibilityLabel("Next Page")
            }
            .padding(.vertical, 2)
        }
    }

    private func questProgressText(_ quest: Quest) -> String {
        switch quest.kind {
        case .amassWealth: return "Net Worth: \(state.netWorth.goldFormatted) / \(quest.requiredQuantity.goldFormatted) Gold"
        case .huntPirates, .huntNemesis, .liberatePort: return "Progress: \(quest.progressCount) / \(quest.requiredQuantity)"
        case .deliverGoods, .deliverDispatch, .gatherIntel: return "Required: \(quest.requiredQuantity)"
        }
    }

    private func statLine(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(MaritimeTheme.displayFont(13, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted).frame(width: 135, alignment: .leading)
            Text(value).font(MaritimeTheme.numberFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
        }
    }
}
