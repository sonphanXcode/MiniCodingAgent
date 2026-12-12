//
//  CCTGTermViewModel.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import RxSwift
import RxCocoa

final class CCTGTermViewModel: BaseViewModel {
    private let kind: CCTGTermKind
    private let order: CCTGPurchaseOrder
    private let useCase: CCTGTermUseCase
    private let navigator: CCTGTermNavigator
    private let isCheckedRelay = BehaviorRelay<Bool>(value: false)
    private let showsConfirmationRelay = BehaviorRelay<Bool>(value: false)
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)

    init(kind: CCTGTermKind, order: CCTGPurchaseOrder, useCase: CCTGTermUseCase, navigator: CCTGTermNavigator) {
        self.kind = kind
        self.order = order
        self.useCase = useCase
        self.navigator = navigator
    }

    func transform(input: Input) -> Output {
        let back = input.backAction.do(onNext: { [weak self] in
            self?.navigator.pop()
        })
        let close = input.closeAction.do(onNext: { [weak self] in
            self?.navigator.close()
        })
        let document = input.load
            .flatMapLatest { [useCase, kind] _ in
                useCase.loadDocument(kind: kind).asDriver(onErrorJustReturn: "")
            }
        let reachedBottom = input.reachedBottom.do(onNext: { [weak self] in
            self?.showsConfirmationRelay.accept(true)
        })
        let toggle = input.toggleCheck.do(onNext: { [weak self] in
            guard let self else { return }
            self.isCheckedRelay.accept(!self.isCheckedRelay.value)
        })

        let openContract = input.continueAction
            .filter { [weak self] in
                guard let self else { return false }
                return self.kind == .terms && self.isCheckedRelay.value
            }
            .do(onNext: { [weak self] in
                guard let self else { return }
                self.navigator.toContract(order: self.order)
            })

        let purchaseTrigger = Driver.merge(
            input.continueAction.filter { [weak self] in
                guard let self else { return false }
                return self.kind == .contract && self.isCheckedRelay.value
            },
            navigator.retryOTP.asDriver(onErrorDriveWith: .empty())
        )
        let purchase = purchaseTrigger.flatMapLatest { [weak self] _ -> Driver<Void> in
            guard let self else { return .empty() }
            self.isLoadingRelay.accept(true)
            return self.useCase.createOtp(order: self.order)
                .do(onNext: { [weak self] _ in
                    self?.isLoadingRelay.accept(false)
                })
                .flatMap { [weak self] challenge -> Observable<CCTGPurchaseReceipt> in
                    guard let self else { return .empty() }
                    return self.navigator.verifyOTP(transactionId: challenge.transactionId)
                        .flatMap { [weak self] otp -> Observable<CCTGPurchaseReceipt> in
                            guard let self else { return .empty() }
                            self.isLoadingRelay.accept(true)
                            return self.useCase.submitPurchase(
                                order: self.order,
                                otp: otp,
                                transactionId: challenge.transactionId
                            )
                        }
                }
                .observe(on: MainScheduler.instance)
                .do(
                    onNext: { [weak self] receipt in
                        self?.isLoadingRelay.accept(false)
                        self?.navigator.toResult(receipt)
                    },
                    onError: { [weak self] _ in
                        self?.isLoadingRelay.accept(false)
                    },
                    onDispose: { [weak self] in
                        self?.isLoadingRelay.accept(false)
                    }
                )
                .map { _ in () }
                .asDriver(onErrorDriveWith: .empty())
        }

        let canContinue = Driver.combineLatest(isCheckedRelay.asDriver(), isLoadingRelay.asDriver())
            .map { isChecked, isLoading in isChecked && !isLoading }

        return Output(
            title: .just(kind == .terms ? "Điều khoản & Điều kiện" : "Hợp đồng"),
            buttonTitle: .just(kind == .terms ? "Tiếp tục" : "Đồng ý"),
            confirmationText: .just(kind == .terms
                ? "Tôi xác nhận đã đọc toàn bộ nội dung Điều khoản & Điều kiện và các cam kết trên."
                : "Tôi xác nhận đã đọc toàn bộ nội dung Hợp đồng đăng ký và sử dụng dịch vụ trên."),
            documentHTML: document,
            showsConfirmation: showsConfirmationRelay.asDriver(),
            isChecked: isCheckedRelay.asDriver(),
            isLoading: isLoadingRelay.asDriver(),
            canContinue: canContinue,
            void: .merge(back, close, reachedBottom.map { _ in () }, toggle.map { _ in () }, openContract.map { _ in () }, purchase)
        )
    }
}

extension CCTGTermViewModel {
    struct Input {
        var load: Driver<Void>
        var backAction: Driver<Void>
        var closeAction: Driver<Void>
        var reachedBottom: Driver<Void>
        var toggleCheck: Driver<Void>
        var continueAction: Driver<Void>
    }

    struct Output {
        var title: Driver<String>
        var buttonTitle: Driver<String>
        var confirmationText: Driver<String>
        var documentHTML: Driver<String>
        var showsConfirmation: Driver<Bool>
        var isChecked: Driver<Bool>
        var isLoading: Driver<Bool>
        var canContinue: Driver<Bool>
        var void: Driver<Void>
    }
}
