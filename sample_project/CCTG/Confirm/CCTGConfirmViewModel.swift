//
//  CCTGConfirmViewModel.swift
//  SHB SAHA
//
//  Created by sp7 on 25/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import RxSwift
import RxCocoa

final class CCTGConfirmViewModel: BaseViewModel {
    private let content: CCTGConfirmContent
    private let useCase: CCTGConfirmUseCase
    private let navigator: CCTGConfirmNavigator

    init(content: CCTGConfirmContent, useCase: CCTGConfirmUseCase, navigator: CCTGConfirmNavigator) {
        self.content = content
        self.useCase = useCase
        self.navigator = navigator
    }

    func transform(input: Input) -> Output {
        let back = input.backAction.do(onNext: { [weak self] in
            self?.navigator.pop()
        })
        let dismiss = input.dismissAction.do(onNext: { [weak self] in
            self?.navigator.dismiss()
        })
        let submit = input.continueAction
            .withLatestFrom(input.referralCode)
            .do(onNext: { [weak self] code in
                guard let self else { return }
                self.navigator.submit(order: CCTGPurchaseOrder(content: self.content, referralCode: code))
            })
            .map { _ in () }

        let referrerName = input.referralCode
            .map { [useCase] code in
                useCase.lookupReferrer(code: code)
            }

        return Output(
            content: .just(content),
            referrerName: referrerName,
            void: .merge(back, dismiss, submit)
        )
    }
}

extension CCTGConfirmViewModel {
    struct Input {
        var referralCode: Driver<String>
        var backAction: Driver<Void>
        var dismissAction: Driver<Void>
        var continueAction: Driver<Void>
    }

    struct Output {
        var content: Driver<CCTGConfirmContent>
        var referrerName: Driver<String?>
        var void: Driver<Void>
    }
}
