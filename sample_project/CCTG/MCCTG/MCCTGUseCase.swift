import RxSwift

protocol MCCTGUseCase {
    func createMCCTGSessionInput() -> MCCTGSessionData
    func validateAmount(text: String, session: MCCTGSessionData) -> CCTGAmountValidation
    func makeCalendarConfig(selectedDate: Date?) -> MCCTGCalendarConfig
    func formatHoldingDate(_ date: Date) -> String
    func holdingDatePlaceholder() -> String
    func makeHoldingPeriodText(until date: Date) -> String
    func makeYieldPreview(amountText: String, holdingDate: Date?) -> MCCTGYieldPreview
    func makeConfirmContent(amountText: String, holdingDate: Date, session: MCCTGSessionData) -> CCTGConfirmContent?
    func fetch()
}

final class MCCTGUseCaseImpl {
    
    private let repository: CCTGRepositoryProtocol
    private let navigator: MCCTGNavigator
    
    init(repository: CCTGRepositoryProtocol, navigator: MCCTGNavigator) {
        self.repository = repository
        self.navigator = navigator
    }
    
}

extension MCCTGUseCaseImpl: MCCTGUseCase {
    func fetch() {
        //TODO: implement business (sync | async) logic
    }
    
    func createMCCTGSessionInput() -> MCCTGSessionData {
        // get cache data
//        let dashboardModel = AEMemcached.shared.getDashboard()
//        let productInfo = AEMemcached.shared.getProductInfo()
//        let autoEarningInfo = dashboardModel?.autoEarnInfo
//        let recivedAccountNum: String = (autoEarningInfo?.earning?.count ?? 0) > 0 ? (autoEarningInfo?.earning?.first?.interestAccount ?? "") : ""
//        let title = Localizable.messTitleAccountPayment
//        let display = "\(recivedAccountNum) - \(title)"
//        
//        let stepAmount = productInfo?.minWithdraw ?? 1_000_000
//        
//        let defaultHint = String(
//            format: Localizable.aeWithdrawAmountWarningFormat(stepAmount.formatCurrencyWithoutSymbol())
//        )

        let stepAmount = 1_000_000.0
        let formattedStep = Utils.formatCurrencyWithoutSymbol(value: stepAmount)
        let defaultHint = String(
            format: "AE.Withdraw.Input.Amount-Warning".localize,
            "\(formattedStep) VND"
        )
        return MCCTGSessionData(
            balance: 30_000_000,
            stepAmount: stepAmount,
            accountNo: "0939632772",
            accountDisplay: "0939632772" + " - " + "Tài khoản thanh toán",
            defaultHint: defaultHint
        )
    }
    
    func validateAmount(text: String, session: MCCTGSessionData) -> CCTGAmountValidation {
        let amount = parseAmount(text)
        let isMultiple = amount > 0 && amount.truncatingRemainder(dividingBy: session.stepAmount) == 0
        if amount > session.balance {
            return CCTGAmountValidation(
                hint: "Không được vượt quá số dư",
                isError: true,
                isContinueEnabled: false
            )
        }
        if amount > 0 && !isMultiple {
            return CCTGAmountValidation(
                hint: session.defaultHint,
                isError: true,
                isContinueEnabled: false
            )
        }
        let valid = amount > 0 && isMultiple && amount <= session.balance
        return CCTGAmountValidation(
            hint: session.defaultHint,
            isError: false,
            isContinueEnabled: valid
        )
    }

    func makeCalendarConfig(selectedDate: Date?) -> MCCTGCalendarConfig {
        let today = MCCTGCalendarMath.startOfDay(Date())
        let minimumDate = MCCTGCalendarMath.calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let normalizedSelection = selectedDate.map(MCCTGCalendarMath.startOfDay)
        let selection = normalizedSelection.flatMap { $0 >= minimumDate ? $0 : nil }
        return MCCTGCalendarConfig(
            selectedDate: selection,
            minimumDate: minimumDate,
            maximumDate: nil,
            referenceDate: today,
            rateTiers: referenceRateTiers()
        )
    }

    func formatHoldingDate(_ date: Date) -> String {
        MCCTGDateFormat.holdingDate.string(from: date)
    }

    func holdingDatePlaceholder() -> String {
        MCCTGDateFormat.placeholder
    }

    func makeHoldingPeriodText(until date: Date) -> String {
        let days = MCCTGCalendarMath.holdingDays(from: Date(), until: date)
        return "\(days) ngày"
    }

    func makeYieldPreview(amountText: String, holdingDate: Date?) -> MCCTGYieldPreview {
        guard let holdingDate, let quote = quote(amountText: amountText, holdingDate: holdingDate) else {
            return .hidden
        }
        return MCCTGYieldPreview(
            isVisible: true,
            yieldText: "\(quote.rateText)%/năm",
            profitAmountText: "+\(Self.grouped(quote.profit))"
        )
    }

    func makeConfirmContent(amountText: String, holdingDate: Date, session: MCCTGSessionData) -> CCTGConfirmContent? {
        let validation = validateAmount(text: amountText, session: session)
        guard validation.isContinueEnabled, let quote = quote(amountText: amountText, holdingDate: holdingDate) else {
            return nil
        }
        let amount = parseAmount(amountText)
        let total = amount + quote.profit
        return CCTGConfirmContent(
            amountText: Self.grouped(amount),
            amountInWords: Self.capitalizedWords(amount),
            productName: "Tiền gửi Sinh Lộc cố định",
            holdingPeriodText: makeHoldingPeriodText(until: holdingDate),
            yieldText: "\(quote.rateText)%/năm",
            purchaseDateText: MCCTGDateFormat.confirmDate.string(from: Date()),
            maturityDateText: MCCTGDateFormat.confirmDate.string(from: holdingDate),
            accountNumber: session.accountNo,
            expectedProfitText: Self.grouped(quote.profit),
            totalReceiveText: Self.grouped(total),
            note: "Sản phẩm không hỗ trợ rút trước hạn"
        )
    }
    
    private func parseAmount(_ text: String) -> Double {
        Double(text.replacingOccurrences(of: ",", with: "")) ?? 0
    }

    private func quote(amountText: String, holdingDate: Date) -> (rateText: String, profit: Double)? {
        let days = MCCTGCalendarMath.holdingDays(from: Date(), until: holdingDate)
        guard let tier = referenceRateTiers().first(where: { $0.contains(days: days) }),
              let rate = Double(tier.rateText) else {
            return nil
        }
        let amount = parseAmount(amountText)
        let profit = (amount * rate / 100.0 * Double(days) / 365.0).rounded()
        return (tier.rateText, profit)
    }

    private static func grouped(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }

    private static func capitalizedWords(_ amount: Double) -> String {
        let spelled = (amount as NSNumber).spellOutCurrency()
        guard let first = spelled.first else { return spelled }
        return first.uppercased() + spelled.dropFirst()
    }

    /// Reference table shown above the calendar. Boundary days stay in the lower tier.
    private func referenceRateTiers() -> [MCCTGRateTier] {
        [
            MCCTGRateTier(title: "Dưới 10 ngày", rateText: "0.2", minimumDays: 0, maximumDays: 9),
            MCCTGRateTier(title: "Từ 10 tới 30 ngày", rateText: "0.5", minimumDays: 10, maximumDays: 30),
            MCCTGRateTier(title: "Từ 30 ngày tới 60 ngày", rateText: "4.5", minimumDays: 31, maximumDays: 60),
            MCCTGRateTier(title: "Từ 60 ngày tới 90 ngày", rateText: "5.8", minimumDays: 61, maximumDays: 90),
            MCCTGRateTier(title: "Trên 90 ngày", rateText: "8.3", minimumDays: 91, maximumDays: nil)
        ]
    }
}

private enum MCCTGDateFormat {
    static let placeholder = "dd-mm-yyyy"

    static let holdingDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter
    }()

    static let confirmDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter
    }()
}
