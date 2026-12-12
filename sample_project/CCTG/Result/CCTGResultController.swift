//
//  CCTGResultController.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class CCTGResultController: BaseViewController {
    private let viewModel: CCTGResultViewModel
    private let gradientLayer = CAGradientLayer()
    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "Toast_Close_White"), for: .normal)
        return button
    }()
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()
    private let logoView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "logo_Shb"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private let successIcon: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "ic_saha_success"))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = UIColor(hex: "#21C22D")
        label.numberOfLines = 0
        return label
    }()
    private let divider: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()
    private let amountRow = CCTGInfoView()
    private let holdingRow = CCTGInfoView()
    private let profitRow = CCTGInfoView()
    private let totalRow = CCTGInfoView()
    private let noteContainer: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        return view
    }()
    private let noteView = MCCTGNoteView()
    private let detailButton = UIButton(type: .custom)
    private let finishButton = UIButton(type: .custom)

    init(viewModel: CCTGResultViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        bindViewModel()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}

private extension CCTGResultController {
    func setupViews() {
        navigationController?.setNavigationBarHidden(true, animated: false)
        gradientLayer.colors = [
            UIColor(hex: "#FF7921").cgColor,
            UIColor(hex: "#FFD7B0").cgColor,
            UIColor(hex: "#FFF6EE").cgColor
        ]
        gradientLayer.locations = [0, 0.45, 1]
        view.layer.insertSublayer(gradientLayer, at: 0)

        let statusRow = UIStackView(arrangedSubviews: [successIcon, statusLabel])
        statusRow.axis = .horizontal
        statusRow.spacing = 8
        statusRow.alignment = .center
        let rows = UIStackView(arrangedSubviews: [amountRow, holdingRow, profitRow, totalRow])
        rows.axis = .vertical
        rows.spacing = 16
        let cardStack = UIStackView(arrangedSubviews: [logoView, statusRow, divider, rows])
        cardStack.axis = .vertical
        cardStack.spacing = 16
        cardStack.isLayoutMarginsRelativeArrangement = true
        cardStack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        cardView.addSubview(cardStack)

        style(detailButton, title: "Xem chi tiết", filled: false)
        style(finishButton, title: "Hoàn thành", filled: true)
        let buttons = UIStackView(arrangedSubviews: [detailButton, finishButton])
        buttons.axis = .horizontal
        buttons.spacing = 12
        buttons.distribution = .fillEqually

        noteContainer.addSubview(noteView)
        view.addSubview(closeButton)
        view.addSubview(cardView)
        view.addSubview(noteContainer)
        view.addSubview(buttons)

        closeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.trailing.equalToSuperview().inset(16)
            make.size.equalTo(24)
        }
        cardView.snp.makeConstraints { make in
            make.top.equalTo(closeButton.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        cardStack.snp.makeConstraints { $0.edges.equalToSuperview() }
        logoView.snp.makeConstraints { make in
            make.height.equalTo(24)
        }
        logoView.contentMode = .left
        successIcon.snp.makeConstraints { $0.size.equalTo(40) }
        divider.snp.makeConstraints { $0.height.equalTo(1) }
        noteContainer.snp.makeConstraints { make in
            make.top.equalTo(cardView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
        noteView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(12)
        }
        buttons.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            make.height.equalTo(48)
        }
    }

    func style(_ button: UIButton, title: String, filled: Bool) {
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = .sfProDisplaySemibold(18)
        button.layer.cornerRadius = 8
        button.layer.borderWidth = filled ? 0 : 1
        button.layer.borderColor = UIColor.appColor(.cl_FF7921).cgColor
        button.backgroundColor = filled ? .appColor(.cl_FF7921) : .white
        button.setTitleColor(filled ? .white : .appColor(.cl_FF7921), for: .normal)
    }

    func bindViewModel() {
        let input = CCTGResultViewModel.Input(
            closeAction: closeButton.rx.tap.asDriver(),
            detailAction: detailButton.rx.tap.asDriver(),
            finishAction: finishButton.rx.tap.asDriver()
        )
        let output = viewModel.transform(input: input)
        output.receipt.drive(onNext: { [weak self] receipt in
            self?.apply(receipt)
        }).disposed(by: disposeBag)
        output.void.drive().disposed(by: disposeBag)
    }

    func apply(_ receipt: CCTGPurchaseReceipt) {
        statusLabel.text = receipt.statusTitle
        amountRow.config(title: "Số tiền mua", value: "\(receipt.amountText) VND")
        holdingRow.config(title: "Thời hạn nắm giữ", value: receipt.holdingPeriodText)
        profitRow.config(
            title: NSAttributedString(string: "Lợi nhuận dự kiến", attributes: CCTGInfoStyle.title),
            value: CCTGInfoStyle.amount(receipt.expectedProfitText, amountColor: UIColor(hex: "#21C22D"))
        )
        totalRow.config(
            title: NSAttributedString(string: "Tổng tiền nhận về dự kiến", attributes: CCTGInfoStyle.title),
            value: CCTGInfoStyle.amount(receipt.totalReceiveText, amountColor: .appColor(.cl_201D0F))
        )
        noteView.configure(with: receipt.note)
    }
}