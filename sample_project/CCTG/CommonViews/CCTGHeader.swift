//
//  CCTGHeader.swift
//  SHB SAHA
//
//  Created by sp7 on 29/10/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa
import SnapKit

class CCTGHeaderView: UIView {
    
    private var mainStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 2
        stv.distribution = .fill
        return stv
    }()
    
    private let topContainerView = UIView()
    
    let backButton: UIButton = {
        let btn = UIButton()
        btn.setImage( UIImage(named: "transfer-home-back"), for: .normal)
        return btn
    }()
    
    let xButton: UIButton = {
        let btn = UIButton()
        btn.setImage(R.image.transferHomeClose(), for: .normal)
        return btn
    }()
    
    private let bottomContainerView = UIView()
    
    private let titleLabel: UILabel = {
        let title = UILabel()
        title.font = .sfProDisplaySemibold(24)
        title.textColor = .appColor(.cl_201D0F)
        title.numberOfLines = 1
        return title
    }()
    
    private var disposedBag: DisposeBag = DisposeBag()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

extension CCTGHeaderView {
    private func setupView() {
        
        backgroundColor = .clear
        
        topContainerView.addSubview(backButton)
        topContainerView.addSubview(xButton)
        bottomContainerView.addSubview(titleLabel)
        
        mainStackView.addArrangedSubview(topContainerView)
        mainStackView.addArrangedSubview(bottomContainerView)
        
        addSubview(mainStackView)
        
        mainStackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        backButton.snp.makeConstraints {
            $0.height.width.equalTo(24)
            $0.top.bottom.equalToSuperview().inset(12)
            $0.leading.equalToSuperview().inset(16)
        }
        
        xButton.snp.makeConstraints {
            $0.height.width.equalTo(24)
            $0.top.bottom.equalToSuperview().inset(12)
            $0.trailing.equalToSuperview().inset(16)
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
        }
    }
    
    func config(
        isHiddenBackBtn: Bool = false,
        isHiddenXBtn: Bool = false,
        title: String?
    ) {
        backButton.isHidden = isHiddenBackBtn
        xButton.isHidden = isHiddenXBtn
        guard let title else { return }
        titleLabel.text = title
    }
    
    func handleXButton() -> Driver<Void> {
        xButton.rx.tap.asDriver()
    }
}

extension BaseViewController {
    func setupCCTGHeader(
        _ headerView: CCTGHeaderView,
        isHiddenBackBtn: Bool = false,
        isHiddenXBtn: Bool = false,
        title: String?) {
            
            setupNavigationBar(type: .None)
            
            view.addSubview(headerView)
            
            headerView.config(
                isHiddenBackBtn: isHiddenBackBtn,
                isHiddenXBtn: isHiddenXBtn,
                title: title)
            
            headerView.snp.makeConstraints {
                $0.top.equalTo(view.safeAreaLayoutGuide)
                $0.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            }
        }
}
