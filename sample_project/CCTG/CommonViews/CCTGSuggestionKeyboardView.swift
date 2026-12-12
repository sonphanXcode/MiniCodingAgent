//
//  CCTGSuggestionKeyboardView.swift
//  SHB SAHA
//
//  Created by sp7 on 13/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit

final class CCTGSuggestionKeyboardView: UIView {

    var doneButton = UIButton(type: .system)
    var firstButton = UIButton(type: .system)
    var secondButton = UIButton(type: .system)
    var thirdButton = UIButton(type: .system)
    var withdrawAllButton = UIButton(type: .system)

    private let stack = UIStackView()
    private let moneyStack = UIStackView()
    private let scrollView = UIScrollView()

    var firstMoney = ""
    var secondMoney = ""
    var thirdMoney = ""
    var withdrawAllMoney = ""

    /// Minimum suggestion amount (e.g. stepAmount). When > 0, empty/typed suggestions respect this floor.
    var minimumAmount: Int64 = 0

    private static let maxSuggestion: Int64 = 100_000_000_000

    private static let maxSuggestionString = String(maxSuggestion)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        backgroundColor = UIColor(rgba: "#F9FAFB")

        doneButton = makeButton(
            title: "Done",
            titleColor: UIColor(rgba: "#007AFF"),
            font: .sfProDisplaySemibold(16),
            background: .clear
        )

        firstButton = makeSuggestionButton(title: "1,000,000")
        secondButton = makeSuggestionButton(title: "10,000,000")
        thirdButton = makeSuggestionButton(title: "100,000,000")
        withdrawAllButton = makeSuggestionButton(title: "All")

        stack.axis = .horizontal
        stack.distribution = .fill
        stack.alignment = .fill
        stack.spacing = 0

        moneyStack.axis = .horizontal
        moneyStack.distribution = .fillProportionally
        moneyStack.alignment = .fill
        moneyStack.spacing = 8

        addSubview(scrollView)
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        scrollView.alwaysBounceHorizontal = false
        scrollView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(8)
            make.top.bottom.equalToSuperview().inset(8)
            make.trailing.equalToSuperview().offset(-60)
            make.height.equalTo(40)
        }

        scrollView.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(40)
        }

        stack.addArrangedSubview(moneyStack)
        moneyStack.addArrangedSubview(firstButton)
        moneyStack.addArrangedSubview(secondButton)
        moneyStack.addArrangedSubview(thirdButton)
        moneyStack.addArrangedSubview(withdrawAllButton)

        addSubview(doneButton)
        doneButton.snp.makeConstraints { make in
            make.top.bottom.trailing.equalToSuperview()
            make.width.equalTo(60)
        }

        createSuggestion(money: "")
    }

    private func makeSuggestionButton(title: String) -> UIButton {
        let button = makeButton(
            title: title,
            titleColor: UIColor(rgba: "#171717"),
            font: .sfProDisplaySemibold(16),
            background: .white,
            cornerRadius: 10,
            borderWidth: 1.0,
            borderColor: UIColor(rgba: "#ECEDEF")
        )
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        return button
    }

    private func makeButton(
        title: String? = nil,
        titleColor: UIColor = .black,
        font: UIFont? = nil,
        background: UIColor = .clear,
        cornerRadius: CGFloat = 0,
        borderWidth: CGFloat = 0,
        borderColor: UIColor = .clear
    ) -> UIButton {
        let button = UIButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = font
        button.setBackground(color: background, forState: .normal)
        button.setBackground(color: background, forState: .highlighted)
        button.layer.cornerRadius = cornerRadius
        button.clipsToBounds = true
        button.layer.borderColor = borderColor.cgColor
        button.layer.borderWidth = borderWidth
        return button
    }

    /// Multiplies without Int64 overflow; result capped at `ceiling`.
    private func cappedMultiply(_ value: Int64, by multiplier: Int64, ceiling: Int64 = maxSuggestion) -> Int64 {
        guard value > 0, multiplier > 0 else { return 0 }
        if value > ceiling / multiplier { return ceiling }
        return value * multiplier
    }

    private func applySuggestionButtons() {
        firstButton.setTitle(formatCurrencyWithoutSymbol(text: firstMoney), for: .normal)
        secondButton.setTitle(formatCurrencyWithoutSymbol(text: secondMoney), for: .normal)
        thirdButton.setTitle(formatCurrencyWithoutSymbol(text: thirdMoney), for: .normal)
        withdrawAllButton.setTitle("All", for: .normal)
        firstButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        secondButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        thirdButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        withdrawAllButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)

        let allMax = firstMoney == Self.maxSuggestionString
            && secondMoney == Self.maxSuggestionString
            && thirdMoney == Self.maxSuggestionString
        secondButton.isHidden = allMax
        thirdButton.isHidden = allMax
        withdrawAllButton.isHidden = withdrawAllMoney.isEmpty
    }

    func setWithdrawAllAmount(_ amount: Int64) {
        withdrawAllMoney = amount > 0 ? String(amount) : ""
        withdrawAllButton.isHidden = withdrawAllMoney.isEmpty
    }

    private func applyScaledSuggestions(base: Int64) {
        let first = min(base, Self.maxSuggestion)
        firstMoney = String(first)
        secondMoney = String(cappedMultiply(first, by: 10))
        thirdMoney = String(cappedMultiply(first, by: 100))
        applySuggestionButtons()
    }

    private func updateSuggestionFromMinimum(_ minimum: Int64) {
        let base = max(minimum, 0)
        applyScaledSuggestions(base: base)
    }

    /// Legacy transfer-like suggestions when no minimum is configured.
    private func updateLegacySuggestion(base: Int64, factor: Int64) {
        if base == 0 {
            firstMoney = "100000"
            secondMoney = "1000000"
            thirdMoney = "10000000"
        } else {
            let first = cappedMultiply(base, by: factor)
            firstMoney = String(first)
            secondMoney = String(cappedMultiply(first, by: 10))
            thirdMoney = String(cappedMultiply(first, by: 100))
        }
        applySuggestionButtons()
    }

    func createSuggestion(money: String) {
        firstButton.isHidden = false
        secondButton.isHidden = false
        thirdButton.isHidden = false
        withdrawAllButton.isHidden = withdrawAllMoney.isEmpty

        if money.isEmpty || money == "0" {
            if minimumAmount > 0 {
                updateSuggestionFromMinimum(minimumAmount)
            } else {
                updateLegacySuggestion(base: 0, factor: 10000)
            }
            return
        }

        let rawValue = Int64(money) ?? 0
        guard rawValue > 0 else {
            updateLegacySuggestion(base: 0, factor: 10000)
            return
        }

        if minimumAmount > 0 {
            // Keep leading digits, append zeros until >= stepAmount.
            // Example: min=1_000_000, input "2" -> 2_000_000 / 20_000_000 / 200_000_000
            var base = rawValue
            while base < minimumAmount {
                if base >= Self.maxSuggestion { break }
                let scaled = cappedMultiply(base, by: 10)
                if scaled == base { break }
                base = scaled
            }
            applyScaledSuggestions(base: base)
        } else {
            let digitCount = String(rawValue).count
            if digitCount == 1 {
                updateLegacySuggestion(base: rawValue, factor: 10000)
            } else if digitCount == 2 {
                updateLegacySuggestion(base: rawValue, factor: 1000)
            } else if digitCount == 3 || digitCount == 4 {
                updateLegacySuggestion(base: rawValue, factor: 100)
            } else if digitCount == 5 || digitCount == 6 || digitCount == 7 {
                updateLegacySuggestion(base: rawValue, factor: 10)
            } else if digitCount == 8 || digitCount == 9 {
                updateLegacySuggestion(base: rawValue, factor: 10)
                thirdButton.isHidden = true
            } else {
                firstButton.isHidden = true
                secondButton.isHidden = true
                thirdButton.isHidden = true
            }
            withdrawAllButton.isHidden = withdrawAllMoney.isEmpty
        }
    }

    private func formatCurrencyWithoutSymbol(text: String) -> String {
        if let value = Double(text) {
            return value.formatCurrencyWithoutSymbol()
        }
        return text
    }
}
