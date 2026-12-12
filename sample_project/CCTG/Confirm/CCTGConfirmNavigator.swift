//
//  CCTGConfirmNavigator.swift
//  SHB SAHA
//
//  Created by sp7 on 25/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit

protocol CCTGConfirmNavigator {
    func pop()
    func dismiss()
    func submit(order: CCTGPurchaseOrder)
}

final class CCTGConfirmNavigatorImpl: CCTGConfirmNavigator {
    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }

    func pop() {
        navigationController?.popViewController(animated: true)
    }

    func dismiss() {
        navigationController?.dismiss(animated: true)
    }

    func submit(order: CCTGPurchaseOrder) {
        CCTGBuilder.Term.build(with: navigationController, order: order, kind: .terms)
    }
}
