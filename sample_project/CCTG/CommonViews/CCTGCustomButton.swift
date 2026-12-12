//
//  CCTGCustomButton.swift
//  SHB SAHA
//
//  Created by sp7 on 10/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

enum CCTGTypeBottomBtn {
    case active, inactive
}

class CCTGButtonView: UIView {
    
    private let titleLabel = UILabel()
    
    var action: (() -> Void)? = nil
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }
    
    required init(coder: NSCoder) {
        fatalError("Failed to initialize")
    }
    
    private func setupViews() {
        
        self.layer.cornerRadius = 10
        
        self.addTapGesture {
            self.action?()
        }
        
        addSubview(titleLabel)
        
    }
    
    private func setupConstraints() {
        titleLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(12)
        }
        
        titleLabel.textAlignment = .center
    }
    
    func preSetup(with title: String) {
        titleLabel.text = title
        titleLabel.font = .sfProDisplaySemibold(18)
        backgroundColor = .appColor(.cl_D2D2CF)
        titleLabel.textColor = UIColor.init(hex: "#FFFFFF")
    }
    
    func config(with type: CCTGTypeBottomBtn) {
        switch type {
        case .active:
            backgroundColor = .appColor(.cl_FF7921)
            self.isUserInteractionEnabled = true
        case .inactive:
            backgroundColor = .appColor(.cl_D2D2CF)
            self.isUserInteractionEnabled = false
        }
    }
}

extension Reactive where Base: CCTGButtonView {
    var tapped: ControlEvent<Void> {
        let source = Observable<Void>.create { observer in
            base.action = {
                observer.onNext(())
            }
            return Disposables.create {
                base.action = nil
            }
        }
        return ControlEvent(events: source)
    }
}

class CCTGCustomButton: UIView {
    
    private let hStackView: UIStackView = {
        let stv = UIStackView()
        stv.spacing = 12
        stv.axis = .horizontal
        stv.distribution = .fillEqually
        stv.alignment = .fill
        return stv
    }()
    
    let firstButtonView = CCTGButtonView()
    private let secondButtonView = CCTGButtonView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("Failed to initialize")
    }
    
    private func setupView() {
        
        backgroundColor = .white
        
        hStackView.addArrangedSubview(firstButtonView)
        
        addSubview(hStackView)
    }
    
    private func setupConstraints() {
        hStackView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(12)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().inset(40)
            make.height.equalTo(48)
        }
    }
    
    func preSetup(isTwoButton: Bool,
                  titleFirstButton: String,
                  titleSecondButton: String = "",
                  shouldHaveShadow: Bool = true) {
        if isTwoButton {
            hStackView.addArrangedSubview(secondButtonView)
            secondButtonView.preSetup(with: titleSecondButton)
        }
        
        if shouldHaveShadow {
            applyShadowStyle()
        }
        
        firstButtonView.preSetup(with: titleFirstButton)
    }
    
    func configure(with type: CCTGTypeBottomBtn) {
        firstButtonView.config(with: type)
    }
    
    private func applyShadowStyle() {
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: -4)
        layer.shadowRadius = 6
    }
}
