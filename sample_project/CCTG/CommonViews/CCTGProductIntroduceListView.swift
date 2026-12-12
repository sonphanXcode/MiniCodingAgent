//
//  CCTGProductIntroduceListView.swift
//  SHB SAHA
//

import UIKit
import SnapKit
import RxSwift
import RxCocoa

struct CCTGProductIntroduceItem {
    let image: UIImage?
    let imageHeight: CGFloat
    let text: NSAttributedString

    init(image: UIImage? = nil,
         imageHeight: CGFloat = 24,
         text: NSAttributedString) {
        self.image = image
        self.imageHeight = imageHeight
        self.text = text
    }

    init(image: UIImage? = nil,
         imageHeight: CGFloat = 24,
         text: String,
         font: UIFont = .sfProDisplayRegular(14),
         color: UIColor = .appColor(.cl_201D0F),
         alignment: NSTextAlignment = .center) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        self.image = image
        self.imageHeight = imageHeight
        self.text = NSAttributedString(string: text, attributes: [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ])
    }
}

/// Equal-width wrapping grid. Up to `maxItemsPerRow` items share one row.
/// A short last row keeps that same item width and stays leading-aligned.
/// One or two items fill the row instead of leaving empty columns.
final class CCTGProductIntroduceListView: UIView {

    var maxItemsPerRow = 3 { didSet { applyLayoutConfig() } }
    var itemSpacing: CGFloat = 20 { didSet { applyLayoutConfig() } }
    var lineSpacing: CGFloat = 20 { didSet { applyLayoutConfig() } }
    var contentInsets = UIEdgeInsets.zero { didSet { applyLayoutConfig() } }

    private let gridLayout = CCTGEqualWidthGridLayout()
    private let measuringLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        return label
    }()
    private var items: [CCTGProductIntroduceItem] = []
    private var heightConstraint: Constraint?
    private var appliedHeight: CGFloat = -1
    private var laidOutWidth: CGFloat = 0

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: gridLayout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.dataSource = self
        collectionView.register(
            CCTGProductIntroduceCell.self,
            forCellWithReuseIdentifier: CCTGProductIntroduceCell.reuseID
        )
        return collectionView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        gridLayout.delegate = self
        addSubview(collectionView)
        collectionView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            heightConstraint = $0.height.equalTo(0).constraint
        }
        applyLayoutConfig()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateHeightIfNeeded()
    }

    func configure(items: [CCTGProductIntroduceItem]) {
        self.items = items
        isHidden = items.isEmpty
        collectionView.reloadData()
        gridLayout.invalidateLayout()
        appliedHeight = -1
        laidOutWidth = 0
        setNeedsLayout()
    }

    private func applyLayoutConfig() {
        gridLayout.maxItemsPerRow = max(maxItemsPerRow, 1)
        gridLayout.itemSpacing = itemSpacing
        gridLayout.lineSpacing = lineSpacing
        gridLayout.contentInsets = contentInsets
        gridLayout.invalidateLayout()
        appliedHeight = -1
        laidOutWidth = 0
        setNeedsLayout()
    }

    private func updateHeightIfNeeded() {
        guard bounds.width > 0, collectionView.bounds.width > 0 else { return }
        let widthChanged = abs(collectionView.bounds.width - laidOutWidth) > 0.5
        guard widthChanged || appliedHeight < 0 else { return }

        collectionView.collectionViewLayout.invalidateLayout()
        collectionView.layoutIfNeeded()

        let height = gridLayout.collectionViewContentSize.height
        if !items.isEmpty && height <= 0 { return }
        laidOutWidth = collectionView.bounds.width
        guard abs(height - appliedHeight) > 0.5 else { return }
        appliedHeight = height
        heightConstraint?.update(offset: height)
    }

    private func height(for item: CCTGProductIntroduceItem, width: CGFloat) -> CGFloat {
        measuringLabel.attributedText = item.text
        let textHeight = ceil(measuringLabel.sizeThatFits(
            CGSize(width: width, height: .greatestFiniteMagnitude)
        ).height)
        guard item.image != nil else { return textHeight }
        return item.imageHeight + CCTGProductIntroduceCell.imageTextSpacing + textHeight
    }
}

extension CCTGProductIntroduceListView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: CCTGProductIntroduceCell.reuseID,
            for: indexPath
        ) as? CCTGProductIntroduceCell else { return UICollectionViewCell() }
        cell.configure(items[indexPath.item])
        return cell
    }
}

extension CCTGProductIntroduceListView: CCTGEqualWidthGridLayoutDelegate {
    func gridLayout(_ layout: CCTGEqualWidthGridLayout,
                    heightForItemAt indexPath: IndexPath,
                    width: CGFloat) -> CGFloat {
        guard items.indices.contains(indexPath.item) else { return 0 }
        return height(for: items[indexPath.item], width: width)
    }
}

protocol CCTGEqualWidthGridLayoutDelegate: AnyObject {
    func gridLayout(_ layout: CCTGEqualWidthGridLayout,
                    heightForItemAt indexPath: IndexPath,
                    width: CGFloat) -> CGFloat
}

final class CCTGEqualWidthGridLayout: UICollectionViewLayout {
    weak var delegate: CCTGEqualWidthGridLayoutDelegate?
    var maxItemsPerRow = 3
    var itemSpacing: CGFloat = 20
    var lineSpacing: CGFloat = 20
    var contentInsets = UIEdgeInsets.zero

    private var cache: [UICollectionViewLayoutAttributes] = []
    private var contentHeight: CGFloat = 0

    override func prepare() {
        super.prepare()
        cache.removeAll()
        contentHeight = 0

        guard let collectionView else { return }
        let itemCount = collectionView.numberOfItems(inSection: 0)
        let availableWidth = collectionView.bounds.width - contentInsets.left - contentInsets.right
        guard itemCount > 0, availableWidth > 0 else { return }

        let columnsPerRow = max(maxItemsPerRow, 1)
        let columnCount = itemCount > columnsPerRow ? columnsPerRow : itemCount
        let itemWidth = (availableWidth - itemSpacing * CGFloat(columnCount - 1)) / CGFloat(columnCount)

        var originY = contentInsets.top
        var itemIndex = 0
        while itemIndex < itemCount {
            let itemsInRow = min(columnCount, itemCount - itemIndex)
            var rowHeight: CGFloat = 0
            for column in 0..<itemsInRow {
                let indexPath = IndexPath(item: itemIndex, section: 0)
                let itemHeight = delegate?.gridLayout(self, heightForItemAt: indexPath, width: itemWidth) ?? 0
                let attributes = UICollectionViewLayoutAttributes(forCellWith: indexPath)
                attributes.frame = CGRect(
                    x: contentInsets.left + CGFloat(column) * (itemWidth + itemSpacing),
                    y: originY,
                    width: itemWidth,
                    height: itemHeight
                )
                cache.append(attributes)
                rowHeight = max(rowHeight, itemHeight)
                itemIndex += 1
            }
            originY += rowHeight + lineSpacing
        }
        contentHeight = max(0, originY - lineSpacing + contentInsets.bottom)
    }

    override var collectionViewContentSize: CGSize {
        CGSize(width: collectionView?.bounds.width ?? 0, height: contentHeight)
    }

    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        cache.filter { $0.frame.intersects(rect) }
    }

    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        cache.first { $0.indexPath == indexPath }
    }

    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        newBounds.width != collectionView?.bounds.width
    }
}

final class CCTGProductIntroduceCell: UICollectionViewCell {
    static let reuseID = "CCTGProductIntroduceCell"
    static let imageTextSpacing: CGFloat = 8

    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let textLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        return label
    }()

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = CCTGProductIntroduceCell.imageTextSpacing
        return stackView
    }()

    private var imageHeightConstraint: Constraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.addSubview(stackView)
        stackView.addArrangedSubview(iconImageView)
        stackView.addArrangedSubview(textLabel)
        stackView.snp.makeConstraints { $0.edges.equalToSuperview() }
        textLabel.snp.makeConstraints { $0.width.equalTo(stackView) }
        iconImageView.snp.makeConstraints {
            imageHeightConstraint = $0.height.equalTo(24).constraint
            $0.width.equalTo(iconImageView.snp.height)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconImageView.image = nil
        textLabel.attributedText = nil
    }

    func configure(_ item: CCTGProductIntroduceItem) {
        textLabel.attributedText = item.text
        iconImageView.image = item.image
        iconImageView.isHidden = item.image == nil
        imageHeightConstraint?.update(offset: item.imageHeight)
    }
}

extension Reactive where Base: CCTGProductIntroduceListView {
    var productIntroItems: Binder<[CCTGProductIntroduceItem]> {
        Binder(self.base) { view, productIntroItems in
            view.configure(items: productIntroItems)
        }
    }
}
