//
//  CCTGInitialAmountInputView.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

/// Underline amount field cloned from the Auto Earning money input, sized for the profit calculator.
final class CCTGInitialAmountInputView: UIView, UITextFieldDelegate {

    private static let currencySuffix = " VND"
    private let amountRelay = BehaviorRelay<String>(value: "")
    private var maxLength = 12

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayMedium(14)
        label.textColor = .appColor(.cl_605E54)
        label.text = "Với số tiền mua ban đầu"
        return label
    }()

    private let inputTextField: UITextField = {
        let textField = UITextField()
        textField.font = .sfProDisplaySemibold(16)
        textField.textColor = .appColor(.cl_201D0F)
        textField.keyboardType = .numberPad
        textField.clearButtonMode = .always
        return textField
    }()

    private let underline: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()

    private let hintLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        label.numberOfLines = 0
        return label
    }()

    var amount: Observable<String> { amountRelay.asObservable() }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setAmount(_ raw: String) {
        let digits = raw.filter(\.isNumber)
        amountRelay.accept(digits)
        render(digits)
    }

    func setHint(_ text: String, isError: Bool) {
        hintLabel.text = text
        let color: UIColor = isError ? UIColor(hex: "#EF3A2E") : .appColor(.cl_605E54)
        hintLabel.textColor = color
        underline.backgroundColor = isError ? UIColor(hex: "#EF3A2E") : .appColor(.cl_E9E8E7)
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        setAmount("")
        return false
    }

    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        let allowed = CharacterSet.decimalDigits
        if !string.isEmpty, !allowed.isSuperset(of: CharacterSet(charactersIn: string)) {
            return false
        }
        let full = textField.attributedText?.string ?? ""
        guard let textRange = Range(range, in: full) else { return false }
        var next = full.replacingCharacters(in: textRange, with: string)
        next = next
            .replacingOccurrences(of: Self.currencySuffix, with: "")
            .replacingOccurrences(of: ",", with: "")
            .filter(\.isNumber)
        if next.count > maxLength {
            next = String(next.prefix(maxLength))
        }
        setAmount(next)
        return false
    }
}

private extension CCTGInitialAmountInputView {
    func setup() {
        let stack = UIStackView(arrangedSubviews: [titleLabel, inputTextField, underline, hintLabel])
        stack.axis = .vertical
        stack.spacing = 4
        addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        underline.snp.makeConstraints { $0.height.equalTo(1) }
        inputTextField.delegate = self
    }

    func render(_ digits: String) {
        guard !digits.isEmpty else {
            inputTextField.attributedText = nil
            inputTextField.placeholder = "0 VND"
            return
        }
        let formatted = Utils.formatCurrencyWithoutSymbol(text: digits)
        inputTextField.setAttributedText(elements: [
            (text: formatted, type: .Custom([
                .font: UIFont.sfProDisplaySemibold(16),
                .foregroundColor: UIColor.appColor(.cl_201D0F)
            ])),
            (text: Self.currencySuffix, type: .Regular)
        ])
    }
}

extension Reactive where Base: CCTGInitialAmountInputView {
    var hint: Binder<(String, Bool)> {
        Binder(base) { view, value in
            view.setHint(value.0, isError: value.1)
        }
    }
}
