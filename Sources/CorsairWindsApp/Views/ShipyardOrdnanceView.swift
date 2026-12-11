import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box Guns and Ammunition ledger screen inside the Shipyard.
struct ShipyardOrdnanceView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let onBack: () -> Void

    @State private var cannonQty: Int = 1
    @State private var ammoQty: [SpecialAmmo: Int] = [:]

    var body: some View {
        let maxNewGuns = max(0, min(
            state.ship.shipClass.maxGuns - state.ship.cannons,
            min(state.ship.availableCargoSlots / 5, state.gold / PlayerShip.cannonBuyPrice)
        ))

        return VStack(spacing: 12) {
            WoodParchmentBox(padding: 16, seed: 68) {
                VStack(spacing: 8) {
                    ScrollRibbonHeader(title: "Guns and Ammunition", fontSize: 17, minWidth: 230, arched: false)
                    infoRow(artKey: "ui_cannon_icon", name: "Cannon", desc: "Takes up five cargo space.", note: "Unlimited Ammo")
                    infoRow(artKey: SpecialAmmo.firePots.artKey, name: "Fire Pot", desc: "Light damage to all enemy ships.", note: "Limited Ammo")
                    infoRow(artKey: SpecialAmmo.chainShot.artKey, name: "Chain Ammo", desc: "Heavy mast strike & slows target.", note: "Limited Ammo")
                    infoRow(artKey: SpecialAmmo.idolBombs.artKey, name: "Sun-Idol Bomb", desc: "Devastating blast to all ships.", note: "Limited Ammo")
                }
            }
            .frame(width: 720)
            .fixedSize(horizontal: false, vertical: true)

            WoodParchmentBox(padding: 16, seed: 69) {
                VStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Text("Item").frame(width: 168, alignment: .leading)
                        Text("Purchase").frame(width: 82, alignment: .trailing)
                        Text("Sell").frame(width: 72, alignment: .trailing)
                        Text("Own").frame(width: 56, alignment: .trailing)
                        Spacer()
                    }
                    .font(MaritimeTheme.bodyFont(13, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkMuted)

                    tradeRow(
                        artKey: "ui_cannon_icon",
                        name: "Cannon",
                        buy: PlayerShip.cannonBuyPrice,
                        sell: PlayerShip.cannonSellPrice,
                        own: state.ship.cannons,
                        qty: $cannonQty,
                        maxBuy: maxNewGuns,
                        maxSell: state.ship.cannons,
                        onBuy: { buyCannons($0) },
                        onSell: { sellCannons($0) }
                    )

                    ForEach(SpecialAmmo.allCases) { ammo in
                        let owned = state.ship.ammoCount(of: ammo)
                        let maxAdd = max(0, min(ammo.maxCarry - owned, state.gold / ammo.price))
                        tradeRow(
                            artKey: ammo.artKey,
                            name: ammo.displayName,
                            buy: ammo.price,
                            sell: nil,
                            own: owned,
                            qty: Binding(get: { ammoQty[ammo, default: 1] }, set: { ammoQty[ammo] = $0 }),
                            maxBuy: maxAdd,
                            maxSell: 0,
                            onBuy: { buyAmmo(ammo, $0) },
                            onSell: nil
                        )
                    }

                    HStack(spacing: 12) {
                        TwoColorCargoGauge(ship: state.ship, ownedItems: state.ownedItems)
                        Spacer()
                        Button("Back") {
                            SoundEngine.shared.play(.coinTrade)
                            onBack()
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                    }
                    .padding(.top, 4)
                }
            }
            .frame(width: 720)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func infoRow(artKey: String, name: String, desc: String, note: String) -> some View {
        HStack(spacing: 10) {
            ArtImageView(artKey, fallbackSymbol: "flame.fill", contentMode: .fit).frame(width: 28, height: 24).allowsHitTesting(false)
            Text(name).font(MaritimeTheme.displayFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark).frame(width: 115, alignment: .leading)
            Text(desc).font(MaritimeTheme.bodyFont(13)).foregroundStyle(MaritimeTheme.inkDark)
            Spacer()
            Text(note).font(MaritimeTheme.bodyFont(11.5, weight: .semibold)).foregroundStyle(MaritimeTheme.inkMuted)
        }
    }

    private func tradeRow(artKey: String, name: String, buy: Int, sell: Int?, own: Int, qty: Binding<Int>, maxBuy: Int, maxSell: Int, onBuy: @escaping (Int) -> Void, onSell: ((Int) -> Void)?) -> some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                ArtImageView(artKey, fallbackSymbol: "flame.fill", contentMode: .fit).frame(width: 26, height: 22).allowsHitTesting(false)
                Text(name).font(MaritimeTheme.displayFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark)
            }
            .frame(width: 168, alignment: .leading)
            Text(buy.goldFormatted).font(MaritimeTheme.numberFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark).frame(width: 82, alignment: .trailing)
            Text(sell.map(\.goldFormatted) ?? "—").font(MaritimeTheme.numberFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted).frame(width: 72, alignment: .trailing)
            Text("\(own)").font(MaritimeTheme.numberFont(13.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkDark).frame(width: 56, alignment: .trailing)
            Spacer()
            TradeActionControl(qty: qty, maxBuy: maxBuy, maxSell: maxSell, sellTitle: onSell == nil ? nil : "Sell", onBuy: onBuy, onSell: onSell ?? { _ in })
        }
    }

    private func buyCannons(_ count: Int) {
        guard count > 0 else { return }
        controller.mutateState { s, _ in
            for _ in 0..<count { try ShipyardEngine.buyCannon(state: &s) }
            SoundEngine.shared.play(.coinTrade)
            return "Mounted \(count) cannon(s) aboard \(s.ship.name)."
        }
    }

    private func sellCannons(_ count: Int) {
        guard count > 0 else { return }
        controller.mutateState { s, _ in
            for _ in 0..<count { try ShipyardEngine.sellCannon(state: &s) }
            SoundEngine.shared.play(.coinTrade)
            return "Sold \(count) cannon(s) back to the foundry."
        }
    }

    private func buyAmmo(_ ammo: SpecialAmmo, _ count: Int) {
        guard count > 0 else { return }
        controller.mutateState { s, _ in
            for _ in 0..<count { try ShipyardEngine.buySpecialAmmo(ammo, state: &s) }
            SoundEngine.shared.play(.coinTrade)
            return "Loaded \(count) \(ammo.displayName) aboard \(s.ship.name)."
        }
    }
}
