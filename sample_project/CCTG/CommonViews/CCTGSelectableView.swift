//
//  CCTGSelectableView.swift
//  SHB SAHA
//
//  Created by sp7 on 11/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation
import UIKit
import RxSwift
import RxCocoa

class CCTGSelectableView: UIView {
    
    private let mainVStack: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.distribution = .fill
        stv.alignment = .fill
        stv.spacing = 4
        return stv
    }()
    
    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .sfProDisplayMedium(14)
        lbl.textColor = .appColor(.cl_605E54)
        return lbl
    }()
    
    private let accountHStack: UIStackView = {
        let stv = UIStackView()
        stv.axis = .horizontal
        stv.distribution = .fill
        stv.alignment = .center
        stv.spacing = 4
        return stv
    }()
    
    private let accountVStack: UIStackView = {
       let stv = UIStackView()
        stv.axis = .vertical
        stv.distribution = .fill
        stv.alignment = .fill
        stv.spacing = 4
        return stv
    }()
    
    private let accountSelectedLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .sfProDisplayRegular(14)
        lbl.textColor = .appColor(.cl_605E54)
        return lbl
    }()
    
    private let moneyLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .sfProDisplayMedium(14)
        lbl.textColor = .appColor(.cl_605E54)
        return lbl
    }()
    
    private let selectableImg: UIImageView = {
        let imgv = UIImageView()
        imgv.image = R.image.ic_arrow_down_gray()
        return imgv
    }()
    
    private let sperateLine: UIView = {
        let view = UIView()
        view.backgroundColor = .appColor(.cl_E9E8E7)
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("Failed to initialize")
    }
    
    private func setupView() {
        
        accountSelectedLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        moneyLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        
        accountVStack.addArrangedSubview(accountSelectedLabel)
        accountVStack.addArrangedSubview(moneyLabel)
        
        accountHStack.addArrangedSubview(accountVStack)
        accountHStack.addArrangedSubview(selectableImg)
        selectableImg.setContentHuggingPriority(.required, for: .horizontal)
        selectableImg.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        mainVStack.addArrangedSubview(titleLabel)
        mainVStack.addArrangedSubview(accountHStack)
        mainVStack.setCustomSpacing(4.5, after: accountHStack)
        mainVStack.addArrangedSubview(sperateLine)
        
        addSubview(mainVStack)
    }
    
    private func setupConstraints() {
        
        mainVStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        selectableImg.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
        
        sperateLine.snp.makeConstraints { make in
            make.height.equalTo(1)
        }
    }
}

extension CCTGSelectableView {
    func configure(with type: TypeOfCCTGSelectableView,
                   title: String,
                   accountSelectedString: String = "",
                   moneyString: String = "",
                   kindOfProduct: String = "") {
        
        titleLabel.text = title
        
        switch type {
        case .oneDesc:
            accountVStack.removeArrangedSubview(accountSelectedLabel)
            accountSelectedLabel.removeFromSuperview()
            moneyLabel.text = kindOfProduct
        case .twoDesc:
            accountSelectedLabel.text = accountSelectedString
            moneyLabel.text = moneyString
        }
    }
}

enum TypeOfCCTGSelectableView {
    case oneDesc, twoDesc
}
