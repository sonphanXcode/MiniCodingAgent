//
//  CCTGResultUseCase.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation

protocol CCTGResultUseCase {
    func receipt() -> CCTGPurchaseReceipt
}

final class CCTGResultUseCaseImpl: CCTGResultUseCase {
    private let purchaseReceipt: CCTGPurchaseReceipt

    init(receipt: CCTGPurchaseReceipt) {
        self.purchaseReceipt = receipt
    }

    func receipt() -> CCTGPurchaseReceipt {
        purchaseReceipt
    }
}
