//
//  CCTGTransferInputMoneyView.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation
import UIKit
import RxSwift
import RxCocoa
import Popover

class CCTGTransferInputMoneyView: UIView {
    
    let inputStack = UIMaker.makeStackView(axis: .vertical, distributon: .fill, alignment: .leading, space: 4.0)
    let inputLabel = UIMaker.makeLabel(text: "Transfer.Input.Amount".localize, font: .systemFont(ofSize: 14, weight: .medium), color: R.color.textWeaker()!, numberOfLines: 1, alignment: .left)
    let inputTextfield = UIMaker.makeTextField(text: "", placeholder: "0 VND", font: .systemFont(ofSize: 18), color: .darkGray, alignment: .left)
    let divider = UIMaker.makeHorizontalLine(color: R.color.neutral20()!)
    let inputTextFieldStack = UIMaker.makeStackView(axis: .horizontal, distributon: .fill, alignment: .fill, space: 4)
    let clearButton = UIMaker.makeButton(image: R.image.transferHomeDeleteData())
    let infoButton = UIMaker.makeButton(image: R.image.informationBlueInput())
    let button = UIMaker.makeButton()
    let errorLabel = UIMaker.makeLabel(text: "", font: .systemFont(ofSize: 14, weight: .regular), color: R.color.error60()!, numberOfLines: 0)
    let toolBar = MoneySuggestionKeyboardView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 56))
    
    let guidelineLabel = UIMaker.makeLabel(text: "Nhập số tiền chênh lệch so với số tiền chính xác", font: .systemFont(ofSize: 14, weight: .regular), color: R.color.textWeaker()!)
    
    var guideOnEditing = false
    
    let popover = Popover(options: popoverOptions, showHandler: nil, dismissHandler: nil)
    static let popoverOptions = [
        .type(.auto),
        .cornerRadius(8),
        .animationIn(0.2),
        .animationOut(0.2),
        .blackOverlayColor(UIColor.clear),
        .arrowSize(CGSize(width: 16.0, height: 10.0)),
        .color(R.color.surfaceCardPress()!),
        .sideEdge(8)
    ] as [PopoverOption]
    
    private var currencyType = " VND"
    private var isNewLogic = false
    private let bag  = DisposeBag()
    private var maxLength = 12
    private let grayColor = R.color.neutral20()!
    private let orangeColor = R.color.primary50()!
    private let redColor = R.color.error60()!
    private let textPublishSubject = BehaviorSubject(value: "")
    private var cctgSuggestionBar: CCTGSuggestionKeyboardView?
    private var stepAmountForSuggestion: Int64 = 0
    private var withdrawAllAmount: Int64 = 0
    
    
    public var maxAmount: Double = 0
    public var isSetMaxAmount = false
    // set status by onNext this
    public let statusPublishSubject = BehaviorSubject(value: TransferInputStatus.InActive)
    // Subscribe this to get new data
    public var amount: Observable<String>{
        return textPublishSubject.asObservable()
    }
    //
    public var amountDidBeginEditting: Observable<Void> {
        return inputTextfield.rx.controlEvent([.editingDidBegin]).asObservable()
    }
    //
    public var amountDidEndEditting: Observable<Void> {
        return inputTextfield.rx.controlEvent([.editingDidEnd]).asObservable()
    }
    //Alway show error label flag
    public var isAlwayShowErrorLabel = false
    public var heightInputLabel = 18.0
    public var alwayShowClearButtonWhenHasValue = true
    public var isEnableSuggestToolbar = true {
        didSet {
            inputTextfield.inputAccessoryView = isEnableSuggestToolbar ? toolBar : nil
            if !isEnableSuggestToolbar {
                inputTextfield.addDoneButtonOnKeyboard()
            }
        }
    }
    
    public var amounFonttType: TextfieldAttributedType = .Bold
    public var unitFontType: TextfieldAttributedType = .Regular
    public var placeHolderFonttType: TextfieldAttributedType = .PlaceholderBold
    
    func updateClearButton(isEmpty: Bool) {
        if alwayShowClearButtonWhenHasValue {
            clearButton.isHidden = isEmpty
        } else {
            clearButton.isHidden = true
        }
    }
    
    // MARK: - Life cycle
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupViews()
        
        setupBindings()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        
        setupViews()
        
        setupBindings()
    }
    
    func setCurrency(ccy: String){
        currencyType = ccy
        
        inputTextfield.attributedText = nil
        
        inputTextfield.setAttributedPlaceholder(elements: [
            (text: "0", type: placeHolderFonttType),
            (text: currencyType, type: .PlaceholderRegular)
        ])
        
//        inputTextfield.setAttributedText(elements: [(text: "0", type: .Bold),
//                                                    (text: currencyType, type: .Regular)])
        
        // 3. Reset data
        textPublishSubject.onNext("")
        
        
        // 4. Hide clear button
        clearButton.isHidden = true
    }
    
    func newLogicQr(isLogicQr: Bool) {
        isNewLogic = isLogicQr
        if isLogicQr {
            inputTextfield.keyboardType = Self.isDotDecimalNumberFormat ? .decimalPad : .numbersAndPunctuation
        } else {
            inputTextfield.keyboardType = .numberPad
        }
    }
    
    // MARK: - UI
    fileprivate func setupSuggestion() {
        // suggestion view
        toolBar.createSuggestion(money: getAmount())
        toolBar.doneButton.rx.tap.asObservable().subscribe({ _ in
            Utils.getTopMostViewController()?.view.endEditing(true)
        }).disposed(by: bag)
        toolBar.firstButton.rx.tap.asObservable().subscribe({ [weak self] _ in
            guard let self = self else { return }
            self.setAmount(self.toolBar.firstMoney)
            Utils.getTopMostViewController()?.view.endEditing(true)
        }).disposed(by: bag)
        toolBar.secondButton.rx.tap.asObservable().subscribe({ [weak self] _ in
            guard let self = self else { return }
            self.setAmount(self.toolBar.secondMoney)
            Utils.getTopMostViewController()?.view.endEditing(true)
        }).disposed(by: bag)
        toolBar.thirdButton.rx.tap.asObservable().subscribe({ [weak self] _ in
            guard let self = self else { return }
            self.setAmount(self.toolBar.thirdMoney)
            Utils.getTopMostViewController()?.view.endEditing(true)
        }).disposed(by: bag)
        
        if isEnableSuggestToolbar {
            inputTextfield.inputAccessoryView = toolBar
        }
    }
    
    fileprivate func makeConstraint() {
        // Layout
        inputStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        inputLabel.snp.makeConstraints { make in
            make.height.equalTo(heightInputLabel)
        }
        // stack container include textfield + clear button + infor button
        inputTextFieldStack.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(32)
        }
        // of textfield
        clearButton.snp.makeConstraints { make in
            make.size.equalTo(32)
        }
        divider.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(1)
        }
        errorLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
        }
        
        guidelineLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
        }
        
        guidelineLabel.isHidden = true
    }
    
    fileprivate func addView() {
        // Top container
        addSubview(inputStack)
        // "So tien"
        inputStack.addArrangedSubview(inputLabel) // height 18
        // Stack container include textfield + clear button + infor button
        inputStack.addArrangedSubview(inputTextFieldStack) // height 32
        // Bottom line
        inputStack.addArrangedSubview(divider)
        // Error message (optional)
        inputStack.addArrangedSubview(errorLabel)
        inputStack.addArrangedSubview(guidelineLabel)
        // Add component to stack
        inputTextFieldStack.addArrangedSubview(inputTextfield)
        inputTextFieldStack.addArrangedSubview(clearButton)
        inputTextFieldStack.addArrangedSubview(infoButton)
        clearButton.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        infoButton.setContentHuggingPriority(.defaultHigh, for: .horizontal)
    }
    
    private func setupViews() {
        
        addView()
        
        // Constraints
        makeConstraint()
        
        // For textfield
        setupSuggestion()
        
        // Other setup
        clearButton.isHidden = true
        infoButton.isHidden = true
        errorLabel.numberOfLines = 0
        inputTextfield.keyboardType = .numberPad
        inputTextfield.delegate = self
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05, execute: {
            self.inputTextfield.setAttributedPlaceholder(elements: [(text: "0", type: self.placeHolderFonttType),
                                                                    (text: self.currencyType, type: .PlaceholderRegular)])
        })
        // Emit initial data
        textPublishSubject.onNext("")
    }
    
    // MARK: - Binding
    private func setupBindings() {
        
        // setup stutus appearance
        _ = inputTextfield.rx.controlEvent([.editingDidBegin])
            .asObservable()
            .withLatestFrom(statusPublishSubject.asObservable())
            .filter({ transferInputMoneyStatus in
                return  transferInputMoneyStatus == TransferInputStatus.InActive
            })
            .map({_ in TransferInputStatus.Active}).bind(to: statusPublishSubject)
            .disposed(by: bag)
        
        _ = inputTextfield.rx.controlEvent([.editingDidEnd])
            .asObservable()
            .withLatestFrom(statusPublishSubject.asObservable())
            .filter({ transferInputMoneyStatus in
                return  transferInputMoneyStatus == TransferInputStatus.Active
            })
            .map({_ in TransferInputStatus.InActive}).bind(to: statusPublishSubject)
            .disposed(by: bag)
        
        inputTextfield.rx.controlEvent([.editingDidEnd])
            .asObservable()
            .withLatestFrom(amount)
            .withUnretained(self)
            .map({ $0.alwayShowClearButtonWhenHasValue ? $1.isEmpty : true})
            .bind(to: clearButton.rx.isHidden)
            .disposed(by: bag)
        
        //        inputTextfield.rx.controlEvent([.editingDidEnd])
        //            .asObservable()
        //            .map({true})
        //            .bind(to: clearButton.rx.isHidden)
        //            .disposed(by: bag)
        //
        //        inputTextfield.rx.controlEvent([.editingDidBegin])
        //            .withLatestFrom(textPublishSubject)
        //            .filter({$0.count > 0})
        //            .map({_ in false})
        //            .bind(to: clearButton.rx.isHidden)
        //            .disposed(by: bag)
        
        statusPublishSubject.asObservable().subscribe(onNext: { [weak self] status in
            guard let self = self else { return }
            switch status {
            case .Active:
                self.divider.backgroundColor = self.orangeColor
                self.divider.snp.updateConstraints { make in
                    make.height.equalTo(2)
                }
                self.errorLabel.isHidden = self.isAlwayShowErrorLabel ? false : true
                self.guidelineLabel.isHidden = !self.guideOnEditing
            case .InActive:
                self.divider.backgroundColor = self.grayColor
                self.divider.snp.updateConstraints { make in
                    make.height.equalTo(1)
                }
                self.errorLabel.isHidden = self.isAlwayShowErrorLabel ? false : true
                self.guidelineLabel.isHidden = true
            case .Error(let errorDescription):
                self.divider.backgroundColor = self.redColor
                self.divider.snp.updateConstraints { make in
                    make.height.equalTo(2)
                }
                self.errorLabel.isHidden = false
                self.errorLabel.text = errorDescription
                self.guidelineLabel.isHidden = true
            }
        })
        .disposed(by: bag)
        // action for clear button
        clearButton.rx.tap.map({nil}).bind(to: inputTextfield.rx.text).disposed(by: bag)
        clearButton.rx.tap.map({"0"}).bind(to: textPublishSubject).disposed(by: bag)
        clearButton.rx.tap.map({true}).bind(to: clearButton.rx.isHidden).disposed(by: bag)
        clearButton.rx.tap.asObservable().subscribe(onNext: { _ in
            self.inputTextfield.becomeFirstResponder()
        }).disposed(by: bag)
        // once have new amount -> create new suggestion
        textPublishSubject.asObservable().subscribe(onNext: { [weak self] amount in
            guard let self else { return }
            self.toolBar.createSuggestion(money: amount)
            guard let bar = self.cctgSuggestionBar else { return }
            bar.minimumAmount = self.stepAmountForSuggestion
            bar.createSuggestion(money: amount)
        }).disposed(by: bag)
    }
    
    // MARK: - Public Function
    /// Get raw amount of input textfield 1,000,000 VND -> Ouput 1000000
    /// - Returns: String raw text
    func getAmount() -> String {
        var s = inputTextfield.text ?? ""
        s = s.replacingOccurrences(of: currencyType, with: "")
        s = s.replacingOccurrences(of: ",", with: "")
        return s
    }
    
    /// Set amount from outside. Input 1000000 -> 1,000,000 VND
    /// - Parameter string: amount with string type. Ex: 1000000
    func setAmount(_ string: String, isHideButton: Bool = false) {
        let formatedString: String
        if let _ = string.double {
            formatedString = Utils.formatCurrencyWithoutSymbol(text: string)
            inputTextfield.setAttributedText(elements: [(text: formatedString, type: amounFonttType),
                                                        (text: currencyType, type: unitFontType)])
        } else {
            formatedString = ""
            inputTextfield.text?.removeAll()
        }
        textPublishSubject.onNext(string)
        if(isHideButton){
            clearButton.isHidden = true
        }else{
            clearButton.isHidden = formatedString.length == 0 ? true : false
        }
        
    }
    
    
    
    func setInputLabel(text: String = "Transfer.Input.Amount".localize){
        inputLabel.text = text
    }

    /// Floor for the CCTG suggestion chips. Empty input shows step, step×10 and step×100.
    func setStepAmountForSuggestion(_ value: Int64) {
        stepAmountForSuggestion = max(value, 0)
        installCCTGSuggestionIfNeeded()
        cctgSuggestionBar?.minimumAmount = stepAmountForSuggestion
        cctgSuggestionBar?.createSuggestion(money: getAmount())
    }

    /// Shows the All chip with this raw amount. Zero hides the chip.
    func setWithdrawAllAmount(_ value: Int64) {
        withdrawAllAmount = max(value, 0)
        installCCTGSuggestionIfNeeded()
        cctgSuggestionBar?.setWithdrawAllAmount(withdrawAllAmount)
        cctgSuggestionBar?.createSuggestion(money: getAmount())
    }

    private func installCCTGSuggestionIfNeeded() {
        guard cctgSuggestionBar == nil else { return }
        let bar = CCTGSuggestionKeyboardView(
            frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 56)
        )
        cctgSuggestionBar = bar
        inputTextfield.inputAccessoryView = bar

        bar.doneButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                self?.inputTextfield.resignFirstResponder()
            })
            .disposed(by: bag)
        bar.firstButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                guard let self else { return }
                self.setAmount(bar.firstMoney)
                self.inputTextfield.resignFirstResponder()
            })
            .disposed(by: bag)
        bar.secondButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                guard let self else { return }
                self.setAmount(bar.secondMoney)
                self.inputTextfield.resignFirstResponder()
            })
            .disposed(by: bag)
        bar.thirdButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                guard let self else { return }
                self.setAmount(bar.thirdMoney)
                self.inputTextfield.resignFirstResponder()
            })
            .disposed(by: bag)
        bar.withdrawAllButton.rx.tap
            .subscribe(onNext: { [weak self] _ in
                guard let self else { return }
                let amount = bar.withdrawAllMoney
                guard !amount.isEmpty else { return }
                self.setAmount(amount)
                self.inputTextfield.resignFirstResponder()
            })
            .disposed(by: bag)
    }
    
    func setMaxValue(amount: Double) {
        isSetMaxAmount = true
        maxAmount = amount
    }
    
    /// Set limit length for input textfield
    /// - Parameter length: Int
    func setMaximalLength(_ length: Int) {
        maxLength = length
    }
    
    func resetAmount() {
        inputTextfield.text?.removeAll()
        textPublishSubject.onNext("")
        clearButton.isHidden = true
    }
    
    ///  Limit only for transfer flow
    /// - Parameters:
    ///   - napas:
    ///   - citad:
    ///   - day:
    func showLimit(napas: String?, citad: String?, day: String) {
        infoButton.isHidden = false
        infoButton.removeTarget(nil, action: nil, for: .allEvents)
        // action for limit on transfer flow
        infoButton.rx.tap.subscribe(onNext: { [weak self] _ in
            guard let self = self else { return }
            if let napas = napas, let citad = citad {
                let limitView = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 110))
                limitView.setData([("Transfer.Input.Limit.Napas".localize, napas),
                                   ("Transfer.Input.Limit.Citad".localize, citad),
                                   ("Transfer.Input.Limit.Day".localize, day)])
                self.popover.show(limitView, fromView: self.infoButton)
            } else {
                let limitView = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 45))
                limitView.setData([("Transfer.Input.Limit.Day".localize, day)])
                self.popover.show(limitView, fromView: self.infoButton)
            }
        }).disposed(by: bag)
    }
    
    func showLimitSHS(day: String, month: String) {
        infoButton.isHidden = false
        infoButton.removeTarget(nil, action: nil, for: .allEvents)
        // action for limit on transfer flow
        infoButton.rx.tap.subscribe(onNext: { [weak self] _ in
            guard let self = self else { return }
            let limitView = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 80))
            limitView.setData([("Transfer.Input.Limit.Day".localize, day),
                               ("Transfer.Input.Limit.RemainingMonth".localize, day)])
            self.popover.show(limitView, fromView: self.infoButton)
        }).disposed(by: bag)
    }
    
    func showeKYCLimit(limit: String) {
        infoButton.isHidden = false
        infoButton.removeTarget(nil, action: nil, for: .allEvents)
        // action for limit on transfer flow
        infoButton.rx.tap.subscribe(onNext: { [weak self] _ in
            guard let self = self else { return }
            let eKYClimitView = eKYCLimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 68))
            eKYClimitView.setData(("Transfer.Input.Limit.eKYC".localize, limit))
            self.popover.show(eKYClimitView, fromView: self.infoButton)
        }).disposed(by: bag)
    }
    
    func showSameCifLimitView(limit: String, isHidden: Bool = false) {
        infoButton.isHidden = isHidden
        if !isHidden{
            infoButton.removeTarget(nil, action: nil, for: .allEvents)
            // action for limit on transfer flow
            infoButton.rx.tap.subscribe(onNext: { [weak self] _ in
                guard let self = self else { return }
                let sameCifLimitView = SameCifLimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 68))
                sameCifLimitView.setData(("Transfer.Input.Limit.sameCif".localize, limit))
                self.popover.show(sameCifLimitView, fromView: self.infoButton)
            }).disposed(by: bag)
        }
    }
    
    func showLimitByDay(limitTitle: String,limit: String) {
        let limitByDay = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 40))
        limitByDay.setData([(limitTitle, limit)])
        popover.show(limitByDay, fromView: infoButton)
    }
    
    func showLimitFX(limitDayRemaining: String, limitDay: String) {
        let limitByDay = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 40))
        limitByDay.setData([("Hạn mức còn lại trong ngày: ", limitDayRemaining),("Hạn mức giao dịch trong ngày: ", limitDay)])
        popover.show(limitByDay, fromView: infoButton)
    }
    
    
    func showLimitQr(limitTitle: String,limit: String, limitPerTitle:String, limitPer: String) {
        let limitByDay = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 68))
        limitByDay.setData([(limitTitle, limit),(limitPerTitle, limitPer)])
        popover.show(limitByDay, fromView: infoButton)
    }
    
    func showLimitInvestment( time: String,day: String) {
        let limitByDay = LimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 120))
        limitByDay.setData([("Transfer.Input.Limit.Napas".localize, time),("Payment.Limit.Day".localize, day)])
        popover.show(limitByDay, fromView: infoButton)
        
    }
    
    func showLimitInvestmentMonth(month: String) {
        let eKYClimitView = eKYCLimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 68))
        eKYClimitView.setData(("Transfer.Input.Limit.eKYC".localize, month))
        self.popover.show(eKYClimitView, fromView: self.infoButton)
        
    }
    
    func showLimitInvestmentMonthNew(month: String) {
        let eKYClimitView = eKYCLimitPopoverView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width - 28, height: 68))
        eKYClimitView.setData(("Hạn mức còn lại trong tháng: ", month))
        self.popover.show(eKYClimitView, fromView: self.infoButton)
        
    }
    
    func showCardLimitWithString(text: String) {
        infoButton.isHidden = false
        infoButton.removeTarget(nil, action: nil, for: .allEvents)
        infoButton.rx
            .tap
            .subscribe(onNext: {[weak self] _ in
                guard let self = self else { return }
                Utils.showTooltip(textAtt: text.painted(color: .black, size: 14), fromView: self.infoButton)
            })
            .disposed(by: bag)
    }
    
    func showTooltipWithAttributeString(textAtt: NSAttributedString, fontSize: CGFloat = 14, widthView: CGFloat? = nil) {
        infoButton.isHidden = false
        infoButton.removeTarget(nil, action: nil, for: .allEvents)
        infoButton.rx.tap
            .subscribe(with: self, onNext: { wself,_ in
                Utils.showTooltip(textAtt: textAtt, fontSize: fontSize, fromView: wself.infoButton, widthView: widthView)
            })
            .disposed(by: bag)
    }
}

// MARK: - Decimal input helpers (newLogicQr)
private extension CCTGTransferInputMoneyView {
    /// `true` when iOS Region uses `.` as decimal separator (dot-decimal number format).
    static var isDotDecimalNumberFormat: Bool {
        (Locale.current.decimalSeparator ?? ".") == "."
    }

    /// Maps the locale decimal-pad key to `.` when region uses `,` as decimal separator.
    func normalizedDecimalInput(_ string: String) -> String {
        let localeDecimal = Locale.current.decimalSeparator ?? "."
        if string == localeDecimal {
            return "."
        }
        return string.replacingOccurrences(of: ",", with: "")
    }

    func stripGroupingCommas(from text: String) -> String {
        text.replacingOccurrences(of: ",", with: "")
    }
}

extension CCTGTransferInputMoneyView: UITextFieldDelegate {
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        let selectedRange = textField.selectedTextRange
        let cursorOffset = textField.offset(from: textField.beginningOfDocument, to: selectedRange!.start)
        if cursorOffset >= (textField.attributedText?.string.count ?? 0) - 4 {
            let arbitraryValue: Int = textField.attributedText?.string.count ?? 0
            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: arbitraryValue - 4) {
                textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        
        if isNewLogic {
            let localeDecimal = Locale.current.decimalSeparator ?? "."
            if string == "," && localeDecimal != "," { return false }

            let stringMaybeChanged = normalizedDecimalInput(string)
            let allowed = CharacterSet(charactersIn: "0123456789.")
            if stringMaybeChanged.rangeOfCharacter(from: allowed.inverted) != nil { return false }

            let currentRawAmount = stripGroupingCommas(
                from: (textField.attributedText?.string ?? textField.text ?? "")
                    .replacingOccurrences(of: currencyType, with: "")
            )
            if stringMaybeChanged == "." && currentRawAmount.contains(".") { return false }

            guard let selectedRange = textField.selectedTextRange else { return false }
            let cursorOffset = textField.offset(from: textField.beginningOfDocument, to: selectedRange.start)

            var textFieldTextStr = textField.attributedText?.string ?? ""
            let textFieldTextStrLength = textFieldTextStr.count
            var nsRange = range

            let maxLenOfRange = textFieldTextStrLength - currencyType.count
            if cursorOffset > max(0, maxLenOfRange) {
                nsRange.location = maxLenOfRange
                if stringMaybeChanged.isEmpty { nsRange.location -= 1 }
            }

            if nsRange.location + nsRange.length > max(0, maxLenOfRange) {
                nsRange.length = maxLenOfRange - nsRange.location
            }

            textFieldTextStr = textFieldTextStr.replacingOccurrences(of: currencyType, with: "")

            guard let swiftRange = Range(nsRange, in: textFieldTextStr) else { return false }
            var newTextFieldTextStr = textFieldTextStr.replacingCharacters(in: swiftRange, with: stringMaybeChanged)
            var newAddCursorOffset = nsRange.location + stringMaybeChanged.count
            newTextFieldTextStr = stripGroupingCommas(from: newTextFieldTextStr)

            if stringMaybeChanged == "." {
                let rawBefore = stripGroupingCommas(from: textFieldTextStr)
                if rawBefore.isEmpty { return false }
                if rawBefore.contains(".") { return false }
            }

            let rawCurrent = stripGroupingCommas(from: textFieldTextStr)
            if rawCurrent == "0" {
                if stringMaybeChanged.isEmpty {
                    // allow deletion
                } else if stringMaybeChanged == "." {
                    // allow 0.
                } else if stringMaybeChanged == "0" {
                    return false
                } else {
                    newTextFieldTextStr = stringMaybeChanged
                    newAddCursorOffset = nsRange.location + stringMaybeChanged.count
                }
            }

            if newTextFieldTextStr.count > 1,
               newTextFieldTextStr.hasPrefix("0"),
               !newTextFieldTextStr.hasPrefix("0.") {
                return false
            }

            if newTextFieldTextStr.count > maxLength {
                let startIndex = newTextFieldTextStr.index(newTextFieldTextStr.startIndex, offsetBy: maxLength)
                newTextFieldTextStr = String(newTextFieldTextStr[..<startIndex])
            }

            let textFieldTextNewStr = Utils.formatCurrencyWithoutSymbolQr(text: newTextFieldTextStr)

            let lastGroupingCount = textFieldTextStr.numberOfOccurrencesOf(string: ",")
            let newGroupingCount = textFieldTextNewStr.numberOfOccurrencesOf(string: ",")
            newAddCursorOffset += (newGroupingCount - lastGroupingCount)

            if textFieldTextNewStr.count == 0 {
                  textField.attributedText = nil

                  textField.setAttributedPlaceholder(elements: [
                      (text: "0", type: placeHolderFonttType),
                      (text: currencyType, type: .PlaceholderRegular)
                  ])

                  textPublishSubject.onNext("")
                  clearButton.isHidden = true

                  if let start = textField.position(from: textField.beginningOfDocument, offset: 0) {
                      textField.selectedTextRange = textField.textRange(from: start, to: start)
                  }

                  return false

            } else {
                if alwayShowClearButtonWhenHasValue {
                    clearButton.isHidden = false
                }
                textField.setAttributedText(elements: [(text: textFieldTextNewStr, type: .Bold),
                                                       (text: currencyType, type: .Regular)])

            }

            if isSetMaxAmount {
                let newDouble = Double(newTextFieldTextStr) ?? 0
                let numberString = newDouble > maxAmount ? String(maxAmount) : newTextFieldTextStr
                textPublishSubject.onNext(numberString)
                textField.setAttributedText(elements: [
                    (text: Utils.formatCurrencyWithoutSymbolQr(text: numberString == newTextFieldTextStr ? newTextFieldTextStr : numberString), type: amounFonttType),
                    (text: currencyType, type: unitFontType)
                ])
            } else {
                textPublishSubject.onNext(newTextFieldTextStr)
            }

            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: newAddCursorOffset) {
                DispatchQueue.main.async {
                    textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
                }
            }

            return false

        } else {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            if !allowedCharacters.isSuperset(of: characterSet) { return false }
            
            let stringMaybeChanged = string
            let selectedRange = textField.selectedTextRange
            let cursorOffset = textField.offset(from: textField.beginningOfDocument, to: selectedRange!.start)
            var textFieldTextStr = textField.attributedText?.string ?? ""
            let textFieldTextStrLength = textFieldTextStr.count
            var range = range
            let currencyTypeLen = currencyType.count
            let maxLenOfRange = textFieldTextStrLength - currencyTypeLen
            
            if (cursorOffset > max(0,maxLenOfRange)) {
                range.location = maxLenOfRange
                if stringMaybeChanged == "" { // delete
                    range.location = range.location - 1
                }
            }
            
            // select all
            if range.location + range.length >  max(0,maxLenOfRange) {
                range.length = maxLenOfRange - range.location
            }
            
            textFieldTextStr = textFieldTextStr.replacingOccurrences(of: currencyType, with: "")
            // after append character, that is entered form keyboard
            var newTextFieldTextStr = textFieldTextStr.replacingCharacters(in: Range(range, in: textFieldTextStr)!, with: stringMaybeChanged)
            var newAddCursorOffset = range.location + stringMaybeChanged.count
            newTextFieldTextStr = newTextFieldTextStr.replacingOccurrences(of: ",", with: "")
            if (newTextFieldTextStr == "0") { return false } //
            let lastNumberOfPhay = textFieldTextStr.numberOfOccurrencesOf(string: ",")
            if newTextFieldTextStr.count > maxLength {
                let startIndex = newTextFieldTextStr.index(newTextFieldTextStr.startIndex, offsetBy: maxLength)
                newTextFieldTextStr = String(newTextFieldTextStr[..<startIndex])
            }
            
            // Add groupingSeparator
            let textFieldTextNewStr = Utils.formatCurrencyWithoutSymbol(text: newTextFieldTextStr)
            let newNumberOfPhay = textFieldTextNewStr.numberOfOccurrencesOf(string: ",")
            newAddCursorOffset += (newNumberOfPhay - lastNumberOfPhay)
            // Bind to textfield
            if textFieldTextNewStr.count == 0 { // delete all
                textField.attributedText = nil
                textField.setAttributedPlaceholder(elements: [
                    (text: "0", type: placeHolderFonttType),
                    (text: currencyType, type: .PlaceholderRegular)
                ])
                clearButton.isHidden = true
            } else { // format
                if textFieldTextNewStr == "0" {
                    clearButton.isHidden = true
                    textField.attributedText = nil
                }
                else {
                    if alwayShowClearButtonWhenHasValue {
                        clearButton.isHidden = false
                    }
                    textField.setAttributedText(elements: [(text: textFieldTextNewStr, type: amounFonttType),
                                                           (text: currencyType, type: unitFontType)])
                }
            }
            
            // Is set max amount
            if isSetMaxAmount {
                let newDouble = Double(newTextFieldTextStr) ?? 0
                
                let numberString = newDouble > maxAmount ? String(Int(maxAmount)) : newTextFieldTextStr
                textPublishSubject.onNext(numberString)
                textField.setAttributedText(elements: [(text: Utils.formatCurrencyWithoutSymbol(text: numberString), type: amounFonttType),
                                                       (text: currencyType, type: unitFontType)])
            } else {
                // Emit new data
                textPublishSubject.onNext(newTextFieldTextStr)
            }
            
            // Update location of cursor
            if let newPosition = textField.position(from: textField.beginningOfDocument, offset: newAddCursorOffset) {
                DispatchQueue.main.asyncAfter(deadline: .now()) {
                    textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
                }
            }
            
            return false
        }
        
        
    }
}
