//
//  CCTGTermNavigator.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa

protocol CCTGTermNavigator: AnyObject {
    func pop()
    func close()
    func toContract(order: CCTGPurchaseOrder)
    func verifyOTP(transactionId: String) -> Observable<String>
    var retryOTP: Observable<Void> { get }
    func toResult(_ receipt: CCTGPurchaseReceipt)
}

final class CCTGTermNavigatorImpl: CCTGTermNavigator {
    private weak var navigationController: UINavigationController?
    private let completedOTP = PublishSubject<String>()
    private let retryOTPRelay = PublishRelay<Void>()
    private var smartOTP: SHBSmartOTP?

    var retryOTP: Observable<Void> { retryOTPRelay.asObservable() }

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }

    func pop() {
        navigationController?.popViewController(animated: true)
    }

    func close() {
        navigationController?.popToRootViewController(animated: true)
    }

    func toContract(order: CCTGPurchaseOrder) {
        CCTGBuilder.Term.build(with: navigationController, order: order, kind: .contract)
    }

    func verifyOTP(transactionId: String) -> Observable<String> {
        Observable.create { [weak self] observer in
            guard let self else {
                observer.onCompleted()
                return Disposables.create()
            }
            self.otpObserver = observer
            self.smartOTP = SHBSmartOTP(withTransactionId: transactionId, delegate: self)
            return Disposables.create { [weak self] in
                self?.smartOTP = nil
            }
        }
    }

    func toResult(_ receipt: CCTGPurchaseReceipt) {
        CCTGBuilder.Result.build(with: navigationController, receipt: receipt)
    }

    private var otpObserver: AnyObserver<String>?
}

extension CCTGTermNavigatorImpl: SHBSmartOTPDelegate {
    func onRetry() {
        retryOTPRelay.accept(())
    }

    func onCompleted(otp: String) {
        otpObserver?.onNext(otp)
        otpObserver?.onCompleted()
        otpObserver = nil
    }
}
