import SwiftUI
import CorsairWindsCore

/// Corsair Winds miniature ship silhouette + two-tone blue/amber cargo capacity gauge ("Cargo: 25/75").
public struct TwoColorCargoGauge: View {
    let shipArtKey: String
    let damageStage: Int
    let used: Int
    let capacity: Int

    public init(ship: PlayerShip, ownedItems: Set<SpecialItemID>) {
        self.shipArtKey = ship.shipClass.artKey
        self.damageStage = EnemyVessel.damageStage(current: ship.currentHull, maxHull: ship.maxHull(with: ownedItems))
        self.used = ship.usedCargoSlots + ship.cannonCargoFootprint
        self.capacity = max(1, ship.totalCargoCapacity)
    }

    public var body: some View {
        let ratio = min(1.0, max(0.0, CGFloat(used) / CGFloat(max(1, capacity))))
        return HStack(spacing: 10) {
            if let img = ShipDamageRenderer.image(for: shipArtKey, damageStage: damageStage) {
                Image(nsImage: img).resizable().aspectRatio(contentMode: .fit).frame(width: 48, height: 38).allowsHitTesting(false)
            } else {
                ArtImageView(shipArtKey, fallbackSymbol: "sailboat.fill", contentMode: .fit).frame(width: 48, height: 38).allowsHitTesting(false)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Cargo: \(used)/\(capacity)")
                    .font(MaritimeTheme.displayFont(13, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkDark)

                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(red: 0.90, green: 0.56, blue: 0.16))
                        .frame(width: 118, height: 9)
                    Rectangle()
                        .fill(Color(red: 0.24, green: 0.54, blue: 0.88))
                        .frame(width: 118 * ratio, height: 9)
                }
                .overlay(Rectangle().stroke(MaritimeTheme.inkDark, lineWidth: 1.3))
            }
        }
    }
}
