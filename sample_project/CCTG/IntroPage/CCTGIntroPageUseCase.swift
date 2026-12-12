import RxSwift
import UIKit

protocol CCTGIntroPageUseCase {
    func fetchProductIntroItems() -> Observable<[CCTGProductIntroduceItem]>
    func fetchFAQItems() -> Observable<[CCTGFAQItem]>
    func fetchProfitPreviewChart() -> Observable<CCTGProfitChartModel>
}

final class CCTGIntroPageUseCaseImpl {
    private let repository: CCTGRepositoryProtocol

    init(repository: CCTGRepositoryProtocol = CCTGRepository()) {
        self.repository = repository
    }
}

extension CCTGIntroPageUseCaseImpl: CCTGIntroPageUseCase {
    func fetchProductIntroItems() -> Observable<[CCTGProductIntroduceItem]> {
        repository.getProductIntroduce()
            .map { items in
                items.map(Self.makeItem)
            }
    }

    func fetchProfitPreviewChart() -> Observable<CCTGProfitChartModel> {
        let points = [
            CCTGProfitChartPoint(title: "15 ngày", subtitle: nil, profit: 197_260),
            CCTGProfitChartPoint(title: "30 ngày", subtitle: nil, profit: 569_041),
            CCTGProfitChartPoint(title: "60 ngày", subtitle: nil, profit: 1_172_055),
            CCTGProfitChartPoint(title: "90 ngày", subtitle: nil, profit: 1_772_585),
            CCTGProfitChartPoint(title: "120 ngày", subtitle: nil, profit: 3_780_822)
        ]
        let comparison = [80_000.0, 160_000, 320_000, 480_000, 640_000]
        let model = CCTGProfitChartModel(
            axisCaption: "Thời gian",
            points: points,
            comparisonProfits: comparison,
            emphasizedIndex: points.count - 1,
            calloutIndex: nil,
            calloutProfit: nil,
            primaryLegend: "Tiền gửi Sinh Lộc Cố Định",
            comparisonLegend: "Tiết kiệm rút gốc linh hoạt online"
        )
        return .just(model)
    }

    func fetchFAQItems() -> Observable<[CCTGFAQItem]> {
        repository.getFAQ()
            .map { items in
                items.map { CCTGFAQItem(question: $0.question, answer: $0.answer) }
            }
    }

    private static func makeItem(_ dto: CCTGProductIntroduceDTO) -> CCTGProductIntroduceItem {
        let lines = dto.lines.map { line in
            (
                line.text,
                line.isHighlighted ? UIFont.sfProDisplaySemibold(14) : UIFont.sfProDisplayRegular(14)
            )
        }
        return CCTGProductIntroduceItem(
            image: dto.imageName.flatMap { UIImage(named: $0) },
            text: introduceText(lines)
        )
    }

    private static func introduceText(_ lines: [(String, UIFont)]) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.lineSpacing = 2
        let result = NSMutableAttributedString()
        for (index, line) in lines.enumerated() {
            if index > 0 {
                result.append(NSAttributedString(string: "\n"))
            }
            result.append(NSAttributedString(string: line.0, attributes: [
                .font: line.1,
                .foregroundColor: UIColor.appColor(.cl_201D0F),
                .paragraphStyle: paragraph
            ]))
        }
        return result
    }
}
