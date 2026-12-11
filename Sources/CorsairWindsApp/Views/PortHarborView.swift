import SwiftUI
import CorsairWindsCore

public struct PortHarborView: View {
    @ObservedObject var controller: GameController
    let state: GameState

    @State private var hoveredBuilding: BuildingType?

    private var portDef: PortDefinition { PortCatalog.definition(for: state.currentPortID) }
    private var portState: PortState? { state.currentPort }
    private var harborArtKey: String { PortCatalog.harborArtKey(for: state.currentPortID) }

    public var body: some View {
        ZStack {
            GeometryReader { geo in
                let usableH = max(200, geo.size.height - 96)
                let artRect = aspectFillImageRect(container: CGSize(width: geo.size.width, height: usableH), imageAspect: 16.0 / 9.0)
                ZStack(alignment: .topLeading) {
                    BoundedTextureImage(harborArtKey)
                        .frame(width: geo.size.width, height: geo.size.height)

                    ForEach(portState?.buildings ?? [.marketplace]) { building in
                        let spotSize = HarborLayoutCatalog.hotspotSize(for: building)
                        let norm = HarborLayoutCatalog.normalizedPoint(for: building, artKey: harborArtKey)
                        let rawX = artRect.minX + norm.x * artRect.width
                        let rawY = artRect.minY + norm.y * artRect.height
                        let clampedX = min(max(rawX, 90), max(90, geo.size.width - 90))
                        let clampedY = min(max(rawY, 76), max(76, geo.size.height - 148))

                        HarborBuildingPlaque(
                            building: building,
                            badge: HarborLayoutCatalog.badge(for: building, state: state),
                            hotspotSize: spotSize,
                            onHoverChange: { isHovering in
                                if isHovering {
                                    hoveredBuilding = building
                                } else if hoveredBuilding == building {
                                    hoveredBuilding = nil
                                }
                            }
                        ) {
                            controller.openBuilding(building)
                        }
                        .position(x: clampedX, y: clampedY)
                        .zIndex(hoveredBuilding == building ? 10 : 1)
                    }
                }
            }

            // Iconic arched hand-painted parchment banner for Port Name (e.g. Port Royale)
            VStack {
                HStack(alignment: .top) {
                    Spacer()
                    ScrollRibbonHeader(title: portDef.name, fontSize: 22, minWidth: 220, arched: true)
                    Spacer()
                }
                .padding(.top, 4)
                .overlay(alignment: .topTrailing) {
                    if let event = portState?.activeEvent, event != .none {
                        Text("✦ \(event.displayName)")
                            .font(MaritimeTheme.displayFont(12, weight: .bold))
                            .foregroundStyle(MaritimeTheme.inkDark)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 5)
                            .background(
                                SlantedScrollRibbonShape(slant: 5)
                                    .fill(LinearGradient(colors: [MaritimeTheme.scrollGoldTop, MaritimeTheme.scrollGoldBottom], startPoint: .top, endPoint: .bottom))
                                    .overlay(SlantedScrollRibbonShape(slant: 5).stroke(MaritimeTheme.inkDark, lineWidth: 1.3))
                            )
                            .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                            .padding(.top, 14)
                            .padding(.trailing, 14)
                    }
                }
                Spacer()
            }
            .allowsHitTesting(false)

            if let activeBuilding = controller.activeBuildingModal {
                buildingModalOverlay(for: activeBuilding)
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .animation(.easeOut(duration: 0.18), value: controller.activeBuildingModal)
    }

    private func buildingModalOverlay(for building: BuildingType) -> some View {
        ZStack {
            Color.black.opacity(0.38)
                .onTapGesture { controller.closeBuildingModal() }

            Group {
                switch building {
                case .marketplace:
                    MarketplaceView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                case .shipyard:
                    ShipyardView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                case .bank, .moneylender:
                    FinanceView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                case .warehouse:
                    WarehouseView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                case .alehouse:
                    AlehouseView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                case .governor:
                    GovernorView(controller: controller, state: state) {
                        controller.closeBuildingModal()
                    }
                }
            }
            // Shrink every building panel the same amount and keep it centered on screen.
            .scaleEffect(0.85)
        }
    }

    private func aspectFillImageRect(container: CGSize, imageAspect: CGFloat) -> CGRect {
        guard container.width > 10, container.height > 10 else { return .zero }
        let viewAspect = container.width / container.height
        if viewAspect > imageAspect {
            let w = container.width
            let h = w / imageAspect
            return CGRect(x: 0, y: (container.height - h) / 2, width: w, height: h)
        } else {
            let h = container.height
            let w = h * imageAspect
            return CGRect(x: (container.width - w) / 2, y: 0, width: w, height: h)
        }
    }
}
