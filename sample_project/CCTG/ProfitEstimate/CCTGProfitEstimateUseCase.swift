//
//  CCTGProfitEstimateUseCase.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation

struct CCTGProfitEstimateResult {
    let chart: CCTGProfitChartModel
    let expectedProfitText: String
    let amountHint: String
    let isAmountError: Bool
    let dateText: (String, Bool)
}

protocol CCTGProfitEstimateUseCase {
    func defaultAmountDigits() -> String
    func defaultMaturityDate() -> Date
    func estimate(amountDigits: String, maturityDate: Date?) -> CCTGProfitEstimateResult
    func makeCalendarConfig(selectedDate: Date?) -> MCCTGCalendarConfig
    func formatHoldingDate(_ date: Date) -> String
    func holdingDatePlaceholder() -> String
}

final class CCTGProfitEstimateUseCaseImpl: CCTGProfitEstimateUseCase {

    private let baseAmount = 100_000_000.0
    private let minimumAmount = 10_000_000.0
    private let step = 1_000_000.0
    private let hint = "Số tiền mua tối thiểu 10,000,000 VND trở lên và tròn triệu"
    private let calloutIndex = 2
    private let calloutAtBase = 152_878.0

    private let tenors: [(title: String, yield: String, days: Int, profit: Double)] = [
        ("1 tháng", "4,9%", 30, 20_137),
        ("3 tháng", "7.0%", 90, 59_452),
        ("6 tháng", "7,1%", 180, 120_329),
        ("9 tháng", "7,2%", 270, 191_562),
        ("12 tháng", "8,1%", 365, 388_932)
    ]

    func defaultAmountDigits() -> String { "100000000" }

    func defaultMaturityDate() -> Date {
        var components = DateComponents()
        components.year = 2027
        components.month = 11
        components.day = 5
        return Calendar(identifier: .gregorian).date(from: components) ?? Date()
    }

    func estimate(amountDigits: String, maturityDate: Date?) -> CCTGProfitEstimateResult {
        let amount = Double(amountDigits) ?? 0
        let isError = amount > 0 && (amount < minimumAmount || amount.truncatingRemainder(dividingBy: step) != 0)
        let scale = amount / baseAmount
        let index = tenorIndex(for: maturityDate)
        let points = tenors.map {
            CCTGProfitChartPoint(title: $0.title, subtitle: $0.yield, profit: $0.profit * scale)
        }
        let chart = CCTGProfitChartModel(
            axisCaption: "Thời gian\n(Lợi suất*)",
            points: points,
            comparisonProfits: [],
            emphasizedIndex: index,
            calloutIndex: calloutIndex,
            calloutProfit: calloutAtBase * scale,
            primaryLegend: nil,
            comparisonLegend: nil
        )
        let profit = tenors[index].profit * scale
        let dateText: (String, Bool)
        if let maturityDate {
            dateText = (formatHoldingDate(maturityDate), false)
        } else {
            dateText = (holdingDatePlaceholder(), true)
        }
        return CCTGProfitEstimateResult(
            chart: chart,
            expectedProfitText: Self.grouped(profit),
            amountHint: hint,
            isAmountError: isError,
            dateText: dateText
        )
    }

    func makeCalendarConfig(selectedDate: Date?) -> MCCTGCalendarConfig {
        let today = MCCTGCalendarMath.startOfDay(Date())
        let minimum = MCCTGCalendarMath.calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let selection = selectedDate.map(MCCTGCalendarMath.startOfDay).flatMap { $0 >= minimum ? $0 : nil }
        return MCCTGCalendarConfig(
            selectedDate: selection,
            minimumDate: minimum,
            maximumDate: nil,
            referenceDate: today,
            rateTiers: [
                MCCTGRateTier(title: "Dưới 10 ngày", rateText: "0.2", minimumDays: 0, maximumDays: 9),
                MCCTGRateTier(title: "Từ 10 tới 30 ngày", rateText: "0.5", minimumDays: 10, maximumDays: 30),
                MCCTGRateTier(title: "Từ 30 ngày tới 60 ngày", rateText: "4.5", minimumDays: 31, maximumDays: 60),
                MCCTGRateTier(title: "Từ 60 ngày tới 90 ngày", rateText: "5.8", minimumDays: 61, maximumDays: 90),
                MCCTGRateTier(title: "Trên 90 ngày", rateText: "8.3", minimumDays: 91, maximumDays: nil)
            ], showsRateTable: false
        )
    }

    func formatHoldingDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: date)
    }

    func holdingDatePlaceholder() -> String { "dd-mm-yyyy" }

    private func tenorIndex(for date: Date?) -> Int {
        guard let date else { return tenors.count - 1 }
        let days = MCCTGCalendarMath.holdingDays(from: Date(), until: date)
        return tenors.enumerated().min { lhs, rhs in
            abs(lhs.element.days - days) < abs(rhs.element.days - days)
        }?.offset ?? (tenors.count - 1)
    }

    private static func grouped(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "0"
    }
}
