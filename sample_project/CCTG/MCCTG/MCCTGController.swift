import UIKit
import RxCocoa
import RxSwift

final class MCCTGController: BaseViewController {
    
    private let headerView = CCTGHeaderView()
    
    private let mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    private let mainStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 16
        stackView.distribution = .fill
        stackView.alignment = .fill
        return stackView
    }()
    
    private let accountSelectedView = CCTGSelectableView()
    
    private let kindOfProductSelectedView = CCTGSelectableView()
    
    private let noteView = MCCTGNoteView()
    
    private let amountContainer = UIView()

    private lazy var amountInputView: CCTGTransferInputMoneyView = {
        let inputView = CCTGTransferInputMoneyView()
        inputView.setInputLabel(text: "Số tiền mua")
        inputView.isEnableSuggestToolbar = true
        let step = Int64(viewModel.session.stepAmount)
        inputView.setStepAmountForSuggestion(step > 0 ? step : 1_000_000)
        inputView.setWithdrawAllAmount(Int64(viewModel.session.balance))
        return inputView
    }()

    private let amountHintLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        return label
    }()
    
    private let holdingDateView = MCCTGHoldingDateView()
    
    private let btmVStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.distribution = .fill
        stv.alignment = .fill
        stv.spacing = 0
        return stv
    }()
    
    private let profitContainer: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 0, right: 16)
        stack.isHidden = true
        return stack
    }()

    private let profitYearPercentView = CCTGInfoView()
    
    private let profitToVNDView = CCTGInfoView()
    
    private let bottomButton = CCTGCustomButton()
    
    private let holdingDateSelectedRelay = PublishRelay<Date>()
    
    private let viewModel: MCCTGViewModel
    private let navigator: MCCTGNavigator

    init(viewModel: MCCTGViewModel, navigator: MCCTGNavigator) {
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
        setupConstraints()
        bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setNeedsStatusBarAppearanceUpdate()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }
    
}

private extension MCCTGController {
    private func setupView() {
        view.backgroundColor = .white
        setupCCTGHeader(headerView,
                        title: "Mua tiền gửi Sinh Lộc")
        
        bottomButton.preSetup(isTwoButton: false,
                              titleFirstButton: "Tiếp tục",
                              shouldHaveShadow: false)
        bottomButton.configure(with: .inactive)
        
        accountSelectedView.configure(with: .twoDesc,
                                      title: "Tài khoản trích tiền",
                                      accountSelectedString: "0939632772 - Tài khoản thanh toán",
                                      moneyString: "500,000,000 VND")
        
        kindOfProductSelectedView.configure(with: .oneDesc,
                                            title: "Loại sản phẩm",
                                            kindOfProduct: "Tiền gửi Sinh Lộc Cố Định")
        
        noteView.configure(with: "Quý khách có thể chuyển đổi chọn sản phẩm Tiền gửi Sinh Lộc Linh Hoạt trường hợp muốn rút vốn trước hạn.")
        
        accountSelectedView.addTapGesture {
            print("====== Account Selectable Tapped")
            self.navigationController?.presentPanModal(CCTGSelectablePopup(with: "Chọn tài khoản", type: .accounts))
        }
        
        kindOfProductSelectedView.addTapGesture {
            self.navigationController?.presentPanModal(CCTGSelectablePopup(with: "Chọn sản phẩm", type: .products))
        }
        
        profitContainer.addArrangedSubview(profitYearPercentView)
        profitContainer.addArrangedSubview(profitToVNDView)
        
        btmVStackView.addArrangedSubview(profitContainer)
        btmVStackView.addArrangedSubview(bottomButton)
        btmVStackView.backgroundColor = .white
        btmVStackView.layer.cornerRadius = 16
        btmVStackView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        btmVStackView.layer.shadowColor = UIColor.black.cgColor
        btmVStackView.layer.shadowOpacity = 0.16
        btmVStackView.layer.shadowOffset = CGSize(width: 0, height: -2)
        btmVStackView.layer.shadowRadius = 8
        
        amountContainer.addSubview(amountInputView)
        amountContainer.addSubview(amountHintLabel)

        mainStackView.addArrangedSubview(accountSelectedView)
        mainStackView.addArrangedSubview(kindOfProductSelectedView)
        mainStackView.addArrangedSubview(noteView)
        mainStackView.addArrangedSubview(amountContainer)
        mainStackView.addArrangedSubview(holdingDateView)
        mainScrollView.addSubview(mainStackView)
        
        view.addSubview(mainScrollView)
        view.addSubview(btmVStackView)
    }
    
    private func setupConstraints() {
        
        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(btmVStackView.snp.top)
        }
        
        mainStackView.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
        
        btmVStackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview()
        }

        amountInputView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
        }

        amountHintLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(amountInputView.snp.bottom).offset(4)
            make.bottom.equalToSuperview()
            make.height.equalTo(20)
        }
    }
}

private extension MCCTGController {
    func bindViewModel() {
        let input = MCCTGViewModel.Input(viewDidload: Driver.just(()),
                                         backAction: headerView.backButton.rx.tap.asDriver(),
                                         dismissAction: headerView.xButton.rx.tap.asDriver(),
                                         amountText: amountInputView.amount.asDriver(onErrorJustReturn: ""),
                                         continueAction: bottomButton.firstButtonView.rx.tapped.asDriver(),
                                         holdingDateTap: holdingDateView.rx.tap().asDriver(onErrorJustReturn: ()),
                                         holdingDateSelected: holdingDateSelectedRelay.asDriver(onErrorDriveWith: .empty()))
        
        let output = viewModel.transform(input: input)
        
        output.holdingDateText
            .drive(holdingDateView.rx.dateText)
            .disposed(by: disposeBag)
        
        output.holdingPeriodText
            .drive(holdingDateView.rx.holdingPeriodText)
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
        
        output.amountState
            .drive(onNext: { [weak self] state in
                guard let self else { return }
                self.amountHintLabel.text = state.hint
                if state.isError {
                    self.amountInputView.statusPublishSubject.onNext(.Error(""))
                    self.amountHintLabel.textColor = .appColor(.cl_F02D62)
                } else {
                    self.amountInputView.statusPublishSubject.onNext(.InActive)
                    self.amountHintLabel.textColor = .appColor(.cl_605E54)
                }
            })
            .disposed(by: disposeBag)

        output.yieldPreview
            .drive(onNext: { [weak self] preview in
                guard let self else { return }
                self.profitContainer.isHidden = !preview.isVisible
                guard preview.isVisible else { return }
                self.profitYearPercentView.config(title: "Lợi suất", value: preview.yieldText)
                self.profitToVNDView.config(
                    title: NSAttributedString(string: "Lợi nhuận dự kiến", attributes: CCTGInfoStyle.title),
                    value: CCTGInfoStyle.amount(preview.profitAmountText, amountColor: UIColor(hex: "#00B30E"))
                )
            })
            .disposed(by: disposeBag)

        output.canContinue
            .drive(onNext: { [weak self] isEnabled in
                self?.bottomButton.configure(with: isEnabled ? .active : .inactive)
            })
            .disposed(by: disposeBag)
        
        output.void.drive().disposed(by: disposeBag)
    }
}
