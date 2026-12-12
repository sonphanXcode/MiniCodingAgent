import RxSwift
import RxCocoa

final class CCTGIntroPageViewModel: BaseViewModel {
    private let useCase: CCTGIntroPageUseCase
    private let navigator: CCTGIntroPageNavigator

    init(useCase: CCTGIntroPageUseCase,
         navigator: CCTGIntroPageNavigator) {
        self.useCase = useCase
        self.navigator = navigator
    }

    func transform(input: Input) -> Output {
        
        let productIntroduceItem = input.viewDidload.flatMapLatest { [weak self] _ -> Driver<[CCTGProductIntroduceItem]> in
            guard let self else { return .empty() }
            return self.useCase.fetchProductIntroItems()
                .trackActivity(self.loading)
                .asDriverOnErrorJustComplete()
        }

        let profitChart = input.viewDidload.flatMapLatest { [weak self] _ -> Driver<CCTGProfitChartModel> in
            guard let self else { return .empty() }
            return self.useCase.fetchProfitPreviewChart()
                .asDriverOnErrorJustComplete()
        }

        let faqItems = input.viewDidload.flatMapLatest { [weak self] _ -> Driver<[CCTGFAQItem]> in
            guard let self else { return .empty() }
            return self.useCase.fetchFAQItems()
                .trackActivity(self.loading)
                .asDriverOnErrorJustComplete()
        }
        
        let headerBack = input.headerBackAction
            .do(onNext: {
                self.navigator.pop()
            })
        
        let nextAction = input.nextAction.do(onNext: {
            self.navigator.goToMCCTG()
        })

        let openEstimate = input.profitChartTap.do(onNext: { [weak self] in
            self?.navigator.goToProfitEstimate()
        })
        
        return Output(
            productIntroduceItem: productIntroduceItem,
            faqItems: faqItems,
            profitChart: profitChart,
            void: .merge(headerBack, nextAction, openEstimate)
        )
    }
}

extension CCTGIntroPageViewModel {
    struct Input {
        var viewDidload: Driver<Void>
        var headerBackAction: Driver<Void>
        var nextAction: Driver<Void>
        var profitChartTap: Driver<Void>
    }

    struct Output {
        var productIntroduceItem: Driver<[CCTGProductIntroduceItem]>
        var faqItems: Driver<[CCTGFAQItem]>
        var profitChart: Driver<CCTGProfitChartModel>
        var void: Driver<Void>
    }
}
