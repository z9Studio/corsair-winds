import Foundation

public enum MusicTrack: String, CaseIterable, Sendable {
    case titleAndSea
    case portHarbor
    case navalCombat
}

public enum OrchestralVoice: Int, CaseIterable, Sendable {
    case lead = 0
    case harmony = 1
    case guitar = 2
    case harpsichord = 3
    case bass = 4
    case percussion = 5
}

public struct NoteEvent: Sendable {
    public let step: Int        // 1/8th-note grid index (2 steps = 1 beat)
    public let duration: Int    // in steps
    public let midi: UInt8
    public let velocity: UInt8
    public let voice: OrchestralVoice

    public init(_ step: Int, _ duration: Int, _ midi: UInt8, _ velocity: UInt8, _ voice: OrchestralVoice) {
        self.step = step
        self.duration = duration
        self.midi = midi
        self.velocity = velocity
        self.voice = voice
    }
}

public struct TrackProgramSet: Sendable {
    public let programs: [OrchestralVoice: UInt8]
    public let volumes: [OrchestralVoice: Float]
}

public struct MusicScore: Sendable {
    public let track: MusicTrack
    public let bpm: Double
    public let totalSteps: Int
    public let programs: TrackProgramSet
    public let eventsByStep: [Int: [NoteEvent]]
}

public enum MusicScores {
    public static func score(for track: MusicTrack) -> MusicScore {
        switch track {
        case .titleAndSea: return buildTitleAndSeaScore()
        case .portHarbor: return buildPortHarborScore()
        case .navalCombat: return buildNavalCombatScore()
        }
    }

    // 1. "Corsair Winds Over the Main" — 116 BPM, D Dorian / D Minor Sea-Shanty Adventure (128 eighth-steps = 16 bars of 4/4)
    private static func buildTitleAndSeaScore() -> MusicScore {
        var events: [NoteEvent] = []
        let chords: [(root: UInt8, triad: [UInt8])] = [
            (50, [62, 65, 69]), (48, [60, 64, 67]), (46, [58, 62, 65]), (45, [57, 61, 64]),
            (50, [62, 65, 69]), (53, [65, 69, 72]), (48, [60, 64, 67]), (45, [57, 61, 64]),
            (53, [65, 69, 72]), (48, [60, 64, 67]), (46, [58, 62, 65]), (50, [62, 65, 69]),
            (46, [58, 62, 65]), (48, [60, 64, 67]), (45, [57, 61, 64]), (50, [62, 65, 69])
        ]
        for (bar, ch) in chords.enumerated() {
            let b = bar * 8
            events.append(NoteEvent(b, 6, ch.root, 78, .bass))
            events.append(NoteEvent(b + 6, 2, ch.root + 7, 64, .bass))
            for note in ch.triad { events.append(NoteEvent(b, 7, note, 46, .harmony)) }
            let arp: [Int] = [0, 1, 2, 1, 0, 2, 1, 2]
            for s in 0..<8 {
                let vel: UInt8 = (s == 0 || s == 4) ? 74 : 56
                events.append(NoteEvent(b + s, 2, ch.triad[arp[s]], vel, .guitar))
            }
            events.append(NoteEvent(b, 2, ch.triad[0] + 12, 48, .harpsichord))
            events.append(NoteEvent(b + 4, 2, ch.triad[2] + 12, 44, .harpsichord))
            events.append(NoteEvent(b, 2, ch.root - 12, 62, .percussion))
            if bar % 2 == 1 { events.append(NoteEvent(b + 6, 2, ch.root - 12, 52, .percussion)) }
        }
        // Soaring Flute/Violin melody across 16 bars (A - A' - B - A'')
        let melody: [(Int, Int, UInt8, UInt8)] = [
            (0, 3, 74, 88), (3, 1, 77, 82), (4, 2, 81, 92), (6, 2, 79, 84),
            (8, 3, 76, 86), (11, 1, 72, 78), (12, 4, 79, 88),
            (16, 2, 77, 86), (18, 2, 74, 82), (20, 2, 77, 86), (22, 2, 79, 88),
            (24, 6, 81, 92), (30, 2, 79, 82),
            (32, 3, 74, 88), (35, 1, 77, 84), (36, 2, 81, 94), (38, 2, 84, 96),
            (40, 3, 86, 98), (43, 1, 84, 88), (44, 4, 81, 92),
            (48, 2, 79, 86), (50, 2, 76, 82), (52, 2, 79, 88), (54, 2, 77, 84),
            (56, 6, 76, 86), (62, 2, 73, 80),
            // Section B — Sunlit F Major lift
            (64, 3, 81, 92), (67, 1, 84, 90), (68, 2, 86, 96), (70, 2, 84, 90),
            (72, 3, 79, 88), (75, 1, 81, 86), (76, 4, 84, 94),
            (80, 2, 82, 90), (82, 2, 81, 88), (84, 2, 79, 86), (86, 2, 77, 84),
            (88, 6, 81, 92), (94, 2, 77, 82),
            // Resolution
            (96, 3, 77, 88), (99, 1, 79, 86), (100, 2, 81, 92), (102, 2, 77, 86),
            (104, 3, 79, 90), (107, 1, 76, 84), (108, 4, 72, 84),
            (112, 2, 73, 84), (114, 2, 76, 88), (116, 2, 79, 92), (118, 2, 81, 94),
            (120, 7, 74, 90)
        ]
        for m in melody { events.append(NoteEvent(m.0, m.1, m.2, m.3, .lead)) }
        let programs = TrackProgramSet(
            programs: [.lead: 73, .harmony: 48, .guitar: 24, .harpsichord: 6, .bass: 42, .percussion: 47],
            volumes: [.lead: 0.72, .harmony: 0.34, .guitar: 0.56, .harpsichord: 0.34, .bass: 0.52, .percussion: 0.42]
        )
        return MusicScore(track: .titleAndSea, bpm: 114, totalSteps: 128, programs: programs, eventsByStep: group(events))
    }

    // 2. "Sunlit Caribbean Market" — 108 BPM, G Major / E Minor cheerful Spanish Guitar + Marimba + Flute + Harpsichord
    private static func buildPortHarborScore() -> MusicScore {
        var events: [NoteEvent] = []
        let chords: [(root: UInt8, triad: [UInt8])] = [
            (43, [55, 59, 62]), (50, [62, 66, 69]), (52, [59, 64, 67]), (48, [60, 64, 67]),
            (43, [55, 59, 62]), (48, [60, 64, 67]), (45, [57, 60, 64]), (50, [62, 66, 69]),
            (52, [59, 64, 67]), (47, [59, 63, 66]), (52, [59, 64, 67]), (48, [60, 64, 67]),
            (43, [55, 59, 62]), (45, [57, 60, 64]), (50, [62, 66, 69]), (43, [55, 59, 62])
        ]
        for (bar, ch) in chords.enumerated() {
            let b = bar * 8
            // Bouncy Caribbean bassline (clave syncopation)
            events.append(NoteEvent(b, 3, ch.root, 74, .bass))
            events.append(NoteEvent(b + 3, 2, ch.root + 7, 64, .bass))
            events.append(NoteEvent(b + 6, 2, ch.root + 5, 62, .bass))
            // Syncopated Spanish Nylon Guitar strums
            for note in ch.triad {
                events.append(NoteEvent(b, 2, note, 68, .guitar))
                events.append(NoteEvent(b + 3, 2, note, 62, .guitar))
                events.append(NoteEvent(b + 6, 2, note, 64, .guitar))
            }
            // Tropical Marimba / Steel Drum sparkle (harmony voice)
            events.append(NoteEvent(b + 1, 2, ch.triad[2] + 12, 64, .harmony))
            events.append(NoteEvent(b + 4, 2, ch.triad[1] + 12, 60, .harmony))
            events.append(NoteEvent(b + 7, 1, ch.triad[0] + 12, 58, .harmony))
            // Baroque Harpsichord flourish
            events.append(NoteEvent(b + 2, 1, ch.triad[0] + 12, 46, .harpsichord))
            events.append(NoteEvent(b + 5, 1, ch.triad[2] + 12, 44, .harpsichord))
            // Light Caribbean percussion pulse
            events.append(NoteEvent(b, 1, 60, 48, .percussion))
            events.append(NoteEvent(b + 3, 1, 67, 42, .percussion))
            events.append(NoteEvent(b + 6, 1, 64, 45, .percussion))
        }
        // Cheerful Wooden Recorder / Flute harbor melody
        let melody: [(Int, Int, UInt8, UInt8)] = [
            (0, 2, 79, 86), (2, 1, 83, 82), (3, 2, 86, 90), (5, 1, 83, 80), (6, 2, 81, 84),
            (8, 3, 78, 84), (11, 1, 81, 82), (12, 4, 83, 88),
            (16, 2, 79, 86), (18, 2, 76, 82), (20, 2, 79, 86), (22, 2, 83, 90),
            (24, 3, 84, 92), (27, 1, 83, 86), (28, 4, 79, 86),
            (32, 2, 83, 88), (34, 2, 86, 92), (36, 2, 88, 94), (38, 2, 86, 88),
            (40, 3, 84, 90), (43, 1, 83, 84), (44, 4, 79, 86),
            (48, 2, 81, 86), (50, 2, 79, 82), (52, 2, 76, 82), (54, 2, 79, 86),
            (56, 6, 78, 86), (62, 2, 74, 78),
            // B Section — spirited merchant dance
            (64, 2, 76, 86), (66, 1, 79, 84), (67, 2, 83, 90), (69, 1, 84, 88), (70, 2, 83, 86),
            (72, 3, 78, 86), (75, 1, 81, 84), (76, 4, 83, 90),
            (80, 2, 88, 92), (82, 2, 86, 88), (84, 2, 83, 88), (86, 2, 79, 84),
            (88, 6, 84, 92), (94, 2, 83, 84),
            (96, 2, 86, 92), (98, 2, 83, 88), (100, 2, 79, 86), (102, 2, 74, 82),
            (104, 2, 76, 84), (106, 2, 79, 86), (108, 2, 81, 88), (110, 2, 84, 90),
            (112, 3, 83, 90), (115, 1, 81, 86), (116, 2, 78, 84), (118, 2, 81, 86),
            (120, 7, 79, 90)
        ]
        for m in melody { events.append(NoteEvent(m.0, m.1, m.2, m.3, .lead)) }
        let programs = TrackProgramSet(
            programs: [.lead: 74, .harmony: 12, .guitar: 24, .harpsichord: 6, .bass: 32, .percussion: 114],
            volumes: [.lead: 0.64, .harmony: 0.56, .guitar: 0.64, .harpsichord: 0.34, .bass: 0.54, .percussion: 0.42]
        )
        return MusicScore(track: .portHarbor, bpm: 108, totalSteps: 128, programs: programs, eventsByStep: group(events))
    }

    // 3. "Broadsides at Dusk" — 138 BPM, D Minor urgent battle orchestral brass, strings ostinato & timpani (64 steps = 8 intense bars)
    private static func buildNavalCombatScore() -> MusicScore {
        var events: [NoteEvent] = []
        let roots: [UInt8] = [50, 50, 46, 48, 50, 46, 45, 45]
        let ostinatoOffsets: [UInt8] = [0, 0, 3, 0, 7, 0, 5, 3]
        for (bar, root) in roots.enumerated() {
            let b = bar * 8
            events.append(NoteEvent(b, 4, root - 12, 92, .bass))
            events.append(NoteEvent(b + 4, 4, root - 12, 86, .bass))
            for s in 0..<8 {
                let vel: UInt8 = (s % 2 == 0) ? 84 : 66
                events.append(NoteEvent(b + s, 1, root + 12 + ostinatoOffsets[s], vel, .harmony))
                if s == 0 || s == 3 || s == 6 {
                    events.append(NoteEvent(b + s, 2, root - 12, 94, .percussion))
                }
            }
            events.append(NoteEvent(b, 2, root + 12, 74, .harpsichord))
            events.append(NoteEvent(b + 4, 2, root + 19, 72, .harpsichord))
        }
        // Heroic French Horn / Brass battle theme
        let brass: [(Int, Int, UInt8, UInt8)] = [
            (0, 3, 62, 96), (3, 1, 65, 92), (4, 2, 69, 100), (6, 2, 67, 94),
            (8, 3, 69, 98), (11, 1, 72, 96), (12, 4, 74, 104),
            (16, 3, 70, 96), (19, 1, 69, 92), (20, 2, 67, 94), (22, 2, 65, 92),
            (24, 4, 67, 96), (28, 4, 72, 100),
            (32, 3, 74, 102), (35, 1, 72, 94), (36, 2, 69, 98), (38, 2, 65, 94),
            (40, 3, 70, 98), (43, 1, 69, 94), (44, 4, 67, 96),
            (48, 2, 69, 100), (50, 2, 67, 94), (52, 2, 65, 94), (54, 2, 64, 96),
            (56, 7, 69, 104)
        ]
        for n in brass {
            events.append(NoteEvent(n.0, n.1, n.2, n.3, .lead))
            events.append(NoteEvent(n.0, n.1, n.2 + 12, UInt8(max(40, Int(n.3) - 20)), .guitar))
        }
        let programs = TrackProgramSet(
            programs: [.lead: 60, .harmony: 48, .guitar: 56, .harpsichord: 45, .bass: 42, .percussion: 47],
            volumes: [.lead: 0.78, .harmony: 0.56, .guitar: 0.44, .harpsichord: 0.46, .bass: 0.64, .percussion: 0.72]
        )
        return MusicScore(track: .navalCombat, bpm: 138, totalSteps: 64, programs: programs, eventsByStep: group(events))
    }

    private static func group(_ list: [NoteEvent]) -> [Int: [NoteEvent]] {
        Dictionary(grouping: list, by: \.step)
    }
}
