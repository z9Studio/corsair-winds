import SwiftUI
import CorsairWindsCore
import CorsairWindsMedia

/// Authentic Corsair Winds two-box NPC dialogs for the Colonial Bank and the Port Moneylender (two separate establishments).
public struct FinanceView: View {
    @ObservedObject var controller: GameController
    let state: GameState
    var onClose: (() -> Void)?

    @State private var amount: Int = 0
    @State private var dialogue: String = ""

    public init(controller: GameController, state: GameState, onClose: (() -> Void)? = nil) {
        self.controller = controller
        self.state = state
        self.onClose = onClose
    }

    private var isBank: Bool { controller.selectedBuilding != .moneylender }
    private var portName: String { PortCatalog.definition(for: state.currentPortID).name }

    public var body: some View {
        VStack(spacing: 14) {
            topPersonaBox
            bottomLedgerBox
        }
        .onAppear { resetScene() }
        .onChange(of: controller.selectedBuilding) { _, _ in resetScene() }
        .onChange(of: state.currentPortID) { _, _ in resetScene() }
    }

    private var topPersonaBox: some View {
        let ratePct = Int((FinanceEngine.annualBankRate(for: state) * 100).rounded())
        let loanPct = Int((FinanceEngine.monthlyLoanRate(for: state) * 100).rounded())
        let maxLoan = FinanceEngine.maxAdditionalLoan(for: state)

        return WoodParchmentBox(padding: 20, seed: isBank ? 91 : 95) {
            HStack(alignment: .top, spacing: 26) {
                OvalPortraitFrame(
                    artKey: isBank ? "npc_banker" : "npc_moneylender",
                    width: 138,
                    height: 162,
                    showBottomScrolls: false
                )
                .padding(.leading, 8)
                .padding(.vertical, 6)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Spacer()
                        ScrollRibbonHeader(
                            title: isBank ? "\(portName) Bank" : "\(portName) Moneylender",
                            fontSize: 18,
                            minWidth: 225,
                            arched: false
                        )
                        Spacer()
                    }

                    TypewriterDialogueView(dialogue)

                    if isBank {
                        HStack(spacing: 22) {
                            statBlock("Cash:", "\(state.gold.goldFormatted) Gold", MaritimeTheme.inkDark)
                            statBlock("In Vault:", "\(state.bankBalance.goldFormatted) Gold", MaritimeTheme.inkEmerald)
                            statBlock("Interest:", "\(ratePct)% / yr", MaritimeTheme.inkEmerald)
                        }
                    } else {
                        HStack(spacing: 22) {
                            statBlock("Current Debt:", "\(state.debt.goldFormatted) Gold", MaritimeTheme.inkCrimson)
                            statBlock("Credit Limit:", "\(maxLoan.goldFormatted) Gold", MaritimeTheme.inkDark)
                            statBlock("Rate:", "\(loanPct)% / mo", MaritimeTheme.inkCrimson)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .frame(minHeight: 196, alignment: .top)
        }
        .frame(width: 690)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bottomLedgerBox: some View {
        let maxStep = isBank
            ? max(state.gold, state.bankBalance)
            : max(FinanceEngine.maxAdditionalLoan(for: state), min(state.gold, state.debt))
        let stepUnit = max(100, (maxStep / 10 / 100) * 100)

        return WoodParchmentBox(padding: 20, seed: isBank ? 93 : 97) {
            VStack(spacing: 11) {
                HStack(spacing: 12) {
                    Text("Gold Amount:")
                        .font(MaritimeTheme.displayFont(14, weight: .bold))
                        .foregroundStyle(MaritimeTheme.inkDark)
                    ParchmentQuantityStepper(value: $amount, maxValue: maxStep, step: stepUnit, boxWidth: 96)
                }

                if isBank {
                    wideActionButton("Deposit Gold", disabled: state.gold == 0) {
                        let depositAmt = amount > 0 ? min(amount, state.gold) : state.gold
                        guard depositAmt > 0 else { return }
                        controller.mutateState { s, _ in
                            try FinanceEngine.deposit(amount: depositAmt, state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            amount = 0
                            dialogue = "Locked safely behind iron bars! \(depositAmt.goldFormatted) Gold entered into your vault ledger, untouched by pirates or storms."
                            return nil
                        }
                    }

                    wideActionButton("Withdraw Gold", variant: .skyBlue, disabled: state.bankBalance == 0) {
                        let pullAmt = amount > 0 ? min(amount, state.bankBalance) : state.bankBalance
                        guard pullAmt > 0 else { return }
                        controller.mutateState { s, _ in
                            try FinanceEngine.withdraw(amount: pullAmt, state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            amount = 0
                            dialogue = "Counted to the last crown—\(pullAmt.goldFormatted) Gold returned to your sea chest, Captain."
                            return nil
                        }
                    }
                } else {
                    let maxBorrow = FinanceEngine.maxAdditionalLoan(for: state)
                    let payable = min(state.gold, state.debt)

                    wideActionButton("Borrow Gold", variant: .gold, disabled: maxBorrow == 0) {
                        let loanAmt = amount > 0 ? min(amount, maxBorrow) : maxBorrow
                        guard loanAmt > 0 else { return }
                        controller.mutateState { s, _ in
                            try FinanceEngine.borrow(amount: loanAmt, state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            amount = 0
                            dialogue = "Sign right beside the wax seal, Captain! \(loanAmt.goldFormatted) Gold is yours—just don't forget my monthly interest..."
                            return nil
                        }
                    }

                    wideActionButton("Repay Debt", variant: .skyBlue, disabled: payable == 0) {
                        let payAmt = amount > 0 ? min(amount, payable) : payable
                        guard payAmt > 0 else { return }
                        controller.mutateState { s, _ in
                            try FinanceEngine.repay(amount: payAmt, state: &s)
                            SoundEngine.shared.play(.coinTrade)
                            amount = 0
                            dialogue = "A captain who honors their notes! \(payAmt.goldFormatted) Gold struck from your debt ledger."
                            return nil
                        }
                    }
                }

                Button(action: closeScene) {
                    Text("Leave").frame(width: 120)
                }
                .buttonStyle(ScrollButtonStyle(.gold))
                .keyboardShortcut(.escape, modifiers: [])
                .padding(.top, 2)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 530)
    }

    private func statBlock(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(MaritimeTheme.bodyFont(11.5, weight: .bold)).foregroundStyle(MaritimeTheme.inkMuted)
            Text(value).font(MaritimeTheme.displayFont(14, weight: .bold)).foregroundStyle(color)
        }
    }

    private func wideActionButton(
        _ title: String,
        variant: ScrollButtonStyle.Variant = .gold,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title).frame(width: 270)
        }
        .buttonStyle(ScrollButtonStyle(variant))
        .disabled(disabled)
    }

    private func resetScene() {
        amount = 0
        if isBank {
            dialogue = "Good day, Captain \(state.captainDisplayName). Deposits in the \(portName) Vault earn steady interest and remain 100% immune to sea raiders. Select an amount or click Deposit directly to bank all cash."
        } else {
            dialogue = "Short on capital for a prime sugar run, Captain? My parlor advances up to twice your net worth on the spot—though my collectors expect prompt monthly interest!"
        }
    }

    private func closeScene() { if let onClose { onClose() } else { controller.closeBuildingModal() } }
}
