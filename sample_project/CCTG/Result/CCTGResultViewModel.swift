//
//  CCTGResultViewModel.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import RxSwift
import RxCocoa

final class CCTGResultViewModel: BaseViewModel {
    private let useCase: CCTGResultUseCase
    private let navigator: CCTGResultNavigator

    init(useCase: CCTGResultUseCase, navigator: CCTGResultNavigator) {
        self.useCase = useCase
        self.navigator = navigator
    }

    func transform(input: Input) -> Output {
        let finish = input.finishAction.do(onNext: { [weak self] in
            self?.navigator.finish()
        })
        let close = input.closeAction.do(onNext: { [weak self] in
            self?.navigator.finish()
        })
        let detail = input.detailAction.do(onNext: { [weak self] in
            self?.navigator.viewDetail()
        })
        return Output(
            receipt: .just(useCase.receipt()),
            void: .merge(finish, close, detail)
        )
    }
}

extension CCTGResultViewModel {
    struct Input {
        var closeAction: Driver<Void>
        var detailAction: Driver<Void>
        var finishAction: Driver<Void>
    }

    struct Output {
        var receipt: Driver<CCTGPurchaseReceipt>
        var void: Driver<Void>
    }
}
