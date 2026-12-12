//
//  Models.swift
//  SHB SAHA
//
//  Created by sp7 on 16/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation

enum CCTGProductType: String {
    case sllh = "Tiền gửi Sinh Lộc Linh Hoạt"
    case slcd = "Tiền gửi Sinh Lộc Cố Định"
    
    var note: String {
        switch self {
        case .sllh:
            return "Được bán lại trước hạn"
        case .slcd:
            return "Không được bán lại trước hạn"
        }
    }
}

struct MCCTGSessionData {
    var amount: String
    var holdingDate: Date?
    let balance: Double
    let stepAmount: Double
    let accountNo: String
    let accountDisplay: String
    let defaultHint: String

    init(
        amount: String = "",
        holdingDate: Date? = nil,
        balance: Double = 0,
        stepAmount: Double = 0,
        accountNo: String = "",
        accountDisplay: String = "",
        defaultHint: String = ""
    ) {
        self.amount = amount
        self.holdingDate = holdingDate
        self.balance = balance
        self.stepAmount = stepAmount
        self.accountNo = accountNo
        self.accountDisplay = accountDisplay
        self.defaultHint = defaultHint
    }
}

struct MCCTGRateTier {
    let title: String
    let rateText: String
    /// Inclusive lower bound, counted in days from the reference date.
    let minimumDays: Int
    /// Inclusive upper bound. Nil means the tier has no upper bound.
    let maximumDays: Int?

    func contains(days: Int) -> Bool {
        guard days >= minimumDays else { return false }
        guard let maximumDays else { return true }
        return days <= maximumDays
    }
}

struct MCCTGCalendarConfig {
    let selectedDate: Date?
    let minimumDate: Date
    let maximumDate: Date?
    /// Start of the day the holding period and the "today" marker are measured from.
    let referenceDate: Date
    let rateTiers: [MCCTGRateTier]
    /// The buy sheet includes the reference rate table. The profit estimate sheet is date-only.
    var showsRateTable: Bool = true
}

enum MCCTGCalendarMath {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "vi_VN")
        calendar.firstWeekday = 2
        return calendar
    }

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func holdingDays(from start: Date, until end: Date) -> Int {
        let days = calendar.dateComponents(
            [.day],
            from: startOfDay(start),
            to: startOfDay(end)
        ).day ?? 0
        return max(days, 0)
    }
}

struct CCTGAmountValidation {
    let hint: String
    let isError: Bool
    let isContinueEnabled: Bool

    static let empty = CCTGAmountValidation(hint: "", isError: false, isContinueEnabled: false)
}

struct MCCTGYieldPreview: Equatable {
    let isVisible: Bool
    let yieldText: String
    let profitAmountText: String

    static let hidden = MCCTGYieldPreview(isVisible: false, yieldText: "", profitAmountText: "")
}

struct CCTGConfirmContent {
    let amountText: String
    let amountInWords: String
    let productName: String
    let holdingPeriodText: String
    let yieldText: String
    let purchaseDateText: String
    let maturityDateText: String
    let accountNumber: String
    let expectedProfitText: String
    let totalReceiveText: String
    let note: String
}

enum CCTGTermKind {
    case terms
    case contract
}

struct CCTGPurchaseOrder {
    let content: CCTGConfirmContent
    let referralCode: String
}

struct CCTGOtpChallenge {
    let transactionId: String
}

struct CCTGPurchaseReceipt {
    let amountText: String
    let holdingPeriodText: String
    let expectedProfitText: String
    let totalReceiveText: String
    let statusTitle: String
    let note: String
}
