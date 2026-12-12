//
//  MCCTGCalendarPopup.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa
import PanModal

/// Maturity-date sheet: reference rate table, month calendar, and a confirm button.
final class MCCTGCalendarPopup: BottomSheet {

    let confirm = PublishRelay<Date>()
    let disposeBag = DisposeBag()

    private let config: MCCTGCalendarConfig
    private var displayedMonth: Date
    private var selectedDate: Date?
    private var dayItems: [MCCTGCalendarDayItem] = []
    private var rateRows: [MCCTGRateTierRow] = []
    private var rateSeparators: [UIView] = []
    private var dayButtons: [MCCTGCalendarDayButton] = []
    private var reportedHeight: CGFloat = 0

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(R.image.transferHomeClose(), for: .normal)
        return button
    }()

    private let mainScrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()

    private let contentStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 0
        return stack
    }()

    private let monthTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        label.textAlignment = .center
        return label
    }()

    private let previousMonthButton = MCCTGCalendarPopup.makeChevronButton(systemName: "chevron.left")
    private let nextMonthButton = MCCTGCalendarPopup.makeChevronButton(systemName: "chevron.right")

    private let confirmButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("Chọn", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white, for: .disabled)
        button.titleLabel?.font = .sfProDisplaySemibold(18)
        button.layer.cornerRadius = 12
        button.clipsToBounds = true
        return button
    }()

    override var longFormHeight: PanModalHeight {
        .contentHeightIgnoringSafeArea(resolvedSheetHeight())
    }

    var shortFormHeight: PanModalHeight {
        longFormHeight
    }

    override var anchorModalToLongForm: Bool {
        true
    }

    override var panScrollable: UIScrollView? {
        mainScrollView
    }

    init(config: MCCTGCalendarConfig) {
        self.config = config
        let initialMonth = config.selectedDate ?? config.minimumDate
        self.displayedMonth = MCCTGCalendarMath.calendar.startOfMonth(for: initialMonth)
        self.selectedDate = config.selectedDate
        super.init(nibName: nil, bundle: nil)
        canDismiss = true
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        bindActions()
        reloadCalendar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updatePanModalHeightIfNeeded()
    }
}

private extension MCCTGCalendarPopup {
    func setupViews() {
        view.backgroundColor = .white

        if config.showsRateTable {
            contentStack.addArrangedSubview(makeRateHeader())
            contentStack.addArrangedSubview(makeSeparator())
            appendRateRows()
        }

        let sectionTitle = makeSectionTitle(config.showsRateTable ? "Chọn ngày đến hạn" : "Chọn ngày nắm giữ")
        let monthHeader = makeMonthHeader()
        let weekdayHeader = makeWeekdayHeader()
        contentStack.addArrangedSubview(sectionTitle)
        contentStack.addArrangedSubview(monthHeader)
        contentStack.addArrangedSubview(weekdayHeader)
        contentStack.addArrangedSubview(makeDayGrid())

        if let lastRateRow = rateRows.last {
            contentStack.setCustomSpacing(20, after: lastRateRow)
        }
        contentStack.setCustomSpacing(16, after: sectionTitle)
        contentStack.setCustomSpacing(4, after: monthHeader)
        contentStack.setCustomSpacing(4, after: weekdayHeader)

        mainScrollView.addSubview(contentStack)
        view.addSubview(closeButton)
        view.addSubview(mainScrollView)
        view.addSubview(confirmButton)
    }

    func setupConstraints() {
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(8)
            make.trailing.equalToSuperview().inset(16)
            make.size.equalTo(24)
        }

        confirmButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(8)
            make.height.equalTo(48)
        }

        mainScrollView.snp.makeConstraints { make in
            make.top.equalTo(closeButton.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(confirmButton.snp.top).offset(-12)
        }

        contentStack.snp.makeConstraints { make in
            make.edges.equalTo(mainScrollView.contentLayoutGuide)
            make.width.equalTo(mainScrollView.frameLayoutGuide)
        }
    }

    func bindActions() {
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        previousMonthButton.addTarget(self, action: #selector(showPreviousMonth), for: .touchUpInside)
        nextMonthButton.addTarget(self, action: #selector(showNextMonth), for: .touchUpInside)
        confirmButton.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)
    }

    func appendRateRows() {
        for (index, tier) in config.rateTiers.enumerated() {
            let row = MCCTGRateTierRow(tier: tier)
            rateRows.append(row)
            contentStack.addArrangedSubview(row)
            if index < config.rateTiers.count - 1 {
                let separator = makeSeparator()
                rateSeparators.append(separator)
                contentStack.addArrangedSubview(separator)
            }
        }
    }

    func makeRateHeader() -> UIView {
        let titleLabel = UILabel()
        titleLabel.font = .sfProDisplaySemibold(16)
        titleLabel.textColor = .appColor(.cl_201D0F)
        titleLabel.text = "Biểu lãi suất tham khảo"

        let unitLabel = UILabel()
        unitLabel.font = .sfProDisplayRegular(14)
        unitLabel.textColor = .appColor(.cl_605E54)
        unitLabel.text = "%/năm"
        unitLabel.setContentHuggingPriority(.required, for: .horizontal)
        unitLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [titleLabel, unitLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 8
        row.isLayoutMarginsRelativeArrangement = true
        row.layoutMargins = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        return row
    }

    func makeSectionTitle(_ text: String) -> UIView {
        let label = UILabel()
        label.font = .sfProDisplaySemibold(16)
        label.textColor = .appColor(.cl_201D0F)
        label.text = text

        let container = UIView()
        container.addSubview(label)
        label.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4)
            make.leading.trailing.equalToSuperview().inset(8)
            make.bottom.equalToSuperview()
        }
        return container
    }

    func makeMonthHeader() -> UIView {
        let row = UIStackView(arrangedSubviews: [previousMonthButton, monthTitleLabel, nextMonthButton])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 16
        row.distribution = .fill

        let container = UIView()
        container.addSubview(row)
        row.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }
        previousMonthButton.snp.makeConstraints { $0.size.equalTo(32) }
        nextMonthButton.snp.makeConstraints { $0.size.equalTo(32) }
        return container
    }

    func makeWeekdayHeader() -> UIView {
        let symbols = ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]
        let row = UIStackView()
        row.axis = .horizontal
        row.distribution = .fillEqually
        symbols.forEach { symbol in
            let label = UILabel()
            label.text = symbol
            label.font = .sfProDisplayMedium(13)
            label.textColor = .appColor(.cl_605E54)
            label.textAlignment = .center
            row.addArrangedSubview(label)
        }
        row.snp.makeConstraints { $0.height.equalTo(28) }
        return row
    }

    func makeDayGrid() -> UIView {
        let grid = UIStackView()
        grid.axis = .vertical
        grid.distribution = .fillEqually

        let container = UIView()
        container.layer.cornerRadius = 12
        container.layer.borderWidth = 1
        container.layer.borderColor = UIColor.appColor(.cl_E9E8E7).cgColor
        container.clipsToBounds = true
        container.addSubview(grid)

        grid.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(6 * 46)
        }

        let dayBorder = UIColor.appColor(.cl_E9E8E7).cgColor
        for rowIndex in 0..<6 {
            let row = UIStackView()
            row.axis = .horizontal
            row.distribution = .fillEqually
            for column in 0..<7 {
                let button = MCCTGCalendarDayButton()
                button.layer.borderWidth = 0.5
                button.layer.borderColor = dayBorder
                button.tag = rowIndex * 7 + column
                button.addTarget(self, action: #selector(dayTapped(_:)), for: .touchUpInside)
                dayButtons.append(button)
                row.addArrangedSubview(button)
            }
            grid.addArrangedSubview(row)
        }
        return container
    }

    func makeSeparator() -> UIView {
        let line = UIView()
        line.backgroundColor = .appColor(.cl_E9E8E7)
        line.snp.makeConstraints { $0.height.equalTo(1) }
        return line
    }

    static func makeChevronButton(systemName: String) -> UIButton {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: systemName, withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .medium))
        button.setImage(image, for: .normal)
        button.tintColor = .appColor(.cl_201D0F)
        return button
    }

    func reloadCalendar() {
        let calendar = MCCTGCalendarMath.calendar
        let parts = calendar.dateComponents([.month, .year], from: displayedMonth)
        let month = parts.month ?? 1
        let year = parts.year ?? 0
        monthTitleLabel.text = "Tháng \(month), \(year)"

        dayItems = makeDayItems()
        for (index, button) in dayButtons.enumerated() where index < dayItems.count {
            button.apply(dayItems[index])
        }
        updateMonthButtons()
        updateRateHighlight()
        updateConfirmButton()
    }

    func makeDayItems() -> [MCCTGCalendarDayItem] {
        let calendar = MCCTGCalendarMath.calendar
        let monthStart = calendar.startOfMonth(for: displayedMonth)
        let weekday = calendar.component(.weekday, from: monthStart)
        let leadingDays = (weekday - calendar.firstWeekday + 7) % 7
        guard let gridStart = calendar.date(byAdding: .day, value: -leadingDays, to: monthStart) else {
            return []
        }

        return (0..<42).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: gridStart) else { return nil }
            let day = calendar.component(.day, from: date)
            let inMonth = calendar.isDate(date, equalTo: monthStart, toGranularity: .month)
            let enabled = isDateEnabled(date)
            let isSelected = selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false
            let isToday = calendar.isDate(date, inSameDayAs: config.referenceDate)
            return MCCTGCalendarDayItem(
                date: MCCTGCalendarMath.startOfDay(date),
                title: "\(day)",
                isInDisplayedMonth: inMonth,
                isEnabled: enabled,
                isSelected: isSelected && enabled,
                isToday: isToday
            )
        }
    }

    func isDateEnabled(_ date: Date) -> Bool {
        let day = MCCTGCalendarMath.startOfDay(date)
        if day < config.minimumDate { return false }
        if let maximumDate = config.maximumDate, day > MCCTGCalendarMath.startOfDay(maximumDate) {
            return false
        }
        return true
    }

    func updateMonthButtons() {
        let calendar = MCCTGCalendarMath.calendar
        let displayed = calendar.dateComponents([.year, .month], from: displayedMonth)
        let minimum = calendar.dateComponents([.year, .month], from: config.minimumDate)
        let canGoBack = isMonth(displayed, after: minimum)
        previousMonthButton.isEnabled = canGoBack
        previousMonthButton.alpha = canGoBack ? 1 : 0.35

        if let maximumDate = config.maximumDate {
            let maximum = calendar.dateComponents([.year, .month], from: maximumDate)
            let canGoForward = isMonth(maximum, after: displayed)
            nextMonthButton.isEnabled = canGoForward
            nextMonthButton.alpha = canGoForward ? 1 : 0.35
        } else {
            nextMonthButton.isEnabled = true
            nextMonthButton.alpha = 1
        }
    }

    func isMonth(_ lhs: DateComponents, after rhs: DateComponents) -> Bool {
        let left = (lhs.year ?? 0) * 12 + (lhs.month ?? 0)
        let right = (rhs.year ?? 0) * 12 + (rhs.month ?? 0)
        return left > right
    }

    func updateRateHighlight() {
        let highlightedIndex: Int?
        if let selectedDate {
            let days = MCCTGCalendarMath.holdingDays(from: config.referenceDate, until: selectedDate)
            highlightedIndex = config.rateTiers.firstIndex { $0.contains(days: days) }
        } else {
            highlightedIndex = nil
        }

        for (index, row) in rateRows.enumerated() {
            row.setHighlighted(index == highlightedIndex)
        }
        for (index, separator) in rateSeparators.enumerated() {
            let touchesHighlight = highlightedIndex == index || highlightedIndex == index + 1
            separator.isHidden = touchesHighlight
        }
    }

    func updateConfirmButton() {
        let enabled = selectedDate != nil
        confirmButton.isEnabled = enabled
        confirmButton.backgroundColor = enabled ? .appColor(.cl_FF7921) : .appColor(.cl_D2D2CF)
    }

    func resolvedSheetHeight() -> CGFloat {
        let screenHeight = UIScreen.main.bounds.height
        let maxHeight = screenHeight - 24
        let width = view.bounds.width > 0 ? view.bounds.width : UIScreen.main.bounds.width
        let contentHeight = measuredContentHeight(for: width) + bottomLayoutOffset
        let minimumHeight: CGFloat = config.showsRateTable ? 560 : contentHeight
        return min(max(ceil(contentHeight), minimumHeight), floor(maxHeight))
    }

    func measuredContentHeight(for width: CGFloat) -> CGFloat {
        let closeArea: CGFloat = 8 + 24 + 8
        let buttonArea: CGFloat = 12 + 48 + 8
        let stackWidth = max(width - 32, 1)
        let stackHeight = contentStack.systemLayoutSizeFitting(
            CGSize(width: stackWidth, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        ).height
        return closeArea + stackHeight + buttonArea
    }

    func updatePanModalHeightIfNeeded() {
        let height = resolvedSheetHeight()
        guard abs(height - reportedHeight) > 1 else { return }
        reportedHeight = height
        panModalSetNeedsLayoutUpdate()
    }

    @objc func closeTapped() {
        dismiss(animated: true)
    }

    @objc func showPreviousMonth() {
        shiftMonth(by: -1)
    }

    @objc func showNextMonth() {
        shiftMonth(by: 1)
    }

    func shiftMonth(by value: Int) {
        let calendar = MCCTGCalendarMath.calendar
        guard let next = calendar.date(byAdding: .month, value: value, to: displayedMonth) else { return }
        displayedMonth = calendar.startOfMonth(for: next)
        reloadCalendar()
    }

    @objc func dayTapped(_ sender: UIControl) {
        guard sender.tag < dayItems.count else { return }
        let item = dayItems[sender.tag]
        guard item.isEnabled else { return }
        selectedDate = item.date
        if !item.isInDisplayedMonth {
            displayedMonth = MCCTGCalendarMath.calendar.startOfMonth(for: item.date)
        }
        reloadCalendar()
    }

    @objc func confirmTapped() {
        guard let selectedDate else { return }
        confirm.accept(selectedDate)
        dismiss(animated: true)
    }
}

fileprivate extension Calendar {
    func startOfMonth(for date: Date) -> Date {
        let parts = dateComponents([.year, .month], from: date)
        return self.date(from: parts) ?? date
    }
}

private struct MCCTGCalendarDayItem {
    let date: Date
    let title: String
    let isInDisplayedMonth: Bool
    let isEnabled: Bool
    let isSelected: Bool
    let isToday: Bool
}

private final class MCCTGRateTierRow: UIView {
    private let titleLabel = UILabel()
    private let rateLabel = UILabel()

    init(tier: MCCTGRateTier) {
        super.init(frame: .zero)
        titleLabel.text = tier.title
        rateLabel.text = tier.rateText
        layer.cornerRadius = 8
        clipsToBounds = true

        rateLabel.textAlignment = .right
        rateLabel.setContentHuggingPriority(.required, for: .horizontal)
        rateLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        addSubview(titleLabel)
        addSubview(rateLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(8)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(rateLabel.snp.leading).offset(-8)
        }
        rateLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(8)
            make.centerY.equalToSuperview()
        }
        snp.makeConstraints { $0.height.equalTo(44) }
        setHighlighted(false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setHighlighted(_ isHighlighted: Bool) {
        backgroundColor = isHighlighted ? .appColor(.cl_FFEFDA) : .clear
        let font: UIFont = isHighlighted ? .sfProDisplaySemibold(16) : .sfProDisplayRegular(16)
        titleLabel.font = font
        rateLabel.font = font
        titleLabel.textColor = .appColor(.cl_201D0F)
        rateLabel.textColor = .appColor(.cl_201D0F)
    }
}

private final class MCCTGCalendarDayButton: UIControl {
    private let selectionView = UIView()
    private let titleLabel = UILabel()
    private let todayDot = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        selectionView.isUserInteractionEnabled = false
        selectionView.layer.cornerRadius = 8
        titleLabel.textAlignment = .center
        titleLabel.isUserInteractionEnabled = false
        todayDot.isUserInteractionEnabled = false
        todayDot.backgroundColor = .appColor(.cl_FF7921)
        todayDot.layer.cornerRadius = 2
        todayDot.isHidden = true

        addSubview(selectionView)
        addSubview(titleLabel)
        addSubview(todayDot)

        selectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(2)
        }
        titleLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        todayDot.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(2)
            make.trailing.equalToSuperview().inset(2)
            make.size.equalTo(4)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func apply(_ item: MCCTGCalendarDayItem) {
        titleLabel.text = item.title
        isEnabled = item.isEnabled
        selectionView.backgroundColor = item.isSelected ? .appColor(.cl_FF7921) : .clear
        if item.isSelected {
            titleLabel.textColor = .white
            titleLabel.font = .sfProDisplaySemibold(16)
        } else if item.isEnabled && item.isInDisplayedMonth {
            titleLabel.textColor = .appColor(.cl_201D0F)
            titleLabel.font = .sfProDisplayRegular(16)
        } else {
            backgroundColor = .appColor(.cl_D2D2CF).withAlphaComponent(0.2)
            titleLabel.textColor = UIColor(hex: "#C8C7C5")
            titleLabel.font = .sfProDisplayRegular(16)
        }
        let showsTodayDot = item.isToday && !item.isSelected
        todayDot.isHidden = !showsTodayDot
        todayDot.backgroundColor = .appColor(.cl_FF7921)
    }
}
