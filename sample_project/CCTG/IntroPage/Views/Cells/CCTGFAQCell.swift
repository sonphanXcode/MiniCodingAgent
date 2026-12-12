//
//  CCTGFAQCell.swift
//  SHB SAHA
//
//  Created by sp7 on 5/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit

final class CCTGFAQCell: UITableViewCell {

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.borderWidth = 1
        view.layer.borderColor = UIColor.appColor(.cl_E9E8E7).cgColor
        return view
    }()

    private let questionLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        label.numberOfLines = 0
        return label
    }()

    private let answerLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_605E54)
        label.numberOfLines = 0
        return label
    }()

    private let arrowImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "ic_arrow_down_gray"))
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .appColor(.cl_605E54)
        return imageView
    }()

    private let contentStack: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.alignment = .fill
        return stackView
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        answerLabel.isHidden = true
        arrowImageView.transform = .identity
    }

    func configure(question: String, answer: String, isExpanded: Bool) {
        questionLabel.text = question
        answerLabel.text = answer
        answerLabel.isHidden = !isExpanded
        arrowImageView.transform = isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
    }

    private func setupViews() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        let questionRow = UIStackView(arrangedSubviews: [questionLabel, arrowImageView])
        questionRow.axis = .horizontal
        questionRow.alignment = .center
        questionRow.spacing = 8

        contentStack.addArrangedSubview(questionRow)
        contentStack.addArrangedSubview(answerLabel)
        cardView.addSubview(contentStack)
        contentView.addSubview(cardView)

        arrowImageView.setContentHuggingPriority(.required, for: .horizontal)
        arrowImageView.setContentCompressionResistancePriority(.required, for: .horizontal)
        questionLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        answerLabel.setContentCompressionResistancePriority(.required, for: .vertical)

        cardView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.bottom.equalToSuperview().inset(12)
        }

        contentStack.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }

        arrowImageView.snp.makeConstraints {
            $0.width.height.equalTo(20)
        }
    }
}
