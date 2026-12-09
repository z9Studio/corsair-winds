import SwiftUI
import CorsairWindsCore

/// Authentic Corsair Winds top-left vertical cannon silhouettes with per-gun translucent reload sweep directly masked to the brass barrel.
public struct LeftCannonColumnView: View {
    let state: GameState
    let combat: CombatState

    public init(state: GameState, combat: CombatState) {
        self.state = state
        self.combat = combat
    }

    private var layoutMetrics: (perColumn: Int, width: CGFloat, height: CGFloat) {
        let count = state.ship.cannons
        if count <= 9 {
            return (9, 48, 28)
        } else if count <= 20 {
            return (10, 40, 23)
        }
        return (11, 34, 19)
    }

    public var body: some View {
        let count = max(0, state.ship.cannons)
        if count > 0 {
            let metrics = layoutMetrics
            let columns = stride(from: 0, to: count, by: metrics.perColumn).map { start in
                Array(start..<min(count, start + metrics.perColumn))
            }

            HStack(alignment: .top, spacing: 5) {
                ForEach(Array(columns.enumerated()), id: \.offset) { _, column in
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(column, id: \.self) { gunIdx in
                            cannonSilhouette(index: gunIdx, width: metrics.width, height: metrics.height)
                        }
                    }
                }
            }
            .allowsHitTesting(false)
        }
    }

    private func cannonSilhouette(index: Int, width: CGFloat, height: CGFloat) -> some View {
        let cdFraction = CGFloat(combat.cannonCooldownFraction(at: index, reloadSeconds: state.ship.reloadSeconds))
        let icon = ArtImageView("ui_cannon_icon", fallbackSymbol: "circle.fill", contentMode: .fit)
            .frame(width: width, height: height)

        return icon
            .overlay {
                if cdFraction > 0.01 {
                    SilhouetteReloadVeil(fraction: cdFraction, width: width, height: height)
                        .mask(icon)
                }
            }
            .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
    }
}

/// Authentic Corsair Winds floating special ordnance icons above the bottom parchment log arch with curled golden count scrolls.
public struct FloatingSpecialAmmoRow: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let combat: CombatState

    public init(controller: GameController, state: GameState, combat: CombatState) {
        self.controller = controller
        self.state = state
        self.combat = combat
    }

    private var ownedAmmo: [SpecialAmmo] {
        SpecialAmmo.allCases.filter { state.ship.ammoCount(of: $0) > 0 }
    }

    private var hasTarget: Bool {
        guard let sel = combat.selectedEnemyID else { return false }
        return combat.enemies.contains(where: { $0.id == sel && $0.isAlive })
    }

    public var body: some View {
        if !ownedAmmo.isEmpty {
            HStack(spacing: 34) {
                ForEach(ownedAmmo) { ammo in
                    ammoButton(for: ammo)
                }
            }
        }
    }

    private func ammoButton(for ammo: SpecialAmmo) -> some View {
        let qty = state.ship.ammoCount(of: ammo)
        let cd = combat.ammoCooldowns[ammo] ?? 0
        let cdFrac = CGFloat(min(1.0, max(0.0, cd / max(0.5, ammo.cooldownSeconds))))
        let needsTarget = (ammo == .chainShot && !hasTarget)
        let disabled = qty <= 0 || cd > 0 || needsTarget || combat.isFleeing || combat.isResolved
        let icon = ArtImageView(ammo.artKey, fallbackSymbol: "flame.fill", contentMode: .fit)
            .frame(width: 54, height: 50)

        return Button {
            guard !disabled else { return }
            controller.fireSpecialAmmo(ammo)
        } label: {
            ZStack(alignment: .bottom) {
                icon
                    .overlay {
                        if cdFrac > 0.01 {
                            SilhouetteReloadVeil(fraction: cdFrac, width: 54, height: 50)
                                .mask(icon)
                        }
                    }
                    .shadow(color: .black.opacity(0.50), radius: 3, y: 2)

                countScrollBadge(qty: qty)
                    .offset(y: 6)
            }
            .padding(.bottom, 6)
            .contentShape(Rectangle())
            .opacity(combat.isResolved ? 0.55 : 1.0)
        }
        .buttonStyle(.plain)
        .help(needsTarget ? "Click an enemy vessel first to fire Chain Shot" : "\(ammo.displayName): \(ammo.summary)")
    }

    private func countScrollBadge(qty: Int) -> some View {
        let ribbon = SlantedScrollRibbonShape(slant: 4)
        return Text("\(qty)")
            .font(MaritimeTheme.numberFont(13, weight: .bold))
            .foregroundStyle(MaritimeTheme.inkDark)
            .padding(.horizontal, 10)
            .padding(.vertical, 1.5)
            .frame(minWidth: 40)
            .background(
                ribbon
                    .fill(LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom))
                    .overlay(
                        BoundedTextureImage("ui_parchment_tex")
                            .opacity(0.24)
                            .blendMode(.multiply)
                            .clipShape(ribbon)
                    )
                    .overlay(ribbon.stroke(MaritimeTheme.inkDark, lineWidth: 1.4))
            )
            .fixedSize()
            .shadow(color: .black.opacity(0.42), radius: 2.5, y: 1.5)
    }
}

/// Cool-slate translucent reload sweep + crisp 1.5pt pale scan edge (masked strictly to the underlying weapon silhouette).
private struct SilhouetteReloadVeil: View {
    let fraction: CGFloat
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack(alignment: .trailing) {
            Color.clear
            Color(red: 0.22, green: 0.28, blue: 0.42)
                .opacity(0.66)
                .frame(width: max(1, width * min(1.0, fraction)), height: height)
                .overlay(alignment: .leading) {
                    if fraction < 0.99 {
                        Rectangle()
                            .fill(Color(red: 0.88, green: 0.94, blue: 1.0).opacity(0.92))
                            .frame(width: 1.5, height: height)
                    }
                }
        }
        .frame(width: width, height: height)
    }
}
