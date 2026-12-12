import Combine
import Foundation
import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

public enum AppScreen: Equatable {
    case title
    case newGame
    case playing
}

public enum WorkspaceMode: Equatable {
    case portHarbor
    case seaChart
}

public enum CaptainDrawerTab: String, CaseIterable, Identifiable, Equatable {
    case tasks, log, items, cargo, ship, empire, menu
    public var id: String { rawValue }
}

@MainActor
public final class GameController: ObservableObject {
    @Published public var screen: AppScreen = .title {
        didSet { syncMusicTrack() }
    }
    @Published public var preferredNewGameMode: GameMode = .story
    @Published public var workspaceMode: WorkspaceMode = .portHarbor {
        didSet { syncMusicTrack() }
    }
    @Published public var state: GameState?
    @Published public var selectedBuilding: BuildingType = .marketplace
    @Published public var activeBuildingModal: BuildingType?
    @Published public var activeDrawerTab: CaptainDrawerTab?
    @Published public var toastBanner: (title: String, message: String, isWarning: Bool)?
    @Published public var isSailingAnimationActive: Bool = false
    @Published public var isFastSailing: Bool = false
    @Published public var sailingPlan: SailingVoyagePlan?
    @Published public var pendingEncounter: PendingEncounterAlert?
    public var onCombatVisualEvents: (([CombatVisualEvent]) -> Void)?
    var stagedVoyageState: GameState?
    var stagedVoyageOutcome: VoyageOutcome?
    @Published public var isMuted: Bool = false {
        didSet { SoundEngine.shared.isMuted = isMuted }
    }
    @Published public var isMusicMuted: Bool = false {
        didSet { MusicEngine.shared.isMusicMuted = isMusicMuted }
    }
    @Published public var saveSummaries: [SaveSlotSummary] = []
    @Published public var metaProfile: PlayerMetaProfile = PlayerMetaProfile()

    let saveManager: SaveManager
    var rng: SeededRandom
    var activeSlotID: String = SaveManager.manualSlotIDs[0]
    private var toastTask: Task<Void, Never>?

    public init(saveManager: SaveManager = SaveManager()) {
        self.saveManager = saveManager
        self.rng = SeededRandom(seed: UInt64.random(in: 1...UInt64.max))
        refreshSaves()
    }

    public func startAudioIfNeeded() {
        SoundEngine.shared.startAmbientOcean()
        syncMusicTrack()
    }

    public func refreshSaves() {
        saveSummaries = saveManager.listSummaries()
        metaProfile = saveManager.loadMetaProfile()
    }

    public func startNewGame(mode: GameMode, difficulty: DifficultyRule, captainID: CaptainID, customName: String) {
        let seed = UInt64.random(in: 1...UInt64.max)
        rng = SeededRandom(seed: seed &+ 17)
        let newState = GameEngine.newGame(mode: mode, difficulty: difficulty, captainID: captainID, customCaptainName: customName, seed: seed)
        state = newState
        selectedBuilding = .marketplace
        activeBuildingModal = nil
        activeDrawerTab = nil
        pendingEncounter = nil
        sailingPlan = nil
        stagedVoyageState = nil
        stagedVoyageOutcome = nil
        isSailingAnimationActive = false
        workspaceMode = .portHarbor
        activeSlotID = difficulty.autosaves ? SaveManager.ironmanSlotID : SaveManager.manualSlotIDs[0]
        screen = .playing
        startAudioIfNeeded()
        SoundEngine.shared.play(.shipBell)
        if difficulty.autosaves { persistCurrentState() }
        showToast(title: "Anchors Aweigh", message: "Welcome to \(PortCatalog.definition(for: newState.currentPortID).name), \(newState.captainDisplayName)!")
    }

    public func loadGame(slotID: String) {
        do {
            let loaded = try saveManager.load(slotID: slotID)
            state = loaded
            rng = SeededRandom(seed: loaded.seed ^ UInt64(loaded.totalWeeks + 99))
            activeSlotID = slotID
            selectedBuilding = .marketplace
            activeBuildingModal = nil
            activeDrawerTab = nil
            pendingEncounter = nil
            sailingPlan = nil
            stagedVoyageState = nil
            stagedVoyageOutcome = nil
            isSailingAnimationActive = false
            workspaceMode = .portHarbor
            screen = .playing
            startAudioIfNeeded()
            SoundEngine.shared.play(.shipBell)
        } catch {
            showToast(title: "Load Failed", message: error.localizedDescription, isWarning: true)
        }
    }

    public func openBuilding(_ building: BuildingType) {
        guard state?.currentPort?.hasBuilding(building) == true else { return }
        activeDrawerTab = nil
        selectedBuilding = building
        activeBuildingModal = building
        SoundEngine.shared.play(.coinTrade)
    }

    public func openDrawer(_ tab: CaptainDrawerTab) {
        activeBuildingModal = nil
        activeDrawerTab = (activeDrawerTab == tab) ? nil : tab
        SoundEngine.shared.play(.coinTrade)
    }

    public func closeBuildingModal() {
        activeBuildingModal = nil
        activeDrawerTab = nil
    }

    public func resolveStoryScene(choiceID: String?) {
        SoundEngine.shared.play(.coinTrade)
        activeBuildingModal = nil
        activeDrawerTab = nil
        mutateState { s, _ in
            StoryEngine.resolvePendingScene(choiceID: choiceID, state: &s)
        }
    }

    public func saveManual(slotID: String) {
        guard let current = state, current.difficulty == .standard else { return }
        do {
            try saveManager.save(current, slotID: slotID)
            activeSlotID = slotID
            refreshSaves()
            SoundEngine.shared.play(.coinTrade)
            showToast(title: "Logbook Saved", message: "Saved your voyage to \(slotID.replacingOccurrences(of: "_", with: " ").capitalized).")
        } catch {
            showToast(title: "Save Error", message: error.localizedDescription, isWarning: true)
        }
    }

    public func performTrade(buy: Bool, commodity: Commodity, quantity: Int, warehouse: Bool = false) {
        guard var current = state else { return }
        do {
            let msg = buy
                ? "Bought \(quantity) \(commodity.displayName) for \((try EconomyEngine.buy(commodity: commodity, quantity: quantity, state: &current, warehouse: warehouse)).goldFormatted)."
                : "Sold \(quantity) \(commodity.displayName) for \((try EconomyEngine.sell(commodity: commodity, quantity: quantity, state: &current, warehouse: warehouse)).goldFormatted)."
            state = current
            SoundEngine.shared.play(.coinTrade)
            showToast(title: buy ? (warehouse ? "Vault Stocked" : "Cargo Loaded") : "Cargo Sold", message: msg)
        } catch {
            SoundEngine.shared.play(.errorBuzz)
            showToast(title: "Trade Blocked", message: error.localizedDescription, isWarning: true)
        }
    }

    public func mutateState(_ block: (inout GameState, inout SeededRandom) throws -> String?) {
        guard var current = state else { return }
        do {
            let msg = try block(&current, &rng)
            state = current
            if current.isVictory { recordVictoryMeta(for: current) }
            if current.difficulty.autosaves { persistCurrentState() }
            if let msg, !msg.isEmpty { showToast(title: "Update", message: msg) }
        } catch {
            SoundEngine.shared.play(.errorBuzz)
            showToast(title: "Action Failed", message: error.localizedDescription, isWarning: true)
        }
    }

    public func showToast(title: String, message: String, isWarning: Bool = false) {
        toastTask?.cancel()
        toastBanner = (title: title, message: message, isWarning: isWarning)
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled else { return }
            self?.toastBanner = nil
        }
    }

    func syncMusicTrack() {
        if screen != .playing {
            MusicEngine.shared.play(track: .titleAndSea)
        } else if state?.combat != nil {
            MusicEngine.shared.play(track: .navalCombat)
        } else if workspaceMode == .portHarbor {
            MusicEngine.shared.play(track: .portHarbor)
        } else {
            MusicEngine.shared.play(track: .titleAndSea)
        }
    }

    func persistCurrentState() {
        guard let current = state else { return }
        do {
            try saveManager.save(current, slotID: activeSlotID)
        } catch {
            showToast(title: "Save Error", message: error.localizedDescription, isWarning: true)
        }
    }

    func recordVictoryMeta(for current: GameState) {
        var meta = saveManager.loadMetaProfile()
        meta.customCaptainUnlocked = true
        meta.completedCaptains.insert(current.captainID)
        saveManager.saveMetaProfile(meta)
        metaProfile = meta
        SoundEngine.shared.play(.victoryFanfare)
    }
}
