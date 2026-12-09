import Foundation
import Testing
@testable import CorsairWindsCore
@testable import CorsairWindsMedia

@Suite("Orchestral Music Scores & Harbor Mapping")
struct MusicAndHarborTests {
    @Test("All 3 orchestral Caribbean tracks have valid multi-voice MIDI scores")
    func orchestralScoresValid() {
        for track in MusicTrack.allCases {
            let score = MusicScores.score(for: track)
            #expect(score.bpm >= 95 && score.bpm <= 150)
            #expect(score.totalSteps >= 64)
            #expect(score.programs.programs.count == OrchestralVoice.allCases.count)

            let allEvents = score.eventsByStep.values.flatMap { $0 }
            #expect(allEvents.count >= 120)
            for ev in allEvents {
                #expect(ev.step >= 0 && ev.step < score.totalSteps)
                #expect(ev.midi >= 24 && ev.midi <= 108)
                #expect(ev.velocity >= 20 && ev.velocity <= 127)
                #expect(ev.duration >= 1)
            }
        }
    }

    @Test("All 20 Caribbean ports map cleanly to one of the 4 regional harbor paintings")
    func allPortsMapToValidHarborArt() {
        for port in PortCatalog.allPorts {
            let key = PortCatalog.harborArtKey(for: port.id)
            #expect(ArtCatalog.hasArt(named: key), "Port \(port.id) mapped to missing harbor art \(key)")
        }
    }

    @Test("All 20 ports have Caribbean tavern/governor personas and starter port hosts Curio Master Thorne")
    func portPersonasAndStarterTraderPresent() {
        for port in PortCatalog.allPorts {
            let persona = PortPersonaCatalog.persona(for: port.id)
            #expect(!persona.tavernName.isEmpty)
            #expect(!persona.traderName.isEmpty)
            #expect(!persona.governorHallName.isEmpty)
            #expect(ArtCatalog.hasArt(named: persona.bartenderArtKey))
        }
        let portRoyale = PortPersonaCatalog.persona(for: "port_royale")
        #expect(portRoyale.tavernName == "The Blue Anchor")
        #expect(portRoyale.traderName == "Curio Master Thorne")
        #expect(portRoyale.governorHallName == "Port Royale Residency")

        let state = GameEngine.newGame(mode: .story, difficulty: .standard, captainID: .clara, customCaptainName: "", seed: 42)
        #expect(state.currentPort?.traderItemOffer != nil)
    }
}
