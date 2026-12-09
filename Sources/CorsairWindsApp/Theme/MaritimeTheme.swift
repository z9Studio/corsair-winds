import AppKit
import SwiftUI
import CorsairWindsMedia

public enum MaritimeTheme {
    // Rich wood & classic parchment palette inspired directly by Corsair Winds
    public static let mahoganyDeep = Color(red: 0.145, green: 0.082, blue: 0.043)
    public static let mahoganyCard = Color(red: 0.220, green: 0.125, blue: 0.067)
    public static let mahoganyElevated = Color(red: 0.302, green: 0.176, blue: 0.094)
    public static let woodPlankDark = Color(red: 0.255, green: 0.141, blue: 0.071)
    public static let woodPlankLight = Color(red: 0.408, green: 0.235, blue: 0.122)

    public static let parchmentLight = Color(red: 0.980, green: 0.945, blue: 0.776)
    public static let parchmentMid = Color(red: 0.945, green: 0.890, blue: 0.678)
    public static let parchmentDark = Color(red: 0.855, green: 0.776, blue: 0.545)
    public static let parchment = Color(red: 0.965, green: 0.922, blue: 0.780)
    public static let parchmentMuted = Color(red: 0.780, green: 0.690, blue: 0.540)

    public static let inkDark = Color(red: 0.145, green: 0.078, blue: 0.035)
    public static let inkMuted = Color(red: 0.365, green: 0.247, blue: 0.145)
    public static let inkCrimson = Color(red: 0.660, green: 0.115, blue: 0.095)
    public static let inkEmerald = Color(red: 0.098, green: 0.440, blue: 0.275)

    public static let brassGold = Color(red: 0.851, green: 0.643, blue: 0.220)
    public static let brassBright = Color(red: 0.968, green: 0.808, blue: 0.388)
    public static let brassBorder = Color(red: 0.560, green: 0.380, blue: 0.145).opacity(0.85)
    public static let scrollGoldTop = Color(red: 0.992, green: 0.855, blue: 0.412)
    public static let scrollGoldBottom = Color(red: 0.890, green: 0.620, blue: 0.165)
    public static let scrollBlueTop = Color(red: 0.620, green: 0.835, blue: 0.988)
    public static let scrollBlueBottom = Color(red: 0.330, green: 0.600, blue: 0.865)

    public static let seaEmerald = Color(red: 0.155, green: 0.620, blue: 0.460)
    public static let crimsonAlert = Color(red: 0.780, green: 0.200, blue: 0.165)
    public static let oceanAccent = Color(red: 0.157, green: 0.478, blue: 0.620)
    public static let amberGlow = Color(red: 0.880, green: 0.540, blue: 0.130)

    public static func displayFont(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .custom("Luminari", size: size)
    }

    public static func bodyFont(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold, .heavy, .black:
            return .custom("Baskerville-Bold", size: size)
        case .semibold, .medium:
            return .custom("Baskerville-SemiBold", size: size)
        default:
            return .custom("Baskerville", size: size)
        }
    }

    public static func numberFont(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        switch weight {
        case .bold, .heavy, .black:
            return .custom("Baskerville-Bold", size: size).monospacedDigit()
        default:
            return .custom("Baskerville-SemiBold", size: size).monospacedDigit()
        }
    }
}

public struct MaritimePanelModifier: ViewModifier {
    let elevated: Bool
    let cornerRadius: CGFloat

    public func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(elevated ? MaritimeTheme.mahoganyElevated : MaritimeTheme.mahoganyCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(MaritimeTheme.brassBorder, lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.42), radius: 8, y: 4)
            )
    }
}

public extension View {
    func maritimePanel(elevated: Bool = false, cornerRadius: CGFloat = 10) -> some View {
        modifier(MaritimePanelModifier(elevated: elevated, cornerRadius: cornerRadius))
    }
}

public struct ArtImageView: View {
    let key: String
    let fallbackSymbol: String
    let contentMode: ContentMode

    public init(_ key: String, fallbackSymbol: String = "photo", contentMode: ContentMode = .fill) {
        self.key = key
        self.fallbackSymbol = fallbackSymbol
        self.contentMode = contentMode
    }

    public var body: some View {
        if let nsImage = ArtCatalog.image(named: key) {
            Image(nsImage: nsImage)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else {
            ZStack {
                MaritimeTheme.mahoganyElevated
                Image(systemName: fallbackSymbol)
                    .font(.title2)
                    .foregroundStyle(MaritimeTheme.brassGold.opacity(0.7))
            }
        }
    }
}

public extension Int {
    private static let goldLocale = Locale(identifier: "en_US")
    var goldFormatted: String {
        formatted(.number.locale(Self.goldLocale))
    }
}
