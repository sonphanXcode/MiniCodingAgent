//
//  CCTGProfitChartView.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import SnapKit
import Charts

struct CCTGProfitChartPoint: Equatable {
    let title: String
    let subtitle: String?
    let profit: Double
}

/// Shared profit chart. The calculator shows tenor yields and one savings callout.
/// The intro chart shows a shorter tenor and a full comparison line with a legend.
struct CCTGProfitChartModel: Equatable {
    let axisCaption: String
    let points: [CCTGProfitChartPoint]
    /// Same count as `points` draws the dashed savings line. Empty hides it.
    let comparisonProfits: [Double]
    let emphasizedIndex: Int
    /// Blue pill drawn at one tenor, used by the calculator screen.
    let calloutIndex: Int?
    let calloutProfit: Double?
    let primaryLegend: String?
    let comparisonLegend: String?

    var showsLegend: Bool {
        primaryLegend != nil || comparisonLegend != nil
    }
}

final class CCTGProfitChartView: UIView {

    private let chartView: LineChartView = {
        let chart = LineChartView()
        chart.backgroundColor = .clear
        chart.isOpaque = false
        chart.chartDescription.enabled = false
        chart.legend.enabled = false
        chart.rightAxis.enabled = false
        chart.dragEnabled = false
        chart.setScaleEnabled(false)
        chart.pinchZoomEnabled = false
        chart.doubleTapToZoomEnabled = false
        chart.highlightPerTapEnabled = false
        chart.highlightPerDragEnabled = false
        chart.noDataText = ""
        chart.minOffset = 0
        chart.clipDataToContentEnabled = false

        let left = chart.leftAxis
        left.drawLabelsEnabled = false
        left.drawAxisLineEnabled = false
        left.drawGridLinesEnabled = false
        left.spaceTop = 0
        left.spaceBottom = 0

        let xAxis = chart.xAxis
        xAxis.drawLabelsEnabled = false
        xAxis.drawAxisLineEnabled = false
        xAxis.drawGridLinesEnabled = false
        xAxis.granularity = 1
        return chart
    }()

    private let gridHost = UIView()
    private let overlay = UIView()
    private let axisHost = UIView()
    private let legendStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 16
        stack.alignment = .center
        return stack
    }()

    private let dashedLine = CAShapeLayer()
    private let horizontalGrid = CAShapeLayer()
    private let verticalGrid = CAShapeLayer()
    private var valueTags: [CCTGChartTagLabel] = []
    private var axisLabels: [UILabel] = []
    private var markerDots: [UIView] = []
    private var model: CCTGProfitChartModel?
    private var legendBottomConstraint: Constraint?
    private var axisBottomConstraint: Constraint?
    private var chartHeightConstraint: Constraint?
    private var appliedChartHeight: CGFloat = 0

    /// Plot cells on the approved calculator chart are 59pt wide and 53pt tall, in 4 rows.
    private let cellWidthUnit: CGFloat = 59
    private let cellHeightUnit: CGFloat = 53
    private let plotRowCount: CGFloat = 4
    /// Room above the plot so the highest value pill is not clipped.
    private let plotTopInset: CGFloat = 12
    /// Keeps the origin circle fully visible while it stays on the grid corner.
    private let plotHorizontalInset: CGFloat = 4
    private let plotBottomInset: CGFloat = 4
    /// Empty slice after the last tenor so its two-line label is not pushed into the previous column.
    private let trailingColumnFraction: CGFloat = 0.55

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func apply(_ model: CCTGProfitChartModel) {
        self.model = model
        rebuildTags(for: model)
        rebuildAxis(for: model)
        rebuildLegend(for: model)
        chartView.data = makeData(for: model)
        fitAxis(for: model)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateChartHeight()
        chartView.setViewPortOffsets(
            left: plotHorizontalInset,
            top: plotTopInset,
            right: plotHorizontalInset,
            bottom: plotBottomInset
        )
        drawGrid()
        placeAnnotations()
    }
}

private extension CCTGProfitChartView {
    func setup() {
        overlay.isUserInteractionEnabled = false
        dashedLine.strokeColor = UIColor(hex: "#0075D7").cgColor
        dashedLine.fillColor = UIColor.clear.cgColor
        dashedLine.lineWidth = 1
        dashedLine.lineDashPattern = [3, 3]
        horizontalGrid.strokeColor = UIColor(hex: "#E7E7E7").cgColor
        horizontalGrid.fillColor = UIColor.clear.cgColor
        horizontalGrid.lineWidth = 1
        verticalGrid.strokeColor = UIColor(hex: "#E7E7E7").cgColor
        verticalGrid.fillColor = UIColor.clear.cgColor
        verticalGrid.lineWidth = 1
        verticalGrid.lineDashPattern = [2, 3]
        gridHost.isUserInteractionEnabled = false
        gridHost.backgroundColor = .clear
        gridHost.layer.addSublayer(horizontalGrid)
        gridHost.layer.addSublayer(verticalGrid)
        overlay.layer.addSublayer(dashedLine)

        addSubview(gridHost)
        addSubview(chartView)
        addSubview(axisHost)
        addSubview(legendStack)
        addSubview(overlay)

        chartView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            chartHeightConstraint = make.height.equalTo(236).constraint
        }
        gridHost.snp.makeConstraints { make in
            make.edges.equalTo(chartView)
        }
        overlay.snp.makeConstraints { make in
            make.edges.equalTo(chartView)
        }
        axisHost.snp.makeConstraints { make in
            make.top.equalTo(chartView.snp.bottom).offset(4)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(32)
            axisBottomConstraint = make.bottom.equalToSuperview().constraint
        }
        legendStack.snp.makeConstraints { make in
            make.top.equalTo(axisHost.snp.bottom).offset(8)
            make.leading.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview()
            legendBottomConstraint = make.bottom.equalToSuperview().constraint
        }
        legendBottomConstraint?.deactivate()
    }

    func makeData(for model: CCTGProfitChartModel) -> LineChartData {
        var primaryEntries = [ChartDataEntry(x: 0, y: 0)]
        primaryEntries += model.points.enumerated().map {
            ChartDataEntry(x: Double($0.offset + 1), y: $0.element.profit)
        }
        let primary = LineChartDataSet(entries: primaryEntries, label: "")
        primary.colors = [.appColor(.cl_FF7921)]
        primary.lineWidth = 2
        primary.circleColors = [.appColor(.cl_FF7921)]
        primary.circleRadius = 4
        primary.circleHoleRadius = 0
        primary.drawValuesEnabled = false
        primary.mode = .linear
        // Angle 90 paints the first stop at the bottom (low value) and the last stop at the top.
        let gradientColors = [
            UIColor.appColor(.cl_FF7921).withAlphaComponent(0.02).cgColor,
            UIColor.appColor(.cl_FF7921).withAlphaComponent(0.28).cgColor
        ]
        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: gradientColors as CFArray,
            locations: [0, 1]
        ) {
            primary.fill = LinearGradientFill(gradient: gradient, angle: 90)
            primary.drawFilledEnabled = true
            primary.fillAlpha = 1
        }

        var sets: [LineChartDataSet] = [primary]
        if model.comparisonProfits.count == model.points.count {
            var entries = [ChartDataEntry(x: 0, y: 0)]
            entries += model.comparisonProfits.enumerated().map { index, profit in
                let ceiling = model.points[index].profit * 0.85
                return ChartDataEntry(x: Double(index + 1), y: min(profit, ceiling))
            }
            let comparison = LineChartDataSet(entries: entries, label: "")
            comparison.colors = [UIColor(hex: "#2020A6")]
            comparison.lineWidth = 1.5
//            comparison.lineDashLengths = [4, 3]
            comparison.drawCirclesEnabled = false
            comparison.drawValuesEnabled = false
            comparison.drawFilledEnabled = false
            comparison.mode = .linear
            sets.append(comparison)
        }
        return LineChartData(dataSets: sets)
    }

    func fitAxis(for model: CCTGProfitChartModel) {
        let peak = max(model.points.map(\.profit).max() ?? 0, model.calloutProfit ?? 0)
        let safePeak = max(peak, 1)
        chartView.leftAxis.axisMinimum = 0
        chartView.leftAxis.axisMaximum = safePeak * (212.0 / 197.0)
        chartView.xAxis.axisMinimum = 0
        chartView.xAxis.axisMaximum = Double(max(model.points.count, 1)) + Double(trailingColumnFraction)
        chartView.notifyDataSetChanged()
    }

    func columnSpan(for model: CCTGProfitChartModel) -> CGFloat {
        CGFloat(max(model.points.count, 1)) + trailingColumnFraction
    }

    func updateChartHeight() {
        guard bounds.width > 1, let model, !model.points.isEmpty else { return }
        let plotWidth = bounds.width - plotHorizontalInset * 2
        let cellWidth = plotWidth / columnSpan(for: model)
        let cellHeight = cellWidth * (cellHeightUnit / cellWidthUnit)
        let height = cellHeight * plotRowCount + plotTopInset + plotBottomInset
        guard abs(height - appliedChartHeight) > 0.5 else { return }
        appliedChartHeight = height
        chartHeightConstraint?.update(offset: height)
    }

    func drawGrid() {
        let rect = chartView.viewPortHandler.contentRect
        guard rect.width > 1, rect.height > 1, let model, !model.points.isEmpty else { return }
        let span = columnSpan(for: model)
        let vertical = UIBezierPath()
        for index in 0...model.points.count {
            let x = pixel(rect.minX + CGFloat(index) / span * rect.width)
            vertical.move(to: CGPoint(x: x, y: rect.minY))
            vertical.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        let trailingX = pixel(rect.maxX)
        vertical.move(to: CGPoint(x: trailingX, y: rect.minY))
        vertical.addLine(to: CGPoint(x: trailingX, y: rect.maxY))
        verticalGrid.path = vertical.cgPath

        let horizontal = UIBezierPath()
        let rows = Int(plotRowCount)
        for index in 0...rows {
            let y = pixel(rect.minY + CGFloat(index) * rect.height / CGFloat(rows))
            horizontal.move(to: CGPoint(x: rect.minX, y: y))
            horizontal.addLine(to: CGPoint(x: rect.maxX, y: y))
        }
        horizontalGrid.path = horizontal.cgPath
    }

    func pixel(_ value: CGFloat) -> CGFloat {
        floor(value) + 0.5
    }

    func rebuildTags(for model: CCTGProfitChartModel) {
        valueTags.forEach { $0.removeFromSuperview() }
        markerDots.forEach { $0.removeFromSuperview() }
        valueTags = model.points.enumerated().map { index, point in
            let tag = CCTGChartTagLabel()
            let emphasized = index == model.emphasizedIndex
            tag.text = Self.signed(point.profit)
            tag.font = .sfProDisplaySemibold(10)
            tag.textAlignment = .center
            if emphasized {
                tag.textColor = .white
                tag.backgroundColor = UIColor(hex: "#FF6308")
                tag.layer.cornerRadius = 9
                tag.clipsToBounds = true
                tag.contentInsets = UIEdgeInsets(top: 3, left: 6, bottom: 3, right: 6)
            } else {
                tag.textColor = .appColor(.cl_605E54)
                // Opaque plate so horizontal and dashed grid lines do not show through the note.
                tag.backgroundColor = .white
                tag.layer.cornerRadius = 2
                tag.clipsToBounds = true
                tag.contentInsets = UIEdgeInsets(top: 1, left: 3, bottom: 1, right: 3)
            }
            overlay.addSubview(tag)
            return tag
        }

        if let index = model.calloutIndex, let profit = model.calloutProfit {
            let tag = CCTGChartTagLabel()
            tag.text = Self.signed(profit)
            tag.font = .sfProDisplaySemibold(10)
            tag.textColor = .white
            tag.backgroundColor = UIColor(hex: "#0075D7")
            tag.textAlignment = .center
            tag.layer.cornerRadius = 9
            tag.clipsToBounds = true
            tag.contentInsets = UIEdgeInsets(top: 3, left: 6, bottom: 3, right: 6)
            tag.tag = index
            overlay.addSubview(tag)
            valueTags.append(tag)
            markerDots.append(makeDot(color: UIColor(hex: "#0075D7")))
        }

        if let last = model.comparisonProfits.indices.last, model.comparisonProfits.count == model.points.count {
            markerDots.append(makeDot(color: UIColor(hex: "#2020A6"), index: last))
        }
    }

    func makeDot(color: UIColor, index: Int = -1) -> UIView {
        let dot = UIView()
        dot.backgroundColor = color
        dot.layer.cornerRadius = 4
        dot.tag = index
        overlay.addSubview(dot)
        return dot
    }

    func rebuildAxis(for model: CCTGProfitChartModel) {
        axisLabels.forEach { $0.removeFromSuperview() }
        let caption = UILabel()
        caption.numberOfLines = 2
        caption.font = .sfProDisplaySemibold(10)
        caption.textColor = UIColor(hex: "#8A8881")
        caption.adjustsFontSizeToFitWidth = true
        caption.minimumScaleFactor = 0.75
        caption.text = model.axisCaption
        axisHost.addSubview(caption)
        axisLabels = [caption] + model.points.map { point in
            let label = UILabel()
            label.numberOfLines = 2
            label.textAlignment = .center
            label.font = .sfProDisplaySemibold(10)
            label.textColor = UIColor(hex: "#8A8881")
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.75
            if let subtitle = point.subtitle {
                label.text = "\(point.title)\n\(subtitle)"
            } else {
                label.text = point.title
            }
            axisHost.addSubview(label)
            return label
        }
    }

    func rebuildLegend(for model: CCTGProfitChartModel) {
        legendStack.arrangedSubviews.forEach {
            legendStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        if let title = model.primaryLegend {
            legendStack.addArrangedSubview(makeLegendItem(title: title, color: .appColor(.cl_FF7921)))
        }
        if let title = model.comparisonLegend {
            legendStack.addArrangedSubview(makeLegendItem(title: title, color: UIColor(hex: "#2020A6")))
        }
        let showsLegend = model.showsLegend
        legendStack.isHidden = !showsLegend
        if showsLegend {
            axisBottomConstraint?.deactivate()
            legendBottomConstraint?.activate()
        } else {
            legendBottomConstraint?.deactivate()
            axisBottomConstraint?.activate()
        }
    }

    func makeLegendItem(title: String, color: UIColor) -> UIView {
        let dot = UIView()
        dot.backgroundColor = color
        dot.layer.cornerRadius = 2
        dot.snp.makeConstraints { $0.size.equalTo(8) }
        let label = UILabel()
        label.font = .sfProDisplayRegular(12)
        label.textColor = .appColor(.cl_201D0F)
        label.text = title
        let row = UIStackView(arrangedSubviews: [dot, label])
        row.axis = .horizontal
        row.spacing = 6
        row.alignment = .center
        return row
    }

    func placeAnnotations() {
        guard let model, chartView.bounds.width > 0, !model.points.isEmpty else { return }
        let transformer = chartView.getTransformer(forAxis: .left)
        let contentBottom = chartView.viewPortHandler.contentBottom

        let plot = chartView.viewPortHandler.contentRect
        let pitch = plot.width / columnSpan(for: model)
        for (index, point) in model.points.enumerated() where index < valueTags.count {
            let pixel = transformer.pixelForValues(x: Double(index + 1), y: point.profit)
            place(valueTags[index], at: pixel, above: true)
            if index + 1 < axisLabels.count {
                placeAxisLabel(
                    axisLabels[index + 1],
                    centerX: plot.minX + CGFloat(index + 1) / columnSpan(for: model) * plot.width,
                    maxWidth: pitch - 4
                )
            }
        }
        if let caption = axisLabels.first {
            let firstLabelStart = plot.minX + pitch - 22
            caption.frame = CGRect(
                x: plot.minX,
                y: 0,
                width: max(firstLabelStart - plot.minX - 6, 28),
                height: axisHost.bounds.height
            )
        }
        valueTags.forEach { overlay.bringSubviewToFront($0) }

        dashedLine.path = nil
        if let index = model.calloutIndex, let profit = model.calloutProfit, valueTags.count > model.points.count {
            let pixel = transformer.pixelForValues(x: Double(index + 1), y: profit)
            place(valueTags[model.points.count], at: pixel, above: true)
            if let dot = markerDots.first {
                dot.frame = CGRect(x: pixel.x - 4, y: pixel.y - 4, width: 8, height: 8)
            }
            let path = UIBezierPath()
            path.move(to: CGPoint(x: pixel.x, y: pixel.y + 6))
            path.addLine(to: CGPoint(x: pixel.x, y: contentBottom))
            dashedLine.path = path.cgPath
        }

        if model.comparisonProfits.count == model.points.count, let last = model.comparisonProfits.indices.last {
            let pixel = transformer.pixelForValues(x: Double(last + 1), y: min(model.comparisonProfits[last], model.points[last].profit * 0.85))
            let dot = model.calloutIndex == nil ? markerDots.first : markerDots.last
            dot?.frame = CGRect(x: pixel.x - 4, y: pixel.y - 4, width: 8, height: 8)
        }
    }

    func place(_ label: CCTGChartTagLabel, at pixel: CGPoint, above: Bool) {
        label.sizeToFit()
        let width = label.bounds.width
        let height = label.bounds.height
        var x = pixel.x - width / 2
        x = min(max(0, x), overlay.bounds.width - width)
        let y = above ? pixel.y - height - 8 : pixel.y + 8
        label.frame = CGRect(x: x, y: max(0, y), width: width, height: height)
    }

    func placeAxisLabel(_ label: UILabel, centerX: CGFloat, maxWidth: CGFloat) {
        let fit = label.sizeThatFits(CGSize(width: maxWidth, height: axisHost.bounds.height))
        let width = min(maxWidth, ceil(fit.width))
        var origin = centerX - width / 2
        origin = min(max(0, origin), max(0, axisHost.bounds.width - width))
        label.frame = CGRect(x: origin, y: 0, width: width, height: axisHost.bounds.height)
    }

    static func signed(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        let text = formatter.string(from: NSNumber(value: value)) ?? "0"
        return "+\(text)"
    }
}

private final class CCTGChartTagLabel: UILabel {
    var contentInsets: UIEdgeInsets = .zero

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + contentInsets.left + contentInsets.right,
            height: size.height + contentInsets.top + contentInsets.bottom
        )
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        let fit = super.sizeThatFits(size)
        return CGSize(
            width: fit.width + contentInsets.left + contentInsets.right,
            height: fit.height + contentInsets.top + contentInsets.bottom
        )
    }
}
