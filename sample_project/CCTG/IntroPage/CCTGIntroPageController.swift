import UIKit
import RxCocoa
import RxSwift

final class CCTGIntroPageController: BaseViewController {
    
    private let headerView = CCTGHeaderView()
    
    private var mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.alwaysBounceVertical = true
        return scrollView
    }()
    
    private let mainStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 12
        stv.distribution = .fill
        
        return stv
    }()
    
    private let productIntroView = CCTGProductIntroView()
    private let productIntroduceListView = CCTGProductIntroduceListView()
    private let tradingHoursView = CCTGTradingHoursView()
    private let profitPreviewTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        label.numberOfLines = 0
        label.text = "Cùng tính thử tiền lãi nhận được với số tiền mua là 100,000,000 VND"
        return label
    }()
    private let profitChartView = CCTGProfitChartView()
    private let profitPreviewNoteView = MCCTGNoteView()
    private let profitPreviewStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        return stack
    }()
    private let profitChartTapRelay = PublishRelay<Void>()
    private let faqView = CCTGFAQView()
    
    private let bottomButton = CCTGCustomButton()
    
    private let btnIsActive: Bool = false
    
    private let viewModel: CCTGIntroPageViewModel
    
    init(viewModel: CCTGIntroPageViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
        setupConstrains()
        bindViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
//        setNeedsStatusBarAppearanceUpdate()
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    @objc func openProfitEstimate() {
        profitChartTapRelay.accept(())
    }
}

private extension CCTGIntroPageController {
    private func setupView() {
        
        view.backgroundColor = .white
        
        setupCCTGHeader(headerView,
                        isHiddenXBtn: false,
                        title: "Chứng chỉ tiền gửi")
        
        productIntroduceListView.contentInsets = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        bottomButton.preSetup(isTwoButton: false,
                              titleFirstButton: "Mua Ngay",
                              shouldHaveShadow: false)
        bottomButton.configure(with: .active)

        mainStackView.addArrangedSubview(productIntroView)
        mainStackView.addArrangedSubview(productIntroduceListView)
        mainStackView.setCustomSpacing(20, after: productIntroView)
        mainStackView.addArrangedSubview(tradingHoursView)
        tradingHoursView.config()
        profitPreviewNoteView.configure(
            with: "Lãi suất áp dụng theo biểu lãi suất của Tiền gửi Sinh Lộc Cố Định tại thời điểm mua."
        )
        profitPreviewStack.addArrangedSubview(profitPreviewTitleLabel)
        profitPreviewStack.addArrangedSubview(profitChartView)
        profitPreviewStack.addArrangedSubview(profitPreviewNoteView)
        let chartTap = UITapGestureRecognizer(target: self, action: #selector(openProfitEstimate))
        profitChartView.addGestureRecognizer(chartTap)
        mainStackView.addArrangedSubview(profitPreviewStack)
        mainStackView.addArrangedSubview(faqView)
        mainStackView.setCustomSpacing(24, after: tradingHoursView)
        
        mainScrollView.addSubview(mainStackView)
        
        view.addSubview(mainScrollView)
        view.addSubview(bottomButton)
        
    }
    
    private func setupConstrains() {
        
        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(2)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            make.bottom.equalTo(bottomButton.snp.top).offset(4)
        }
        
        mainStackView.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
        
        bottomButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(20)
        }
    }
}

private extension CCTGIntroPageController {
    func bindViewModel() {
        let input = CCTGIntroPageViewModel.Input(
            viewDidload: Driver.just(()),
            headerBackAction: headerView.backButton.rx.tap.asDriver(),
            nextAction: bottomButton.firstButtonView.rx.tapped.asDriver(),
            profitChartTap: profitChartTapRelay.asDriver(onErrorDriveWith: .empty())
        )
        
        let output = viewModel.transform(input: input)
        
        output.productIntroduceItem
            .drive(productIntroduceListView.rx.productIntroItems)
            .disposed(by: disposeBag)

        output.faqItems
            .drive(faqView.rx.faqItems)
            .disposed(by: disposeBag)

        output.profitChart
            .drive(onNext: { [weak self] model in
                self?.profitChartView.apply(model)
            })
            .disposed(by: disposeBag)
        
        output.void.drive().disposed(by: disposeBag)
    }
}
