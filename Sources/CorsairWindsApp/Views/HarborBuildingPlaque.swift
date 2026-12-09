import SwiftUI
import CorsairWindsCore

/// Architectural harbor hotspot that leaves the oil-painted town unobstructed at rest and lights up with a golden aura & scroll ribbon on hover.
struct HarborBuildingPlaque: View {
    let building: BuildingType
    let badge: HarborBadgeInfo?
    var hotspotSize: CGSize? = nil
    var onHoverChange: ((Bool) -> Void)? = nil
    let onSelect: () -> Void

    @State private var isHovered = false
    @State private var isBreathing = false

    private var size: CGSize {
        hotspotSize ?? HarborLayoutCatalog.hotspotSize(for: building)
    }

    var body: some View {
        Button(action: onSelect) {
            ZStack {
                if isHovered {
                    hoveredAuraAndScroll
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))
                } else {
                    restingLanternGlint
                        .transition(.opacity)
                }
            }
            .frame(width: size.width, height: size.height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(building.displayName)
        .accessibilityHint(badge?.text ?? "Open \(building.displayName)")
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovered = hovering
            }
            onHoverChange?(hovering)
        }
        .onAppear {
            isBreathing = true
        }
    }

    private var restingLanternGlint: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    MaritimeTheme.scrollGoldTop.opacity(isBreathing ? 0.30 : 0.11),
                    lineWidth: 1.1
                )
                .background(
                    RadialGradient(
                        colors: [
                            MaritimeTheme.scrollGoldTop.opacity(isBreathing ? 0.14 : 0.05),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 2,
                        endRadius: min(size.width, size.height) * 0.45
                    )
                )

            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.mahoganyCard.opacity(0.88)],
                            center: .center,
                            startRadius: 1,
                            endRadius: 13
                        )
                    )
                    .frame(width: 22, height: 22)
                    .overlay(Circle().strokeBorder(MaritimeTheme.brassBright.opacity(0.85), lineWidth: 1.15))
                    .shadow(color: MaritimeTheme.scrollGoldTop.opacity(isBreathing ? 0.7 : 0.3), radius: isBreathing ? 7 : 3)
                    .overlay {
                        Image(systemName: HarborLayoutCatalog.symbolName(for: building))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(MaritimeTheme.parchmentLight)
                    }

                if let badge, badge.isUrgent {
                    Circle()
                        .fill(MaritimeTheme.inkCrimson)
                        .frame(width: 8.5, height: 8.5)
                        .overlay(Circle().strokeBorder(MaritimeTheme.scrollGoldTop, lineWidth: 1.2))
                        .shadow(color: MaritimeTheme.crimsonAlert.opacity(0.8), radius: 3)
                        .offset(x: 3, y: -3)
                }
            }
        }
        .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: isBreathing)
    }

    private var hoveredAuraAndScroll: some View {
        ZStack {
            RadialGradient(
                colors: [
                    MaritimeTheme.scrollGoldTop.opacity(0.46),
                    MaritimeTheme.brassGold.opacity(0.20),
                    Color.clear
                ],
                center: .center,
                startRadius: 6,
                endRadius: max(size.width, size.height) * 0.56
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [MaritimeTheme.parchmentLight, MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 2.0
                )
                .shadow(color: MaritimeTheme.scrollGoldTop.opacity(0.85), radius: 10)

            VStack(spacing: 3) {
                HStack(spacing: 5) {
                    Text(building.displayName)
                        .font(MaritimeTheme.displayFont(13, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkDark)
                        .lineLimit(1)

                    if let badge, badge.isUrgent {
                        Circle()
                            .fill(MaritimeTheme.inkCrimson)
                            .frame(width: 7, height: 7)
                            .overlay(Circle().stroke(MaritimeTheme.parchmentLight, lineWidth: 1))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background(
                    SlantedScrollRibbonShape(slant: 5)
                        .fill(LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom))
                        .overlay(
                            BoundedTextureImage("ui_parchment_tex")
                                .opacity(0.24)
                                .blendMode(.multiply)
                                .clipShape(SlantedScrollRibbonShape(slant: 5))
                        )
                        .overlay(SlantedScrollRibbonShape(slant: 5).stroke(MaritimeTheme.inkDark.opacity(0.95), lineWidth: 1.7))
                )
                .shadow(color: MaritimeTheme.scrollGoldTop.opacity(0.75), radius: 8, y: 2)

                if let badge {
                    Text(badge.text)
                        .font(MaritimeTheme.bodyFont(10.5, weight: .bold))
                        .foregroundStyle(badge.isUrgent ? Color(red: 1.0, green: 0.96, blue: 0.88) : MaritimeTheme.inkDark)
                        .lineLimit(1)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2)
                        .background(
                            SlantedScrollRibbonShape(slant: 4)
                                .fill(badge.isUrgent ? MaritimeTheme.inkCrimson.opacity(0.95) : MaritimeTheme.parchmentLight.opacity(0.95))
                                .overlay(SlantedScrollRibbonShape(slant: 4).stroke(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1))
                        )
                        .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
                }
            }
            .fixedSize()
        }
    }
}
