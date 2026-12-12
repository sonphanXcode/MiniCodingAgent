//
//  CCTGFAQView.swift
//  SHB SAHA
//
//  Created by sp7 on 5/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

struct CCTGFAQItem {
    let question: String
    let answer: String
}

/// Self-sizing FAQ block. Drop it into a vertical stack and bind `rx.faqItems`.
/// Expand and collapse stay inside this view, so callers only pass question and answer.
final class CCTGFAQView: UIView {

    var title: String = "Câu hỏi thường gặp" {
        didSet { titleLabel.text = title }
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(18)
        label.textColor = .appColor(.cl_201D0F)
        label.numberOfLines = 0
        label.text = "Câu hỏi thường gặp"
        return label
    }()

    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.isScrollEnabled = false
        tableView.bounces = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 72
        tableView.sectionHeaderHeight = 0
        tableView.sectionFooterHeight = 0
        tableView.contentInsetAdjustmentBehavior = .never
        if #available(iOS 15.0, *) {
            tableView.sectionHeaderTopPadding = 0
        }
        tableView.registerCell(CCTGFAQCell.self)
        return tableView
    }()

    private var items: [CCTGFAQItem] = []
    private var expandedIndexes = Set<Int>()
    private var heightConstraint: Constraint?
    private var appliedHeight: CGFloat = -1

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateHeightIfNeeded()
    }

    func configure(items: [CCTGFAQItem]) {
        self.items = items
        expandedIndexes.removeAll()
        isHidden = items.isEmpty
        tableView.reloadData()
        appliedHeight = -1
        setNeedsLayout()
    }

    private func setupView() {
        backgroundColor = .clear
        tableView.dataSource = self
        tableView.delegate = self
        addSubview(titleLabel)
        addSubview(tableView)
    }

    private func setupConstraints() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        tableView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview()
            heightConstraint = $0.height.equalTo(0).constraint
        }
    }

    private func updateHeightIfNeeded() {
        guard bounds.width > 0 else { return }
        // The first contentSize uses estimatedRowHeight while the table height is still 0.
        // Measure again after the height constraint is applied so the last cell is not clipped.
        tableView.layoutIfNeeded()
        let height = ceil(tableView.contentSize.height)
        if !items.isEmpty && height <= 0 { return }
        guard abs(height - appliedHeight) > 0.5 else { return }
        appliedHeight = height
        heightConstraint?.update(offset: height)
    }
}

extension CCTGFAQView: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(CCTGFAQCell.self, forIndexPath: indexPath)
        let item = items[indexPath.row]
        cell.configure(
            question: item.question,
            answer: item.answer,
            isExpanded: expandedIndexes.contains(indexPath.row)
        )
        return cell
    }

        func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            tableView.deselectRow(at: indexPath, animated: false)
            if expandedIndexes.contains(indexPath.row) {
                expandedIndexes.remove(indexPath.row)
            } else {
                expandedIndexes.insert(indexPath.row)
            }
            tableView.reloadRows(at: [indexPath], with: .automatic)
            appliedHeight = -1
            setNeedsLayout()
        }
    }

extension Reactive where Base: CCTGFAQView {
    var faqItems: Binder<[CCTGFAQItem]> {
        Binder(self.base) { view, items in
            view.configure(items: items)
        }
    }
}
