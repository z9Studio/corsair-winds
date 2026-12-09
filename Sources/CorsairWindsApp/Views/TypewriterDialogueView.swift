import SwiftUI
import CorsairWindsMedia

/// Authentic Corsair Winds character-by-character typewriter text release with zero word-wrap reflow and click-to-complete.
public struct TypewriterDialogueView: View {
    let fullText: String
    var fontSize: CGFloat
    var alignment: TextAlignment
    var lineLimit: Int?
    var playSound: Bool

    @State private var visibleCount: Int = 0
    @State private var typeTask: Task<Void, Never>?

    public init(
        _ fullText: String,
        fontSize: CGFloat = 14.5,
        alignment: TextAlignment = .leading,
        lineLimit: Int? = nil,
        playSound: Bool = true
    ) {
        self.fullText = fullText
        self.fontSize = fontSize
        self.alignment = alignment
        self.lineLimit = lineLimit
        self.playSound = playSound
    }

    /// Pre-lays out the entire string with transparent unrevealed characters so words never jump across lines mid-typing.
    private var attributedDisplay: AttributedString {
        guard visibleCount < fullText.count else {
            var complete = AttributedString(fullText)
            complete.foregroundColor = MaritimeTheme.inkDark
            return complete
        }
        let splitIdx = fullText.index(fullText.startIndex, offsetBy: max(0, min(visibleCount, fullText.count)))
        var revealed = AttributedString(String(fullText[..<splitIdx]))
        revealed.foregroundColor = MaritimeTheme.inkDark

        var hidden = AttributedString(String(fullText[splitIdx...]))
        hidden.foregroundColor = .clear
        revealed.append(hidden)
        return revealed
    }

    private var frameAlignment: Alignment {
        switch alignment {
        case .center: return .center
        case .trailing: return .trailing
        default: return .leading
        }
    }

    public var body: some View {
        Text(attributedDisplay)
            .font(MaritimeTheme.bodyFont(fontSize))
            .multilineTextAlignment(alignment)
            .lineLimit(lineLimit)
            .fixedSize(horizontal: false, vertical: lineLimit == nil)
            .frame(maxWidth: .infinity, alignment: frameAlignment)
            .contentShape(Rectangle())
            .onTapGesture {
                typeTask?.cancel()
                visibleCount = fullText.count
            }
            .onAppear { startTyping() }
            .onChange(of: fullText) { _, _ in startTyping() }
            .onDisappear { typeTask?.cancel() }
    }

    private func startTyping() {
        typeTask?.cancel()
        let chars = Array(fullText)
        let total = chars.count
        guard total > 0 else {
            visibleCount = 0
            return
        }
        visibleCount = 0
        typeTask = Task { @MainActor in
            var tickCounter = 0
            for idx in 0..<total {
                guard !Task.isCancelled else { return }
                let ch = chars[idx]
                visibleCount = idx + 1
                if playSound && !ch.isWhitespace {
                    if tickCounter % 2 == 0 {
                        SoundEngine.shared.playTypeTick()
                    }
                    tickCounter += 1
                }
                let delayNs = Self.delayNanoseconds(after: ch)
                try? await Task.sleep(nanoseconds: delayNs)
            }
        }
    }

    private static func delayNanoseconds(after ch: Character) -> UInt64 {
        if ch == "." || ch == "!" || ch == "?" {
            return 135_000_000
        }
        if ch == "," || ch == ";" || ch == ":" || ch == "—" {
            return 75_000_000
        }
        if ch.isWhitespace {
            return 15_000_000
        }
        return 25_000_000
    }
}
