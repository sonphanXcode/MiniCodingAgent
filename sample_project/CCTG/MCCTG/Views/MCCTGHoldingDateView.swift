//
//  MCCTGHoldingDateView.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

/// Date field on the buy form. Shows the maturity date and, once a date is chosen, the holding period.
final class MCCTGHoldingDateView: UIView {

    private let rootStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.alignment = .fill
        return stack
    }()

    private let dateStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .fill
        return stack
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(14)
        label.textColor = UIColor(hex: "#171717")
        label.text = "Ngày đến hạn"
        return label
    }()

    private let valueRow = UIView()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(16)
        label.textColor = UIColor(hex: "#808183")
        label.text = "dd-mm-yyyy"
        return label
    }()

    private let calendarIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "ic_calendar")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let underline: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()

    private let holdingStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .fill
        stack.isHidden = true
        return stack
    }()

    private let holdingTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        label.text = "Thời hạn nắm giữ"
        return label
    }()

    private let holdingValueLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setDateText(_ text: String, isPlaceholder: Bool) {
        dateLabel.text = text
        dateLabel.textColor = isPlaceholder ? UIColor(hex: "#808183") : .appColor(.cl_201D0F)
        dateLabel.font = isPlaceholder ? .sfProDisplayRegular(16) : .sfProDisplaySemibold(16)
    }

    func setHoldingPeriodText(_ text: String?) {
        holdingValueLabel.text = text
        holdingStack.isHidden = text == nil
    }
}

private extension MCCTGHoldingDateView {
    func setupViews() {
        valueRow.addSubview(dateLabel)
        valueRow.addSubview(calendarIcon)

        dateStack.addArrangedSubview(titleLabel)
        dateStack.addArrangedSubview(valueRow)
        dateStack.addArrangedSubview(underline)

        holdingStack.addArrangedSubview(holdingTitleLabel)
        holdingStack.addArrangedSubview(holdingValueLabel)

        rootStack.addArrangedSubview(dateStack)
        rootStack.addArrangedSubview(holdingStack)
        addSubview(rootStack)

        rootStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        dateLabel.snp.makeConstraints { make in
            make.top.bottom.leading.equalToSuperview()
            make.trailing.lessThanOrEqualTo(calendarIcon.snp.leading).offset(-8)
        }

        calendarIcon.snp.makeConstraints { make in
            make.centerY.equalTo(dateLabel)
            make.trailing.equalToSuperview()
            make.size.equalTo(24)
        }

        underline.snp.makeConstraints { make in
            make.height.equalTo(1)
        }
    }
}

extension Reactive where Base: MCCTGHoldingDateView {
    /// Text plus whether it is still the placeholder.
    var dateText: Binder<(String, Bool)> {
        Binder(base) { view, value in
            view.setDateText(value.0, isPlaceholder: value.1)
        }
    }

    /// Nil hides the holding-period block under the date field.
    var holdingPeriodText: Binder<String?> {
        Binder(base) { view, text in
            view.setHoldingPeriodText(text)
        }
    }
}
