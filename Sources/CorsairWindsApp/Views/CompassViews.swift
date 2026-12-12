import SwiftUI
import CorsairWindsCore

/// "Port Royale falls in N weeks" line, red in the last 12 weeks of a loop.
struct CompassDoomClock: View {
    let state: GameState
    let compass: CompassState

    var body: some View {
        let weeksLeft = CompassEngine.weeksUntilDoom(state)
        Label("Port Royale falls in \(weeksLeft) weeks · Loop \(compass.loop)", systemImage: "hourglass")
            .font(MaritimeTheme.numberFont(11.5, weight: .bold))
            .foregroundStyle(weeksLeft <= 12 ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
            .lineLimit(2)
            .multilineTextAlignment(.center)
    }
}

/// Known chronicle events for the Captain's Log: recent past dimmed, up to 12 upcoming.
struct CompassVisionsView: View {
    let state: GameState
    let compass: CompassState

    var body: some View {
        let known = ChronicleEngine.schedule(for: state).filter { compass.knownEventIDs.contains($0.id) }
        let past = known.filter { $0.week + $0.duration <= state.totalWeeks }.suffix(4)
        let upcoming = known.filter { $0.week + $0.duration > state.totalWeeks }.prefix(12)
        VStack(alignment: .leading, spacing: 6) {
            Text("Compass Visions · \(compass.knownEventIDs.count) memories")
                .font(MaritimeTheme.displayFont(14, weight: .bold)).foregroundStyle(MaritimeTheme.inkCrimson)
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    if known.isEmpty {
                        Text("No visions yet. Dock where history happens, or buy a round and listen.")
                            .font(MaritimeTheme.bodyFont(12)).foregroundStyle(MaritimeTheme.inkMuted)
                    }
                    ForEach(Array(past) + Array(upcoming)) { event in
                        let isPast = event.week + event.duration <= state.totalWeeks
                        Text("\(GameState.formatDate(week: event.week)) · \(PortCatalog.definition(for: event.portID).name) · \(event.summary)")
                            .font(MaritimeTheme.bodyFont(12, weight: isPast ? .regular : .semibold))
                            .foregroundStyle(isPast ? MaritimeTheme.inkMuted.opacity(0.6) : MaritimeTheme.inkDark)
                            .strikethrough(isPast)
                            .lineLimit(2)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Replaces the game-over overlay in the Shattered Compass mode.
struct CompassRewindOverlay: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let compass: CompassState

    var body: some View {
        let doomed = state.gameOverReason == CompassEngine.doomReason
        ZStack {
            Color.black.opacity(0.76).ignoresSafeArea()
            WoodParchmentBox(padding: 26) {
                VStack(spacing: 16) {
                    ScrollRibbonHeader(title: "The Compass Shatters", fontSize: 20, minWidth: 320, arched: false)
                    TypewriterDialogueView(
                        (doomed ? "Week 96. " : "") + (state.gameOverReason ?? "Your voyage ends."),
                        fontSize: 14.5, alignment: .leading
                    )
                    .foregroundStyle(MaritimeTheme.inkCrimson)
                    .frame(width: 560)
                    HStack(spacing: 24) {
                        stat("Cause", doomed ? "Doom" : "Death")
                        stat("Loop", "\(compass.loop)")
                        stat("Memories", "\(compass.knownEventIDs.count)")
                        stat("Best Net Worth", "\(max(compass.bestNetWorth, state.netWorth).goldFormatted)g")
                    }
                    Button("Return to January 1665") { controller.rewindCompassLoop() }
                        .buttonStyle(ScrollButtonStyle(.gold))
                }
            }
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(label).font(MaritimeTheme.bodyFont(11, weight: .medium)).foregroundStyle(MaritimeTheme.inkMuted)
            Text(value).font(MaritimeTheme.numberFont(18, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
        }
    }
}
