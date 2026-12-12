import SwiftUI
import CorsairWindsCore

/// Authentic Corsair Winds Character Prologue screen shown right after selecting a Captain (portrait on top + typewriter story box + BEGIN).
struct PrologueView: View {
    let profile: CaptainProfile
    let displayName: String
    let mode: GameMode
    let onBegin: () -> Void
    let onBack: () -> Void
    /// Set when BEGIN would erase an existing save; the player must confirm first.
    var overwriteWarning: String? = nil
    @State private var confirmingOverwrite = false

    var body: some View {
        ZStack {
            BoundedTextureImage("title_hero")
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.24).ignoresSafeArea())
                .allowsHitTesting(false)

            VStack(spacing: 12) {
                Spacer(minLength: 16)

                OvalPortraitFrame(artKey: profile.artKey, width: 146, height: 168, isSelected: true)

                ScrollRibbonHeader(title: displayName, fontSize: 19, minWidth: 230, arched: false)
                    .padding(.top, 2)

                WoodParchmentBox(padding: 26, seed: 39) {
                    VStack(spacing: 18) {
                        TypewriterDialogueView(
                            profile.prologueNarrative(mode: mode, displayName: displayName),
                            fontSize: 15.5,
                            alignment: .leading
                        )
                        .frame(minHeight: 150, alignment: .topLeading)

                        Text("\(mode.displayName) • Starting aboard Sloop '\(profile.startingShipName)' in Port Royale")
                            .font(MaritimeTheme.bodyFont(12.5, weight: .semibold))
                            .foregroundStyle(MaritimeTheme.inkMuted)

                        HStack(spacing: 16) {
                            Button {
                                onBack()
                            } label: {
                                Text("Back")
                                    .frame(width: 96)
                            }
                            .buttonStyle(ScrollButtonStyle(.skyBlue))
                            .keyboardShortcut(.escape, modifiers: [])

                            Button {
                                if overwriteWarning == nil { onBegin() } else { confirmingOverwrite = true }
                            } label: {
                                Text("BEGIN")
                                    .frame(width: 136)
                            }
                            .buttonStyle(ScrollButtonStyle(.gold))
                            .keyboardShortcut(.return, modifiers: [])
                        }
                    }
                }
                .frame(width: 720)
                .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 32)
        }
        .alert("Replace your saved voyage?", isPresented: $confirmingOverwrite) {
            Button("Replace", role: .destructive) { onBegin() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(overwriteWarning ?? "")
        }
    }
}
