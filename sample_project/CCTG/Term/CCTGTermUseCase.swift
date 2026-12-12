//
//  CCTGTermUseCase.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation
import RxSwift

protocol CCTGTermUseCase {
    func loadDocument(kind: CCTGTermKind) -> Observable<String>
    func createOtp(order: CCTGPurchaseOrder) -> Observable<CCTGOtpChallenge>
    func submitPurchase(order: CCTGPurchaseOrder, otp: String, transactionId: String) -> Observable<CCTGPurchaseReceipt>
}

final class CCTGTermUseCaseImpl: CCTGTermUseCase {
    private let repository: CCTGRepositoryProtocol

    init(repository: CCTGRepositoryProtocol) {
        self.repository = repository
    }

    func loadDocument(kind: CCTGTermKind) -> Observable<String> {
        repository.fetchTermDocument(kind: kind)
    }

    func createOtp(order: CCTGPurchaseOrder) -> Observable<CCTGOtpChallenge> {
        repository.createPurchaseOtp(order: order)
    }

    func submitPurchase(order: CCTGPurchaseOrder, otp: String, transactionId: String) -> Observable<CCTGPurchaseReceipt> {
        repository.submitPurchase(order: order, otp: otp, transactionId: transactionId)
    }
}
