import SwiftUI
import CorsairWindsCore

public struct TitleView: View {
    @ObservedObject var controller: GameController
    @State private var showLoadSheet = false
    @State private var showOptions = false

    public var body: some View {
        ZStack {
            BoundedTextureImage("title_hero")
                .ignoresSafeArea()
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.12), .black.opacity(0.28), MaritimeTheme.mahoganyDeep.opacity(0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                )
                .allowsHitTesting(false)

            VStack(spacing: 38) {
                corsairWindsLogo
                    .padding(.top, 52)

                WoodParchmentBox(padding: 22) {
                    VStack(spacing: 11) {
                        titleScrollButton("Story Mode", variant: .gold) {
                            controller.preferredNewGameMode = .story
                            controller.screen = .newGame
                        }
                        titleScrollButton("Free Trade Mode", variant: .gold) {
                            controller.preferredNewGameMode = .freeTrade
                            controller.screen = .newGame
                        }
                        if let latest = controller.saveSummaries.sorted(by: { $0.savedAt > $1.savedAt }).first {
                            titleScrollButton("Continue (\(latest.captainName))", variant: .gold) {
                                controller.loadGame(slotID: latest.slotID)
                            }
                        }
                        if !controller.saveSummaries.isEmpty {
                            titleScrollButton("Load Saved Voyage", variant: .parchment) {
                                showLoadSheet = true
                            }
                        }
                        titleScrollButton(showOptions ? "Hide Options" : "Options", variant: .gold) {
                            withAnimation(.easeInOut(duration: 0.18)) { showOptions.toggle() }
                        }

                        if showOptions {
                            HStack(spacing: 10) {
                                Button(controller.isMusicMuted ? "Music: OFF" : "Music: ON") {
                                    controller.isMusicMuted.toggle()
                                }
                                .buttonStyle(ScrollButtonStyle(.skyBlue))
                                Button(controller.isMuted ? "SFX: OFF" : "SFX: ON") {
                                    controller.isMuted.toggle()
                                }
                                .buttonStyle(ScrollButtonStyle(.skyBlue))
                            }
                            .padding(.top, 4)
                        }
                    }
                    .frame(width: 280)
                }

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 40)
        }
        .overlay(alignment: .bottomTrailing) {
            Text("v0.10.0 • z9Studio")
                .font(MaritimeTheme.numberFont(11.5, weight: .bold))
                .foregroundStyle(MaritimeTheme.parchmentLight.opacity(0.75))
                .shadow(color: .black.opacity(0.8), radius: 2, y: 1)
                .padding(.trailing, 16)
                .padding(.bottom, 10)
                .allowsHitTesting(false)
        }
        .sheet(isPresented: $showLoadSheet) {
            loadLogbookSheet
        }
        .onAppear {
            controller.startAudioIfNeeded()
        }
    }

    private var corsairWindsLogo: some View {
        VStack(spacing: 10) {
            ZStack {
                TornParchmentShape(seed: 88, notchDepth: 6.5)
                    .fill(MaritimeTheme.parchmentLight)
                    .overlay(
                        BoundedTextureImage("ui_parchment_tex")
                            .opacity(0.88)
                            .clipShape(TornParchmentShape(seed: 88, notchDepth: 6.5))
                    )
                    .overlay(TornParchmentShape(seed: 88, notchDepth: 6.5).stroke(MaritimeTheme.inkDark, lineWidth: 2.4))
                    .frame(width: 640, height: 106)
                    .shadow(color: .black.opacity(0.65), radius: 14, y: 6)

                ArtImageView("ui_cutlass", fallbackSymbol: "scissors", contentMode: .fit)
                    .frame(width: 520, height: 112)
                    .rotationEffect(.degrees(-2.0))
                    .offset(x: 12, y: 29)
                    .shadow(color: .black.opacity(0.45), radius: 4, y: 2)

                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    OutlinedNauticalText(
                        "Corsair",
                        font: MaritimeTheme.displayFont(58, weight: .black),
                        fill: LinearGradient(
                            colors: [Color(red: 0.86, green: 0.15, blue: 0.10), Color(red: 0.48, green: 0.05, blue: 0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        outlineColor: MaritimeTheme.inkDark,
                        outlineWidth: 2.4,
                        tracking: 0.8
                    )
                    OutlinedNauticalText(
                        "Winds",
                        font: MaritimeTheme.displayFont(60, weight: .black),
                        fill: LinearGradient(
                            colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        outlineColor: MaritimeTheme.inkDark,
                        outlineWidth: 2.5,
                        tracking: 0.8
                    )
                }
                .offset(y: -12)
            }

            ScrollRibbonHeader(title: "GOLDEN CARIBBEAN", fontSize: 15, minWidth: 230, arched: false)
        }
        .allowsHitTesting(false)
    }

    private func titleScrollButton(_ title: String, variant: ScrollButtonStyle.Variant, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 2)
        }
        .buttonStyle(ScrollButtonStyle(variant))
    }

    private var loadLogbookSheet: some View {
        WoodParchmentBox(padding: 20) {
            VStack(spacing: 14) {
                ScrollRibbonHeader(title: "Saved Logbooks", fontSize: 18, minWidth: 200, arched: false)

                ForEach(controller.saveSummaries) { slot in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(slot.captainName) — \(slot.shipClass.displayName)")
                                .font(MaritimeTheme.displayFont(14, weight: .bold))
                                .foregroundStyle(MaritimeTheme.inkDark)
                            Text("\(slot.mode.displayName) • \(slot.difficulty.displayName) • \(slot.dateLabel) • Net Worth \(slot.netWorth.goldFormatted)g")
                                .font(MaritimeTheme.bodyFont(12))
                                .foregroundStyle(MaritimeTheme.inkMuted)
                        }
                        Spacer()
                        Button("Load") {
                            showLoadSheet = false
                            controller.loadGame(slotID: slot.slotID)
                        }
                        .buttonStyle(ScrollButtonStyle(.gold))
                    }
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 6).fill(MaritimeTheme.parchmentDark.opacity(0.35)))
                }

                Button("Close") { showLoadSheet = false }
                    .buttonStyle(ScrollButtonStyle(.skyBlue))
            }
        }
        .frame(width: 580)
        .padding(16)
        .background(MaritimeTheme.mahoganyDeep)
    }
}
