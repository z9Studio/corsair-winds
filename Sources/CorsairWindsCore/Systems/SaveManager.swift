import Foundation

public struct SaveSlotSummary: Codable, Sendable, Identifiable, Equatable {
    public let slotID: String
    public let captainName: String
    public let mode: GameMode
    public let difficulty: DifficultyRule
    public let dateLabel: String
    public let netWorth: Int
    public let shipClass: ShipClass
    public let savedAt: Date

    public var id: String { slotID }
}

public struct PlayerMetaProfile: Codable, Sendable, Equatable {
    public var customCaptainUnlocked: Bool
    public var completedCaptains: Set<CaptainID>

    public init(customCaptainUnlocked: Bool = false, completedCaptains: Set<CaptainID> = []) {
        self.customCaptainUnlocked = customCaptainUnlocked
        self.completedCaptains = completedCaptains
    }
}

public struct SaveManager: Sendable {
    public static let ironmanSlotID = "ironman_autosave"
    public static let manualSlotIDs = ["slot_1", "slot_2", "slot_3"]

    private let directoryURL: URL

    public init(directoryURL: URL? = nil) {
        if let directoryURL {
            self.directoryURL = directoryURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: NSTemporaryDirectory())
            self.directoryURL = appSupport.appendingPathComponent("CorsairWinds", isDirectory: true)
        }
    }

    public func save(_ state: GameState, slotID: String) throws {
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(state)
        let target = fileURL(for: slotID)
        try data.write(to: target, options: .atomic)
    }

    public func load(slotID: String) throws -> GameState {
        let data = try Data(contentsOf: fileURL(for: slotID))
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(GameState.self, from: data)
    }

    public func delete(slotID: String) {
        try? FileManager.default.removeItem(at: fileURL(for: slotID))
    }

    public func listSummaries() -> [SaveSlotSummary] {
        let allSlots = [Self.ironmanSlotID] + Self.manualSlotIDs
        return allSlots.compactMap { slotID in
            let url = fileURL(for: slotID)
            guard FileManager.default.fileExists(atPath: url.path),
                  let state = try? load(slotID: slotID) else { return nil }
            let modDate = (try? FileManager.default.attributesOfItem(atPath: url.path)[.modificationDate] as? Date) ?? Date()
            return SaveSlotSummary(
                slotID: slotID,
                captainName: state.captainDisplayName,
                mode: state.mode,
                difficulty: state.difficulty,
                dateLabel: state.formattedDate,
                netWorth: state.netWorth,
                shipClass: state.ship.shipClass,
                savedAt: modDate
            )
        }
    }

    public func loadMetaProfile() -> PlayerMetaProfile {
        let url = directoryURL.appendingPathComponent("profile.json")
        guard let data = try? Data(contentsOf: url),
              let profile = try? JSONDecoder().decode(PlayerMetaProfile.self, from: data) else {
            return PlayerMetaProfile()
        }
        return profile
    }

    public func saveMetaProfile(_ profile: PlayerMetaProfile) {
        try? FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        if let data = try? JSONEncoder().encode(profile) {
            try? data.write(to: directoryURL.appendingPathComponent("profile.json"), options: .atomic)
        }
    }

    private func fileURL(for slotID: String) -> URL {
        directoryURL.appendingPathComponent("\(slotID).json")
    }
}
