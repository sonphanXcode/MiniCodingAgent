//
//  CCTGCustomCell.swift
//  SHB SAHA
//
//  Created by sp7 on 16/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit

class CCTGCustomCell: UITableViewCell {
    
    private let mainHStackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .horizontal
        stv.spacing = 16
        stv.distribution = .fill
        stv.alignment = .center
        return stv
    }()
    
    private let vtackView: UIStackView = {
        let stv = UIStackView()
        stv.axis = .vertical
        stv.spacing = 4
        stv.distribution = .fill
        stv.alignment = .fill
        return stv
    }()
    
    private let firstLabel = UILabel()
    
    private let secondLabel = UILabel()
    
    private let selectedImgView: UIImageView = {
        let imgView = UIImageView()
        imgView.image = R.image.transferInputChecked()
        return imgView
    }()
    
    private let seperateView: UIView = {
        let view = UIView()
        view.backgroundColor = .separator
        return view
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        
        vtackView.addArrangedSubview(firstLabel)
        vtackView.addArrangedSubview(secondLabel)
        
        mainHStackView.addArrangedSubview(vtackView)
        mainHStackView.addArrangedSubview(selectedImgView)
        
        addSubview(mainHStackView)
        
        selectedImgView.setContentHuggingPriority(.required, for: .horizontal)
        selectedImgView.setContentHuggingPriority(.required, for: .vertical)
        selectedImgView.setContentCompressionResistancePriority(.required, for: .vertical)
        selectedImgView.setContentCompressionResistancePriority(.required, for: .horizontal)
        selectedImgView.isHidden = true
        
        mainHStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
        
        selectedImgView.snp.makeConstraints { make in
            make.size.equalTo(24)
        }
    }
    
    func configue(with model: CCTGCustomCellModel?) {
        guard let model else { return }
        firstLabel.attributedText = model.firstLabelAttributeText
        secondLabel.attributedText = model.secondLabelAttributeText
        selectedImgView.isHidden = model.isSelected ? false : true
    }
    
}

enum CCTGSelecteableTableViewType {
    case products, accounts
}

struct CCTGCustomCellModel {
    var firstLabelAttributeText: NSAttributedString
    var secondLabelAttributeText: NSAttributedString
    var isSelected: Bool
    
    init(
         firstLabelAttributeText: NSAttributedString,
         secondLabelAttributeText: NSAttributedString,
         isSelected: Bool) {
        self.firstLabelAttributeText = firstLabelAttributeText
        self.secondLabelAttributeText = secondLabelAttributeText
        self.isSelected = isSelected
    }
    
    static func makeModel(with type: CCTGSelecteableTableViewType, firstLabelText: String, secondLabelText: String, secondLabelSuffixText: String, isSelected: Bool = false) -> CCTGCustomCellModel {
        switch type {
        case .products:
            let firstLabelAttributeText = NSAttributedString(string: firstLabelText,
                                                             attributes: [.font: UIFont.sfProDisplayMedium(16),
                                                                          .foregroundColor: UIColor.appColor(.cl_201D0F)])
            
            let secondLabelAttributeText = NSAttributedString(string: secondLabelText,
                                                              attributes: [.font: UIFont.sfProDisplayRegular(14),
                                                                           .foregroundColor: UIColor.appColor(.cl_605E54)])
            
            return CCTGCustomCellModel(firstLabelAttributeText: firstLabelAttributeText,
                                       secondLabelAttributeText: secondLabelAttributeText,
                                       isSelected: isSelected)
        case .accounts:
            let firstLabelAttributeText = NSAttributedString(string: firstLabelText,
                                                             attributes: [.font: UIFont.sfProDisplayMedium(16),
                                                                          .foregroundColor: UIColor.appColor(.cl_201D0F)])
            
            let fullSecondText = secondLabelText + secondLabelSuffixText
            let secondLabelAttributeText = NSMutableAttributedString(string: fullSecondText)
            
            let prefixRange = (fullSecondText as NSString).range(of: secondLabelText)
            secondLabelAttributeText.addAttributes([.font: UIFont.sfProDisplayRegular(14),
                                                    .foregroundColor: UIColor.appColor(.cl_605E54)],
                                                   range: prefixRange)
            
            let suffixRange = (fullSecondText as NSString).range(of: secondLabelSuffixText)
            secondLabelAttributeText.addAttributes([.font: UIFont.sfProDisplaySemibold(16),
                                                    .foregroundColor: UIColor.appColor(.cl_201D0F)],
                                                   range: suffixRange)
            
            return CCTGCustomCellModel(firstLabelAttributeText: firstLabelAttributeText,
                                       secondLabelAttributeText: secondLabelAttributeText,
                                       isSelected: isSelected)
        }
    }
}
