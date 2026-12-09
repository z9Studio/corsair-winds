import AppKit
import SwiftUI
import CorsairWindsMedia

/// Renders full-size hand-lettered display text curved along `ui_scroll_banner.png`, widening the ribbon horizontally for long titles so letters stay large and strictly inside the central arch.
struct ArchedBannerTextView: View {
    static let bannerAspectRatio: CGFloat = 720.0 / 169.0
    private static let safeArchSpanFraction: CGFloat = 0.47
    private static let maxBannerWidth: CGFloat = 680.0

    let title: String
    let fontSize: CGFloat
    let bannerWidth: CGFloat
    let bannerHeight: CGFloat

    private struct GlyphPlacement {
        let character: String
        let x: CGFloat
        let y: CGFloat
        let angleRadians: Double
    }

    /// Computes proportional `(width, height)` for the arched scroll so long titles expand horizontally instead of shrinking into tiny text.
    static func bannerDimensions(title: String, fontSize: CGFloat, minWidth: CGFloat) -> CGSize {
        let readableSize = max(17.5, fontSize)
        let bannerH = max(68, readableSize * 3.35)
        let prefixes = measurePrefixWidths(chars: Array(title), size: readableSize)
        let rawTextWidth = prefixes.last ?? 120
        let neededWidth = rawTextWidth / safeArchSpanFraction
        let naturalMinW = max(bannerH * bannerAspectRatio, minWidth + 86)
        let bannerW = min(maxBannerWidth, max(naturalMinW, neededWidth))
        return CGSize(width: bannerW, height: bannerH)
    }

    var body: some View {
        let layout = computeLayout()
        ZStack {
            if let nsImage = ArtCatalog.image(named: "ui_scroll_banner") {
                Image(nsImage: nsImage)
                    .resizable()
                    .frame(width: bannerWidth, height: bannerHeight)
                    .shadow(color: .black.opacity(0.45), radius: 5, y: 3)
            }

            Canvas { ctx, _ in
                for glyph in layout.glyphs {
                    var layer = ctx
                    layer.translateBy(x: glyph.x, y: glyph.y)
                    layer.rotate(by: .radians(glyph.angleRadians))
                    let text = Text(glyph.character)
                        .font(MaritimeTheme.displayFont(layout.effectiveFontSize, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkDark)
                    layer.draw(layer.resolve(text), at: .zero, anchor: .center)
                }
            }
            .frame(width: bannerWidth, height: bannerHeight)
        }
        .frame(width: bannerWidth, height: bannerHeight)
        .allowsHitTesting(false)
        .accessibilityLabel(title)
    }

    private func computeLayout() -> (effectiveFontSize: CGFloat, glyphs: [GlyphPlacement]) {
        let chars = Array(title)
        guard !chars.isEmpty, bannerWidth > 10, bannerHeight > 10 else {
            return (fontSize, [])
        }

        let maxSpan = bannerWidth * Self.safeArchSpanFraction
        var effectiveSize = min(max(17.5, fontSize), bannerHeight * 0.34)
        var prefixes = Self.measurePrefixWidths(chars: chars, size: effectiveSize)
        var totalWidth = max(1, prefixes.last ?? 1)

        // Only scales down if title exceeds maxBannerWidth (680pt); normal/long game titles stay 100% full size
        if totalWidth > maxSpan {
            effectiveSize *= (maxSpan / totalWidth) * 0.985
            prefixes = Self.measurePrefixWidths(chars: chars, size: effectiveSize)
            totalWidth = max(1, prefixes.last ?? 1)
        }

        let horizontalFit = min(1.0, maxSpan / totalWidth)
        let slopeScale = Double(bannerHeight / bannerWidth) * 3.88
        var placements: [GlyphPlacement] = []
        placements.reserveCapacity(chars.count)

        for idx in chars.indices {
            guard !chars[idx].isWhitespace else { continue }
            let startX = idx == 0 ? 0 : prefixes[idx - 1]
            let endX = prefixes[idx]
            let offsetFromCenter = ((startX + endX) * 0.5 - totalWidth * 0.5) * horizontalFit
            let u = offsetFromCenter / bannerWidth

            let x = bannerWidth * 0.5 + offsetFromCenter
            let y = bannerHeight * (0.292 + 1.94 * u * u)
            let angle = atan(slopeScale * Double(u))

            placements.append(
                GlyphPlacement(
                    character: String(chars[idx]),
                    x: x,
                    y: y,
                    angleRadians: angle
                )
            )
        }
        return (effectiveSize, placements)
    }

    private static func measurePrefixWidths(chars: [Character], size: CGFloat) -> [CGFloat] {
        let font = NSFont(name: "Luminari", size: size) ?? NSFont.boldSystemFont(ofSize: size)
        let attrs: [NSAttributedString.Key: Any] = [.font: font, .kern: size * 0.026]
        var widths: [CGFloat] = []
        widths.reserveCapacity(chars.count)
        var running = ""
        for ch in chars {
            running.append(ch)
            widths.append((running as NSString).size(withAttributes: attrs).width)
        }
        return widths
    }
}
