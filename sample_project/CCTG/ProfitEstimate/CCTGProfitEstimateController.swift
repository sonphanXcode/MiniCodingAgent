//
//  CCTGProfitEstimateController.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class CCTGProfitEstimateController: BaseViewController {

    private let headerView = CCTGCenteredHeaderView(title: "Bảng tính lợi nhuận Tiền gửi Sinh Lộc")
    private let mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .never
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

    private let chartView = CCTGProfitChartView()
    private let noteView = CCTGProfitNoteView()
    private let profitTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayMedium(14)
        label.textColor = .appColor(.cl_605E54)
        label.text = "Lợi nhuận dự kiến"
        return label
    }()
    private let profitValueLabel = UILabel()
    private let amountInputView = CCTGInitialAmountInputView()
    private let holdingDateView = MCCTGHoldingDateView()
    private let learnMoreButton = CCTGProfitActionButton(style: .secondary, title: "Tìm hiểu thêm")
    private let buyButton = CCTGProfitActionButton(style: .primary, title: "Mua ngay")
    private let holdingDateSelectedRelay = PublishRelay<Date>()

    private let viewModel: CCTGProfitEstimateViewModel
    private let navigator: CCTGProfitEstimateNavigator

    init(viewModel: CCTGProfitEstimateViewModel, navigator: CCTGProfitEstimateNavigator) {
        self.viewModel = viewModel
        self.navigator = navigator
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

private extension CCTGProfitEstimateController {
    func setupView() {
        view.backgroundColor = .white
        setupNavigationBar(type: .None)
        noteView.configure(
            text: "Lợi suất hiển thị chỉ mang tính minh họa và có thể thay đổi theo số tiền mua, thời gian nắm giữ thực tế và mức lãi suất áp dụng tại từng thời điểm."
        )
        amountInputView.setAmount(viewModelInitialAmount)

        let profitBlock = UIStackView(arrangedSubviews: [profitTitleLabel, profitValueLabel])
        profitBlock.axis = .vertical
        profitBlock.spacing = 4

        mainStackView.addArrangedSubview(chartView)
        mainStackView.addArrangedSubview(noteView)
        mainStackView.addArrangedSubview(profitBlock)
        mainStackView.addArrangedSubview(amountInputView)
        mainStackView.addArrangedSubview(holdingDateView)
        mainScrollView.addSubview(mainStackView)

        let buttonRow = UIStackView(arrangedSubviews: [learnMoreButton, buyButton])
        buttonRow.axis = .horizontal
        buttonRow.spacing = 12
        buttonRow.distribution = .fillEqually
        let bottomBar = UIView()
        bottomBar.backgroundColor = .white
        bottomBar.addSubview(buttonRow)

        view.addSubview(headerView)
        view.addSubview(mainScrollView)
        view.addSubview(bottomBar)

        headerView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }
        bottomBar.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
        }
        buttonRow.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            make.height.equalTo(48)
        }
        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(bottomBar.snp.top)
        }
        mainStackView.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
    }

    var viewModelInitialAmount: String { "100000000" }

    func bindViewModel() {
        let input = CCTGProfitEstimateViewModel.Input(
            amountDigits: amountInputView.amount.asDriver(onErrorJustReturn: ""),
            dateTap: holdingDateView.rx.tap().asDriver(onErrorJustReturn: ()),
            maturityDateSelected: holdingDateSelectedRelay.asDriver(onErrorDriveWith: .empty()),
            backAction: headerView.backButton.rx.tap.asDriver(),
            learnMoreAction: learnMoreButton.rx.tap.asDriver(),
            buyAction: buyButton.rx.tap.asDriver()
        )
        let output = viewModel.transform(input: input)

        output.result
            .drive(onNext: { [weak self] result in
                self?.chartView.apply(result.chart)
                self?.profitValueLabel.attributedText = Self.profitText(result.expectedProfitText)
                self?.amountInputView.setHint(result.amountHint, isError: result.isAmountError)
                self?.holdingDateView.setDateText(result.dateText.0, isPlaceholder: result.dateText.1)
            })
            .disposed(by: disposeBag)

        output.presentCalendar
            .drive(onNext: { [weak self] config in
                guard let self else { return }
                self.view.endEditing(true)
                self.navigator.presentCalendar(config: config) { date in
                    self.holdingDateSelectedRelay.accept(date)
                }
            })
            .disposed(by: disposeBag)

        output.void.drive().disposed(by: disposeBag)
    }

    static func profitText(_ amount: String) -> NSAttributedString {
        let text = NSMutableAttributedString(
            string: amount,
            attributes: [
                .font: UIFont.sfProDisplaySemibold(24),
                .foregroundColor: UIColor(hex: "#00B30E")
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

private final class CCTGCenteredHeaderView: UIView {
    let backButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(named: "transfer-home-back")?.withRenderingMode(.alwaysOriginal), for: .normal)
        return button
    }()

    init(title: String) {
        super.init(frame: .zero)
        backgroundColor = .white
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .sfProDisplaySemibold(16)
        titleLabel.textColor = .appColor(.cl_201D0F)
        titleLabel.textAlignment = .center
        let separator = UIView()
        separator.backgroundColor = .appColor(.cl_E9E8E7)
        addSubview(backButton)
        addSubview(titleLabel)
        addSubview(separator)
        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.size.equalTo(24)
        }
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(backButton.snp.trailing).offset(8)
            make.trailing.equalToSuperview().inset(48)
        }
        separator.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(1)
        }
        snp.makeConstraints { $0.height.equalTo(48) }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class CCTGProfitNoteView: UIView {
    private let label: UILabel = {
        let label = UILabel()
        label.font = UIFont.italicSystemFont(ofSize: 13)
        label.textColor = .appColor(.cl_605E54)
        label.numberOfLines = 0
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(hex: "#FFF7F3")
        layer.cornerRadius = 16
        let icon = UIImageView(image: R.image.informationBlueInput())
        icon.contentMode = .scaleAspectFit
        let row = UIStackView(arrangedSubviews: [icon, label])
        row.axis = .horizontal
        row.alignment = .top
        row.spacing = 8
        addSubview(row)
        icon.snp.makeConstraints { $0.size.equalTo(24) }
        row.snp.makeConstraints { $0.edges.equalToSuperview().inset(16) }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(text: String) {
        label.text = text
    }
}

private final class CCTGProfitActionButton: UIButton {
    enum Style { case primary, secondary }

    init(style: Style, title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        titleLabel?.font = .sfProDisplaySemibold(18)
        layer.cornerRadius = 8
        switch style {
        case .primary:
            backgroundColor = .appColor(.cl_FF7921)
            setTitleColor(.white, for: .normal)
        case .secondary:
            backgroundColor = .white
            setTitleColor(.appColor(.cl_FF7921), for: .normal)
            layer.borderWidth = 1
            layer.borderColor = UIColor.appColor(.cl_FF7921).cgColor
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
