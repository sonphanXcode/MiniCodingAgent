//
//  CCTGReferInterestRateView.swift
//  SHB SAHA
//
//  Created by sp7 on 4/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxCocoa
import RxSwift

// TODO: Waitting UI changing
class CCTGReferInterestRateView: UIView {
    
    private let mainStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 12
        stv.distribution = .fill
        stv.alignment = .fill
        return stv
    }()
    
    private let introReferRateContainerView = UIView()
    private let introReferRateHStack: UIStackView = {
        let stv = UIStackView()
        stv.axis = .horizontal
        stv.spacing = 8
        stv.distribution = .fill
        return stv
    }()
    
    private let introImgContainerView = UIView()
    private let introImg: UIImageView = {
        let imgv = UIImageView()
        imgv.image = UIImage(named: "intro_refer_rate_img")
        return imgv
    }()
    
    private let introReferRateVStack: UIStackView = {
       let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 4
        stv.distribution = .fill
        stv.alignment = .leading
        return stv
    }()
    
    private let introTitleLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "CCTG kỳ hạn linh hoạt"
        return lbl
    }()
    
    private let introDescLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Chủ động kế hoạch tài chính với khả năng chuyển nhượng theo điều kiện áp dụng."
        return lbl
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupView()
        setupConstraints()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private extension CCTGReferInterestRateView {
    private func setupView() {
        
    }
    
    private func setupConstraints() {
        
    }
}
