//
//  CCTGSelectablePopup.swift
//  SHB SAHA
//
//  Created by sp7 on 16/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa
import PanModal

final class CCTGSelectablePopup: BottomSheet {
    
    private let headerView = CCTGHeaderView()
    
    private let mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()
    
    private let mainStackView: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 16
        return sv
    }()
    
    private let sperateView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()
    
    private lazy var contentView: CCTGSelecteableTableView = {
        let tbv = CCTGSelecteableTableView()
        tbv.type = self.type
        return tbv
    }()
    
    private let disposeBag = DisposeBag()
    
    override var longFormHeight: PanModalHeight {
        .contentHeightIgnoringSafeArea(resolvedSheetHeight())
    }
    
    /// Stay at the measured height. BottomSheet leaves this false, so a drag snaps back to the short form.
    override var anchorModalToLongForm: Bool {
        true
    }
    
    private var reportedHeight: CGFloat = 0
    
    private let titlePopup: String
    
    private let type: CCTGSelecteableTableViewType
    
    init(with title: String, type: CCTGSelecteableTableViewType) {
        self.titlePopup = title
        self.type = type
        super.init(nibName: nil, bundle: nil)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        bindActions()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updatePanModalHeightIfNeeded()
    }
}

// MARK: SetupUI
private extension CCTGSelectablePopup {
    private func setupViews() {
        view.backgroundColor = .white
        
        self.navigationController?.navigationBar.isHidden = true
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        headerView.config(isHiddenBackBtn: true,
                          title: titlePopup)
        headerView.handleXButton().do(onNext: {
            self.dismiss(animated: true)
        }).drive().disposed(by: disposeBag)
        
        contentView.bindData()
        
        mainStackView.addArrangedSubview(sperateView)
        mainStackView.addArrangedSubview(contentView)
        mainScrollView.addSubview(mainStackView)
        
        view.addSubview(headerView)
        view.addSubview(mainScrollView)
    }
    
    private func setupConstraints() {
        headerView.snp.makeConstraints {
            $0.top.equalTo(view.safeAreaLayoutGuide)
            $0.leading.trailing.equalTo(view.safeAreaLayoutGuide)
        }
        
        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(4)
            make.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide)
        }
        
        mainStackView.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
        
        sperateView.snp.makeConstraints { make in
            make.height.equalTo(1)
        }
    }
    
    /// Sheet height is the UI height, capped at two thirds of the screen.
    /// Safe area is included so the last cell is not hidden behind the home indicator.
    private func resolvedSheetHeight() -> CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        let maxHeight = screenHeight * 2 / 3
        let width = view.bounds.width > 0 ? view.bounds.width : UIScreen.main.bounds.width
        let contentHeight = measuredContentHeight(for: width) + bottomLayoutOffset
        return min(ceil(contentHeight), floor(maxHeight))
    }
    
    private func measuredContentHeight(for width: CGFloat) -> CGFloat {
        let headerHeight = headerView.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        let tableHeight = contentView.contentHeight(for: width)
        let separatorHeight: CGFloat = 1
        let stackSpacing: CGFloat = 16
        let headerGap: CGFloat = 4
        return headerHeight + headerGap + separatorHeight + stackSpacing + tableHeight
    }
    
    private func updatePanModalHeightIfNeeded() {
        let height = resolvedSheetHeight()
        guard abs(height - reportedHeight) > 1 else { return }
        reportedHeight = height
        panModalSetNeedsLayoutUpdate()
    }
}
// MARK: SetupActions
private extension CCTGSelectablePopup {
    private func bindActions() {
        
    }
}
