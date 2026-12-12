//
//  CCTGSelecteableTableView.swift
//  SHB SAHA
//
//  Created by sp7 on 16/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

final class CCTGSelecteableTableView: UIView {
    
    private lazy var tableView: UITableView = {
        let tbv = UITableView()
        tbv.showsVerticalScrollIndicator = false
        tbv.isScrollEnabled = false
        tbv.rowHeight = UITableView.automaticDimension
        tbv.estimatedRowHeight = 72
        tbv.sectionHeaderHeight = 0
        tbv.sectionFooterHeight = 0
        tbv.estimatedSectionHeaderHeight = 0
        tbv.estimatedSectionFooterHeight = 0
        tbv.contentInsetAdjustmentBehavior = .never
        if #available(iOS 15.0, *) {
            tbv.sectionHeaderTopPadding = 0
        }
        
        return tbv
    }()
    
    private var heightConstraint: Constraint?
    private var appliedHeight: CGFloat = -1
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        
        tableView.register(CCTGCustomCell.self, forCellReuseIdentifier: String(describing: CCTGCustomCell.self))
        
        tableView.delegate = self
        tableView.dataSource = self
        
        addSubview(tableView)
        
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            heightConstraint = make.height.equalTo(0).constraint
        }
        
        
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updateHeightIfNeeded()
    }
    
    private func updateHeightIfNeeded() {
        guard bounds.width > 0 else { return }
        // The first contentSize uses estimatedRowHeight while the table height is still 0.
        // Measure again after the height constraint is applied so the last cell is not clipped.
        tableView.layoutIfNeeded()
        let height = ceil(tableView.contentSize.height)
        if !listData.isEmpty && height <= 0 { return }
        guard abs(height - appliedHeight) > 0.5 else { return }
        appliedHeight = height
        heightConstraint?.update(offset: height)
    }
    
    var type: CCTGSelecteableTableViewType = .accounts
    
    var listData: [CCTGCustomCellModel] = []
    
    func bindData(with listData: [CCTGCustomCellModel] = []) {
        self.listData = mockModel()
        tableView.reloadData()
        appliedHeight = -1
        setNeedsLayout()
    }
    
    /// Full height of every row, measured after the cells have a real width.
    func contentHeight(for width: CGFloat) -> CGFloat {
        guard width > 0 else { return 0 }
        tableView.bounds.size.width = width
        tableView.layoutIfNeeded()
        let height = rowContentHeight()
        guard height > 0 else { return 0 }
        // Apply the height, then measure again so the last row is no longer estimated.
        if abs(height - appliedHeight) > 0.5 {
            appliedHeight = height
            heightConstraint?.update(offset: height)
            tableView.layoutIfNeeded()
        }
        let resolved = rowContentHeight()
        guard abs(resolved - appliedHeight) > 0.5 else { return max(height, resolved) }
        appliedHeight = resolved
        heightConstraint?.update(offset: resolved)
        return resolved
    }
    
    private func rowContentHeight() -> CGFloat {
        let rowCount = tableView.numberOfRows(inSection: 0)
        guard rowCount > 0 else { return 0 }
        let lastRow = tableView.rectForRow(at: IndexPath(row: rowCount - 1, section: 0))
        return ceil(lastRow.maxY)
    }
    
}

extension CCTGSelecteableTableView: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: String(describing: CCTGCustomCell.self), for: indexPath) as? CCTGCustomCell else { return UITableViewCell() }
        
        cell.configue(with: listData[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        //
        print("============== Selected index: \(indexPath.row)")
    }
}

extension CCTGSelecteableTableView {
    private func mockModel() -> [CCTGCustomCellModel] {
        switch type {
        case .accounts:
            return [CCTGCustomCellModel.makeModel(with: type, firstLabelText: "0939632772 - Tài khoản Thấu chi", secondLabelText: 13_000_000.formatCurrencyWithoutSymbol(), secondLabelSuffixText: " VND", isSelected: false),
                        CCTGCustomCellModel.makeModel(with: type, firstLabelText: "0939632772 - Tài khoản thanh toán", secondLabelText: 500_000_000.formatCurrencyWithoutSymbol(), secondLabelSuffixText: " VND", isSelected: true),
                        CCTGCustomCellModel.makeModel(with: type, firstLabelText: "0939632772 - Tài khoản Thấu chi", secondLabelText: 13_000_000.formatCurrencyWithoutSymbol(), secondLabelSuffixText: " VND", isSelected: false),
                        CCTGCustomCellModel.makeModel(with: type, firstLabelText: "0939632772 - Tài khoản thanh toán", secondLabelText: 500_000_000.formatCurrencyWithoutSymbol(), secondLabelSuffixText: " VND", isSelected: true)]
        case .products:
            return [CCTGCustomCellModel.makeModel(with: type, firstLabelText: "Chứng chỉ tiền gửi", secondLabelText: "Type of Products", secondLabelSuffixText: "", isSelected: false)]
        }
    }
}
