import SpriteKit
import SwiftUI
import CorsairWindsCore

public struct WorldWorkspaceView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    @State private var mapScene: WorldMapScene = {
        let s = WorldMapScene(size: CGSize(width: 1200, height: 680))
        s.scaleMode = .resizeFill
        return s
    }()

    public var body: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                if controller.workspaceMode == .portHarbor {
                    CaptainSidebarView(controller: controller, state: state)
                }

                ZStack {
                    if controller.workspaceMode == .portHarbor {
                        PortHarborView(controller: controller, state: state)
                    } else {
                        seaChartFullScreen
                    }

                    if let drawerTab = controller.activeDrawerTab {
                        CaptainDrawerModalView(controller: controller, state: state, tab: drawerTab)
                            .frame(maxWidth: 660, maxHeight: 460)
                            .padding(.bottom, 98)
                            .transition(.opacity.combined(with: .scale(scale: 0.97)))
                    }

                    if let encounter = controller.pendingEncounter {
                        encounterAlertOverlay(encounter)
                            .padding(.bottom, 108)
                            .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomLogDeckView(controller: controller, state: state)
                .zIndex(20)
        }
        .background(MaritimeTheme.mahoganyDeep.ignoresSafeArea())
        .animation(.easeOut(duration: 0.18), value: controller.activeDrawerTab)
        .animation(.easeOut(duration: 0.2), value: controller.pendingEncounter)
        .onAppear {
            configureSceneCallbacks()
            mapScene.sync(with: state)
        }
        .onChange(of: state) { _, updated in
            mapScene.sync(with: updated)
        }
        .onChange(of: controller.sailingPlan?.id) { _, _ in
            if let plan = controller.sailingPlan {
                mapScene.animateVoyage(plan: plan, fastSpeed: controller.isFastSailing)
            }
        }
    }

    private var seaChartFullScreen: some View {
        ZStack(alignment: .topTrailing) {
            SpriteView(scene: mapScene)
                .padding(.bottom, 92)
                .overlay(Rectangle().strokeBorder(MaritimeTheme.woodPlankDark, lineWidth: 5))

            CompassSpeedScrollView(isFastSailing: $controller.isFastSailing)
                .padding(12)

            VStack {
                HStack {
                    ScrollRibbonHeader(
                        title: "Voyage from \(PortCatalog.definition(for: state.currentPortID).name)",
                        fontSize: 19,
                        minWidth: 220,
                        arched: true
                    )
                    Spacer()
                }
                .padding(10)
                Spacer()
            }
            .allowsHitTesting(false)
        }
    }

    private func encounterAlertOverlay(_ alert: PendingEncounterAlert) -> some View {
        ZStack {
            Color.black.opacity(0.45)
            WoodParchmentBox(padding: 22, seed: 53) {
                VStack(spacing: 14) {
                    ScrollRibbonHeader(title: alert.title, fontSize: 19, minWidth: 260, arched: false)

                    HStack(spacing: 16) {
                        ArtImageView(alert.isFortAssault ? "fort_bastion" : "ship_pirate", fallbackSymbol: "exclamationmark.triangle.fill", contentMode: .fit)
                            .frame(width: 112, height: 96)

                        VStack(alignment: .leading, spacing: 6) {
                            TypewriterDialogueView(alert.subtitle, fontSize: 13.5)

                            Text("Hostile Vessels Spotted (\(alert.enemyNames.count)):")
                                .font(MaritimeTheme.displayFont(12, weight: .bold))
                                .foregroundStyle(MaritimeTheme.inkCrimson)

                            Text(alert.enemyNames.joined(separator: " • "))
                                .font(MaritimeTheme.bodyFont(12.5, weight: .bold))
                                .foregroundStyle(MaritimeTheme.inkDark)
                        }
                    }

                    Button("All Hands to Battle Stations!") {
                        mapScene.clearAmbushVisuals()
                        controller.confirmEnterCombat()
                    }
                    .buttonStyle(ScrollButtonStyle(.crimson))
                    .keyboardShortcut(.return, modifiers: [])
                }
                .frame(width: 470)
            }
        }
    }

    private func configureSceneCallbacks() {
        mapScene.onSelectPort = { [weak controller] destID in controller?.sail(to: destID) }
        mapScene.onSailingComplete = { [weak controller] destID in controller?.finishSailingAnimation(to: destID) }
        mapScene.onAmbushSignalReached = { [weak controller] in controller?.handleAmbushSignalReached() }
    }
}
