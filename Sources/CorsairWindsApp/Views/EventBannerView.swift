import SwiftUI

public struct EventBannerView: View {
    let title: String
    let message: String
    let isWarning: Bool
    let onDismiss: () -> Void

    public var body: some View {
        WoodParchmentBox(padding: 10) {
            HStack(spacing: 12) {
                Image(systemName: isWarning ? "exclamationmark.octagon.fill" : "sparkles")
                    .font(.title3)
                    .foregroundStyle(isWarning ? MaritimeTheme.inkCrimson : MaritimeTheme.woodPlankLight)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(MaritimeTheme.displayFont(14, weight: .bold))
                        .foregroundStyle(isWarning ? MaritimeTheme.inkCrimson : MaritimeTheme.inkDark)
                    Text(message)
                        .font(MaritimeTheme.bodyFont(12))
                        .foregroundStyle(MaritimeTheme.inkDark)
                        .lineLimit(2)
                }

                Spacer(minLength: 10)

                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.bold())
                        .foregroundStyle(MaritimeTheme.inkDark)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: 560)
    }
}
