//
//  CCTGResultNavigator.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit

protocol CCTGResultNavigator {
    func finish()
    func viewDetail()
}

final class CCTGResultNavigatorImpl: CCTGResultNavigator {
    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }

    func finish() {
        navigationController?.popToRootViewController(animated: true)
    }

    func viewDetail() {
        // The transaction-detail screen is not part of this flow yet.
    }
}
