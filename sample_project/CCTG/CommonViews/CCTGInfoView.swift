//
//  CCTGInfoView.swift
//  SHB SAHA
//
//  Created by sp7 on 23/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit

/// One label-value row. Both sides take an attributed string so each screen
/// can choose its own font and color, including mixed styles inside the value.
final class CCTGInfoView: UIView {

    private let rowStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .top
        stack.distribution = .fill
        return stack
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .right
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        label.setContentHuggingPriority(.required, for: .horizontal)
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        rowStack.addArrangedSubview(titleLabel)
        rowStack.addArrangedSubview(valueLabel)
        addSubview(rowStack)
        rowStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func config(title: NSAttributedString, value: NSAttributedString) {
        titleLabel.attributedText = title
        valueLabel.attributedText = value
    }

    func config(
        title: String,
        value: String,
        titleAttributes: [NSAttributedString.Key: Any] = CCTGInfoStyle.title,
        valueAttributes: [NSAttributedString.Key: Any] = CCTGInfoStyle.value
    ) {
        config(
            title: NSAttributedString(string: title, attributes: titleAttributes),
            value: NSAttributedString(string: value, attributes: valueAttributes)
        )
    }
}

enum CCTGInfoStyle {
    static let title: [NSAttributedString.Key: Any] = [
        .font: UIFont.sfProDisplayRegular(16),
        .foregroundColor: UIColor.appColor(.cl_605E54)
    ]

    static let value: [NSAttributedString.Key: Any] = [
        .font: UIFont.sfProDisplayMedium(16),
        .foregroundColor: UIColor.appColor(.cl_201D0F)
    ]

    static func amount(_ amount: String, currency: String = "VND", amountColor: UIColor) -> NSAttributedString {
        let text = NSMutableAttributedString(
            string: amount,
            attributes: [
                .font: UIFont.sfProDisplaySemibold(16),
                .foregroundColor: amountColor
            ]
        )
        text.append(NSAttributedString(
            string: " \(currency)",
            attributes: [
                .font: UIFont.sfProDisplayRegular(16),
                .foregroundColor: UIColor(hex: "#8A8881")
            ]
        ))
        return text
    }
}
