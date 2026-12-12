//
//  CCTGProfitEstimateViewModel.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import RxSwift
import RxCocoa

final class CCTGProfitEstimateViewModel: BaseViewModel {
    private let useCase: CCTGProfitEstimateUseCase
    private let navigator: CCTGProfitEstimateNavigator
    private let amountDigits: BehaviorRelay<String>
    private let maturityDate: BehaviorRelay<Date?>

    init(useCase: CCTGProfitEstimateUseCase, navigator: CCTGProfitEstimateNavigator) {
        self.useCase = useCase
        self.navigator = navigator
        amountDigits = BehaviorRelay(value: useCase.defaultAmountDigits())
        maturityDate = BehaviorRelay(value: useCase.defaultMaturityDate())
    }

    func transform(input: Input) -> Output {
        let applyAmount = input.amountDigits
            .do(onNext: { [weak self] digits in
                self?.amountDigits.accept(digits)
            })
            .map { _ in () }

        let applyDate = input.maturityDateSelected
            .do(onNext: { [weak self] date in
                self?.maturityDate.accept(date)
            })
            .map { _ in () }

        let back = input.backAction.do(onNext: { [weak self] in
            self?.navigator.pop()
        })
        let learnMore = input.learnMoreAction.do(onNext: { [weak self] in
            self?.navigator.pop()
        })
        let buy = input.buyAction.do(onNext: { [weak self] in
            self?.navigator.goToBuy()
        })

        let result = Driver.combineLatest(amountDigits.asDriver(), maturityDate.asDriver())
            .map { [useCase] digits, date in
                useCase.estimate(amountDigits: digits, maturityDate: date)
            }

        let presentCalendar = input.dateTap.compactMap { [weak self] _ -> MCCTGCalendarConfig? in
            guard let self else { return nil }
            return self.useCase.makeCalendarConfig(selectedDate: self.maturityDate.value)
        }

        return Output(
            result: result,
            presentCalendar: presentCalendar,
            void: .merge(applyAmount, applyDate, back, learnMore, buy)
        )
    }
}

extension CCTGProfitEstimateViewModel {
    struct Input {
        var amountDigits: Driver<String>
        var dateTap: Driver<Void>
        var maturityDateSelected: Driver<Date>
        var backAction: Driver<Void>
        var learnMoreAction: Driver<Void>
        var buyAction: Driver<Void>
    }

    struct Output {
        var result: Driver<CCTGProfitEstimateResult>
        var presentCalendar: Driver<MCCTGCalendarConfig>
        var void: Driver<Void>
    }
}
