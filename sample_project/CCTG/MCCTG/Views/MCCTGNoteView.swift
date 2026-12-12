//
//  MCCTGNoteView.swift
//  SHB SAHA
//
//  Created by sp7 on 13/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

class MCCTGNoteView: UIView {
    
    private let mainHStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .horizontal
        stv.spacing = 9
        stv.distribution = .fill
        stv.alignment = .top
        return stv
    }()
    
    private let noteIMG: UIImageView = {
        let imgv = UIImageView()
        imgv.image = R.image.informationBlueInput()
        return imgv
    }()
    
    private let noteDesc: UILabel = {
        let lbl = UILabel()
        lbl.textColor = .appColor(.cl_605E54)
        lbl.font = .sfProDisplayRegular(13)
        lbl.numberOfLines = 0
        lbl.lineBreakMode = .byWordWrapping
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
    
    private func setupView() {
        mainHStackView.addArrangedSubview(noteIMG)
        mainHStackView.addArrangedSubview(noteDesc)
        
        noteDesc.setContentHuggingPriority(.defaultLow, for: .horizontal)
        noteDesc.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        noteDesc.setContentHuggingPriority(.required, for: .vertical)
        noteDesc.setContentCompressionResistancePriority(.required, for: .vertical)
        
        addSubview(mainHStackView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let maxWidth = noteDesc.bounds.width
        guard maxWidth > 0, abs(noteDesc.preferredMaxLayoutWidth - maxWidth) > 0.5 else { return }
        noteDesc.preferredMaxLayoutWidth = maxWidth
        invalidateIntrinsicContentSize()
    }
    
    private func setupConstraints() {
        mainHStackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        noteIMG.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
    }
    
    func configure(with desc: String, italic: Bool = false) {
        noteDesc.text = desc
        noteDesc.font = italic ? .italicSystemFont(ofSize: 13) : .sfProDisplayRegular(13)
    }
}
