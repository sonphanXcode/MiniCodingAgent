//
//  CCTGProductIntroView.swift
//  SHB SAHA
//
//  Created by sp7 on 2/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit

class CCTGProductIntroView: UIView {
    
    private var mainStackView: UIStackView = {
        let stv = UIStackView()
        stv.spacing = 18
        stv.axis = .vertical
        stv.distribution = .fill
        stv.alignment = .center
        return stv
    }()
    
    private var imgContainerView = UIView()
    
    private var veryTopIMG: UIImageView = {
        let imgView = UIImageView()
        imgView.image = R.image.lllus()
        return imgView
    }()
    
    private var descIntroLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Giải pháp đầu tư an toàn, hiệu quả và linh hoạt cho khoản tiền nhàn rỗi."
        lbl.numberOfLines = 0
        lbl.textAlignment = .center
        lbl.font = .sfProDisplayRegular(16)
        lbl.textColor = .appColor(.cl_201D0F)
        return lbl
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupView()
        setupConstrains()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
}

private extension CCTGProductIntroView {
    private func setupView() {
        backgroundColor = .clear
        imgContainerView.addSubview(veryTopIMG)
        mainStackView.addArrangedSubview(imgContainerView)
        mainStackView.addArrangedSubview(descIntroLabel)
        
        addSubview(mainStackView)
    }
    
    private func setupConstrains() {
        
        mainStackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        
        veryTopIMG.snp.makeConstraints {
            $0.height.equalTo(160)
            $0.width.equalTo(240)
            $0.centerX.equalToSuperview()
            $0.top.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview()
        }
        
    }
}

