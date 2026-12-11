import SwiftUI
import CorsairWindsCore

/// Hand-drawn horizontal curled parchment scroll arrow button matching Corsair Winds quantity steppers.
public struct HorizontalScrollArrowButton: View {
    let pointsLeft: Bool
    let enabled: Bool
    let action: () -> Void

    public init(pointsLeft: Bool, enabled: Bool = true, action: @escaping () -> Void) {
        self.pointsLeft = pointsLeft
        self.enabled = enabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Canvas { ctx, size in
                var scroll = Path()
                scroll.move(to: CGPoint(x: 3, y: 3))
                scroll.addQuadCurve(to: CGPoint(x: size.width - 3, y: 2), control: CGPoint(x: size.width * 0.5, y: 0.5))
                scroll.addQuadCurve(to: CGPoint(x: size.width - 2, y: size.height - 3), control: CGPoint(x: size.width - 0.5, y: size.height * 0.5))
                scroll.addQuadCurve(to: CGPoint(x: 2, y: size.height - 2), control: CGPoint(x: size.width * 0.5, y: size.height - 0.5))
                scroll.addQuadCurve(to: CGPoint(x: 3, y: 3), control: CGPoint(x: 0.5, y: size.height * 0.5))
                scroll.closeSubpath()

                ctx.fill(scroll, with: .linearGradient(
                    Gradient(colors: [MaritimeTheme.parchmentLight, MaritimeTheme.parchmentDark]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: 0, y: size.height)
                ))
                ctx.stroke(scroll, with: .color(MaritimeTheme.inkDark), lineWidth: 1.35)

                let midY = size.height * 0.5
                var arrow = Path()
                if pointsLeft {
                    arrow.move(to: CGPoint(x: 7, y: midY))
                    arrow.addLine(to: CGPoint(x: 15, y: midY - 5))
                    arrow.addLine(to: CGPoint(x: 15, y: midY - 1.8))
                    arrow.addLine(to: CGPoint(x: size.width - 7, y: midY - 1.8))
                    arrow.addLine(to: CGPoint(x: size.width - 7, y: midY + 1.8))
                    arrow.addLine(to: CGPoint(x: 15, y: midY + 1.8))
                    arrow.addLine(to: CGPoint(x: 15, y: midY + 5))
                } else {
                    arrow.move(to: CGPoint(x: size.width - 7, y: midY))
                    arrow.addLine(to: CGPoint(x: size.width - 15, y: midY - 5))
                    arrow.addLine(to: CGPoint(x: size.width - 15, y: midY - 1.8))
                    arrow.addLine(to: CGPoint(x: 7, y: midY - 1.8))
                    arrow.addLine(to: CGPoint(x: 7, y: midY + 1.8))
                    arrow.addLine(to: CGPoint(x: size.width - 15, y: midY + 1.8))
                    arrow.addLine(to: CGPoint(x: size.width - 15, y: midY + 5))
                }
                arrow.closeSubpath()
                ctx.fill(arrow, with: .linearGradient(
                    Gradient(colors: [MaritimeTheme.scrollBlueTop, MaritimeTheme.scrollBlueBottom]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: 0, y: size.height)
                ))
                ctx.stroke(arrow, with: .color(MaritimeTheme.inkDark), lineWidth: 1.0)
            }
            .frame(width: 34, height: 22)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(enabled ? 1.0 : 0.35)
        .disabled(!enabled)
    }
}

/// Corsair Winds horizontal scroll-arrow quantity stepper with click-box-for-max shortcut.
public struct ParchmentQuantityStepper: View {
    @Binding var value: Int
    let maxValue: Int
    var step: Int = 1
    var boxWidth: CGFloat = 68

    public init(value: Binding<Int>, maxValue: Int, step: Int = 1, boxWidth: CGFloat = 68) {
        self._value = value
        self.maxValue = max(0, maxValue)
        self.step = max(1, step)
        self.boxWidth = boxWidth
    }

    public var body: some View {
        HStack(spacing: 6) {
            HorizontalScrollArrowButton(pointsLeft: true, enabled: value > 0) {
                value = max(0, value - step)
            }

            Button {
                value = (value == 0 && maxValue > 0) ? maxValue : 0
            } label: {
                Text(value > 0 ? value.goldFormatted : "")
                    .font(MaritimeTheme.numberFont(13, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkDark)
                    .frame(width: boxWidth, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 2)
                            .fill(MaritimeTheme.parchmentMid.opacity(0.65))
                            .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1.2))
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Click to toggle Max (\(maxValue.goldFormatted)) / Clear")

            HorizontalScrollArrowButton(pointsLeft: false, enabled: value < maxValue) {
                value = min(maxValue, value + step)
            }
        }
    }
}

/// Directional two-way trade stepper: left arrow (`<=`) queues Buy/Load (+), right arrow (`=>`) queues Sell/Store (-).
public struct DirectionalTradeStepper: View {
    @Binding var delta: Int
    let maxLeft: Int
    let maxRight: Int
    var leftTag: String = "Buy"
    var rightTag: String = "Sell"
    var step: Int = 1
    var boxWidth: CGFloat = 68

    public init(
        delta: Binding<Int>,
        maxLeft: Int,
        maxRight: Int,
        leftTag: String = "Buy",
        rightTag: String = "Sell",
        step: Int = 1,
        boxWidth: CGFloat = 68
    ) {
        self._delta = delta
        self.maxLeft = max(0, maxLeft)
        self.maxRight = max(0, maxRight)
        self.leftTag = leftTag
        self.rightTag = rightTag
        self.step = max(1, step)
        self.boxWidth = boxWidth
    }

    private var displayText: String {
        if delta > 0 { return "+\(delta.goldFormatted)" }
        if delta < 0 { return "-\((-delta).goldFormatted)" }
        return ""
    }

    private var textColor: Color {
        if delta > 0 { return MaritimeTheme.inkEmerald }
        if delta < 0 { return MaritimeTheme.inkCrimson }
        return MaritimeTheme.inkDark
    }

    public var body: some View {
        let leftStep = delta < 0 ? min(step, -delta) : step
        let rightStep = delta > 0 ? min(step, delta) : step
        return HStack(spacing: 6) {
            HorizontalScrollArrowButton(pointsLeft: true, enabled: delta < maxLeft) {
                delta = min(maxLeft, delta + leftStep)
            }
            .help(delta < 0 ? "Reduce \(rightTag)" : "\(leftTag) (max \(maxLeft.goldFormatted))")

            Button {
                if delta != 0 {
                    delta = 0
                } else if maxRight > 0 {
                    delta = -maxRight
                } else if maxLeft > 0 {
                    delta = maxLeft
                }
            } label: {
                Text(displayText)
                    .font(MaritimeTheme.numberFont(12.5, weight: .bold))
                    .foregroundStyle(textColor)
                    .frame(width: boxWidth, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 2)
                            .fill(MaritimeTheme.parchmentMid.opacity(0.65))
                            .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1.2))
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Click to toggle Max / Clear (Left: \(leftTag) \(maxLeft.goldFormatted), Right: \(rightTag) \(maxRight.goldFormatted))")

            HorizontalScrollArrowButton(pointsLeft: false, enabled: delta > -maxRight) {
                delta = max(-maxRight, delta - rightStep)
            }
            .help(delta > 0 ? "Reduce \(leftTag)" : "\(rightTag) (max \(maxRight.goldFormatted))")
        }
    }
}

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
