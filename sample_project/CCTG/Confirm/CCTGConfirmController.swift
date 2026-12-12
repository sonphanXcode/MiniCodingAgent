//
//  CCTGConfirmController.swift
//  SHB SAHA
//
//  Created by sp7 on 25/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class CCTGConfirmController: BaseViewController {

    private let headerView = CCTGHeaderView()
    private let mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    private let mainStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 24, right: 16)
        return stack
    }()

    private let amountTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        label.numberOfLines = 0
        label.text = "Số tiền mua Tiền gửi Sinh Lộc"
        return label
    }()
    private let amountValueLabel = UILabel()
    private let amountWordsLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        label.numberOfLines = 0
        return label
    }()
    private let separator: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()

    private let productRow = CCTGInfoView()
    private let holdingRow = CCTGInfoView()
    private let yieldRow = CCTGInfoView()
    private let purchaseDateRow = CCTGInfoView()
    private let maturityDateRow = CCTGInfoView()
    private let accountRow = CCTGInfoView()
    private let profitRow = CCTGInfoView()
    private let totalRow = CCTGInfoView()
    private let noteView = MCCTGNoteView()
    private let referralView = CCTGReferralInputView()
    private let bottomButton = CCTGCustomButton()

    private let viewModel: CCTGConfirmViewModel

    init(viewModel: CCTGConfirmViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        bindViewModel()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }
}

private extension CCTGConfirmController {
    func setupView() {
        view.backgroundColor = .white
        setupCCTGHeader(headerView, title: "Xác nhận thông tin")
        bottomButton.preSetup(isTwoButton: false, titleFirstButton: "Tiếp tục")
        bottomButton.configure(with: .active)

        let amountBlock = UIStackView(arrangedSubviews: [amountTitleLabel, amountValueLabel, amountWordsLabel])
        amountBlock.axis = .vertical
        amountBlock.spacing = 2

        let rows = UIStackView(arrangedSubviews: [
            productRow, holdingRow, yieldRow, purchaseDateRow,
            maturityDateRow, accountRow, profitRow, totalRow
        ])
        rows.axis = .vertical
        rows.spacing = 16

        let borderedRows = UIView()
        borderedRows.addSubview(rows)
        rows.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(16)
        }
        let line = UIView()
        line.backgroundColor = .appColor(.cl_E9E8E7)
        borderedRows.addSubview(line)
        line.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(1)
        }

        separator.snp.makeConstraints { $0.height.equalTo(1) }
        mainStackView.addArrangedSubview(amountBlock)
        mainStackView.addArrangedSubview(separator)
        mainStackView.addArrangedSubview(borderedRows)
        mainStackView.addArrangedSubview(noteView)
        mainStackView.addArrangedSubview(referralView)
        mainScrollView.addSubview(mainStackView)
        view.addSubview(mainScrollView)
        view.addSubview(bottomButton)

        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(bottomButton.snp.top)
        }
        mainStackView.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
        bottomButton.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
        }
    }

    func bindViewModel() {
        let input = CCTGConfirmViewModel.Input(
            referralCode: referralView.code.asDriver(onErrorJustReturn: ""),
            backAction: headerView.backButton.rx.tap.asDriver(),
            dismissAction: headerView.xButton.rx.tap.asDriver(),
            continueAction: bottomButton.firstButtonView.rx.tapped.asDriver()
        )
        let output = viewModel.transform(input: input)

        output.content
            .drive(onNext: { [weak self] content in
                self?.apply(content)
            })
            .disposed(by: disposeBag)

        output.referrerName
            .drive(onNext: { [weak self] name in
                self?.referralView.setReferrerName(name)
            })
            .disposed(by: disposeBag)

        output.void.drive().disposed(by: disposeBag)
    }

    func apply(_ content: CCTGConfirmContent) {
        amountValueLabel.attributedText = Self.amountText(content.amountText)
        amountWordsLabel.text = content.amountInWords
        productRow.config(title: "Sản phẩm", value: content.productName)
        holdingRow.config(title: "Thời hạn nắm giữ", value: content.holdingPeriodText)
        yieldRow.config(title: "Lợi suất", value: content.yieldText)
        purchaseDateRow.config(title: "Ngày mua", value: content.purchaseDateText)
        maturityDateRow.config(title: "Ngày đến hạn", value: content.maturityDateText)
        accountRow.config(title: "Tài khoản trích tiền", value: content.accountNumber)
        profitRow.config(
            title: NSAttributedString(string: "Lợi nhuận dự kiến", attributes: CCTGInfoStyle.title),
            value: CCTGInfoStyle.amount(content.expectedProfitText, amountColor: UIColor(hex: "#21C22D"))
        )
        totalRow.config(
            title: NSAttributedString(string: "Tổng tiền nhận về dự kiến", attributes: CCTGInfoStyle.title),
            value: CCTGInfoStyle.amount(content.totalReceiveText, amountColor: .appColor(.cl_201D0F))
        )
        noteView.configure(with: content.note, italic: true)
    }

    static func amountText(_ amount: String) -> NSAttributedString {
        let text = NSMutableAttributedString(
            string: amount,
            attributes: [
                .font: UIFont.sfProDisplaySemibold(24),
                .foregroundColor: UIColor.appColor(.cl_201D0F)
            ]
        )
        text.append(NSAttributedString(
            string: " VND",
            attributes: [
                .font: UIFont.sfProDisplayRegular(16),
                .foregroundColor: UIColor(hex: "#8A8881")
            ]
        ))
        return text
    }
}

private final class CCTGReferralInputView: UIView, UITextFieldDelegate {
    private let codeRelay = BehaviorRelay<String>(value: "")
    var code: Observable<String> { codeRelay.asObservable() }

    private let titleLabel: UILabel = {
        let label = UILabel()
        let text = NSMutableAttributedString(
            string: "Mã giới thiệu ",
            attributes: [
                .font: UIFont.sfProDisplayMedium(14),
                .foregroundColor: UIColor.appColor(.cl_605E54)
            ]
        )
        text.append(NSAttributedString(
            string: "(Không bắt buộc)",
            attributes: [
                .font: UIFont.italicSystemFont(ofSize: 14),
                .foregroundColor: UIColor.appColor(.cl_605E54)
            ]
        ))
        label.attributedText = text
        return label
    }()

    private let textField: UITextField = {
        let field = UITextField()
        field.font = .sfProDisplayMedium(16)
        field.textColor = .appColor(.cl_201D0F)
        field.clearButtonMode = .always
        field.keyboardType = .numberPad
        return field
    }()

    private let underline: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        label.isHidden = true
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        let stack = UIStackView(arrangedSubviews: [titleLabel, textField, underline, nameLabel])
        stack.axis = .vertical
        stack.spacing = 4
        addSubview(stack)
        stack.snp.makeConstraints { $0.edges.equalToSuperview() }
        underline.snp.makeConstraints { $0.height.equalTo(1) }
        textField.delegate = self
        textField.addTarget(self, action: #selector(editingChanged), for: .editingChanged)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setReferrerName(_ name: String?) {
        nameLabel.text = name
        nameLabel.isHidden = name?.isEmpty != false
    }

    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        codeRelay.accept("")
        return true
    }

    @objc func editingChanged() {
        codeRelay.accept(textField.text ?? "")
    }
}
