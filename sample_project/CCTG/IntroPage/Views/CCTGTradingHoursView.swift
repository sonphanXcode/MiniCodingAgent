//
//  CCTGTradingHoursView.swift
//  SHB SAHA
//
//  Created by sp7 on 4/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

class CCTGTradingHoursView: UIView {
    
    private let containerView = UIView()
    
    private let mainStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 8
        stv.distribution = .fill
        stv.alignment = .center
        return stv
    }()
    
    private let tradingHoursTitleLabel: UILabel = {
        let lbl = UILabel()
        lbl.textColor = .appColor(.cl_201D0F)
        lbl.font = .sfProDisplaySemibold(16)
        return lbl
    }()
    
    private let hoursDetailLabel: UILabel = {
        let lbl = UILabel()
        lbl.textColor = .appColor(.cl_201D0F)
        lbl.font = .sfProDisplayRegular(14)
        return lbl
    }()
    
    private let hoursNote: UILabel = {
        let lbl = UILabel()
        lbl.textColor = .appColor(.cl_201D0F)
        lbl.font = .sfProDisplayRegular(14)
        return lbl
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupView()
        setupConstraints()
    }
    
    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func config() {
        tradingHoursTitleLabel.text = "Giờ giao dịch"
        hoursDetailLabel.text = "Thứ 2 - Thứ 6: 7:00-19:00 | Thứ 7: 7:00-12:00"
        hoursNote.text = "(Trừ các ngày nghỉ, lễ)"
    }
}

private extension CCTGTradingHoursView {
    private func setupView() {
        containerView.backgroundColor = .appColor(.cl_FFEFDA)
        containerView.layer.cornerRadius = 10
        
        mainStackView.addArrangedSubview(tradingHoursTitleLabel)
        mainStackView.addArrangedSubview(hoursDetailLabel)
        mainStackView.setCustomSpacing(0, after: hoursDetailLabel)
        mainStackView.addArrangedSubview(hoursNote)
        
        containerView.addSubview(mainStackView)
        
        addSubview(containerView)
    }
    
    private func setupConstraints() {
        containerView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
        }
        
        mainStackView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }
    }
}
