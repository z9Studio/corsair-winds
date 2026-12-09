import SwiftUI
import CorsairWindsCore

/// Lightweight delegating switch view routing directly to the active two-box establishment scene.
public struct PortDashboardView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    let onClose: (() -> Void)?

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    public var body: some View {
        switch controller.selectedBuilding {
        case .marketplace:
            MarketplaceView(controller: controller, state: state, onClose: onClose)
        case .shipyard:
            ShipyardView(controller: controller, state: state, onClose: onClose)
        case .bank, .moneylender:
            FinanceView(controller: controller, state: state, onClose: onClose)
        case .warehouse:
            WarehouseView(controller: controller, state: state, onClose: onClose)
        case .alehouse:
            AlehouseView(controller: controller, state: state, onClose: onClose)
        case .governor:
            GovernorView(controller: controller, state: state, onClose: onClose)
        }
    }
}
