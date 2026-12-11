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

/// Per-row trade control: `[-] qty [+]  [Buy] [Sell]`. Buttons trade immediately; click the qty box to toggle 1 / max.
public struct TradeActionControl: View {
    @Binding var qty: Int
    let maxBuy: Int
    let maxSell: Int
    var buyTitle: String = "Buy"
    var sellTitle: String? = "Sell"
    var step: Int = 1
    let onBuy: (Int) -> Void
    let onSell: (Int) -> Void

    public static let width: CGFloat = 236

    public init(
        qty: Binding<Int>,
        maxBuy: Int,
        maxSell: Int,
        buyTitle: String = "Buy",
        sellTitle: String? = "Sell",
        step: Int = 1,
        onBuy: @escaping (Int) -> Void,
        onSell: @escaping (Int) -> Void = { _ in }
    ) {
        self._qty = qty
        self.maxBuy = max(0, maxBuy)
        self.maxSell = max(0, maxSell)
        self.buyTitle = buyTitle
        self.sellTitle = sellTitle
        self.step = max(1, step)
        self.onBuy = onBuy
        self.onSell = onSell
    }

    private var maxQty: Int { max(1, maxBuy, maxSell) }
    private var shown: Int { min(max(qty, 1), maxQty) }

    public var body: some View {
        HStack(spacing: 5) {
            Button { qty = max(1, shown - step) } label: { Image(systemName: "minus").font(.system(size: 10, weight: .heavy)).frame(width: 10) }
                .buttonStyle(ScrollButtonStyle(.parchment, compact: true))
                .disabled(shown <= 1)

            Button { qty = shown == 1 ? maxQty : 1 } label: {
                Text(shown.goldFormatted)
                    .font(MaritimeTheme.numberFont(12.5, weight: .bold))
                    .foregroundStyle(MaritimeTheme.inkDark)
                    .frame(width: 38, height: 22)
                    .background(
                        RoundedRectangle(cornerRadius: 2)
                            .fill(MaritimeTheme.parchmentMid.opacity(0.65))
                            .overlay(RoundedRectangle(cornerRadius: 2).strokeBorder(MaritimeTheme.inkDark.opacity(0.85), lineWidth: 1.2))
                    )
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Click to toggle 1 / max (\(maxQty.goldFormatted))")

            Button { qty = min(maxQty, shown + step) } label: { Image(systemName: "plus").font(.system(size: 10, weight: .heavy)).frame(width: 10) }
                .buttonStyle(ScrollButtonStyle(.parchment, compact: true))
                .disabled(shown >= maxQty)

            Button(buyTitle) { onBuy(min(shown, maxBuy)) }
                .buttonStyle(ScrollButtonStyle(.gold, compact: true))
                .disabled(maxBuy == 0)
                .padding(.leading, 6)

            if let sellTitle {
                Button(sellTitle) { onSell(min(shown, maxSell)) }
                    .buttonStyle(ScrollButtonStyle(.skyBlue, compact: true))
                    .disabled(maxSell == 0)
            }
        }
        .frame(width: Self.width, alignment: .center)
    }
}
