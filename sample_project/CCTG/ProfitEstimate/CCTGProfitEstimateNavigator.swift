//
//  CCTGProfitEstimateNavigator.swift
//  SHB SAHA
//
//  Created by sp7 on 18/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import RxSwift
import RxCocoa

protocol CCTGProfitEstimateNavigator {
    func pop()
    func goToBuy()
    func presentCalendar(config: MCCTGCalendarConfig, onSelect: @escaping (Date) -> Void)
}

final class CCTGProfitEstimateNavigatorImpl: CCTGProfitEstimateNavigator {
    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }

    func pop() {
        navigationController?.popViewController(animated: true)
    }

    func goToBuy() {
        CCTGBuilder.MCCTG.build(with: navigationController)
    }

    func presentCalendar(config: MCCTGCalendarConfig, onSelect: @escaping (Date) -> Void) {
        let popup = MCCTGCalendarPopup(config: config)
        popup.confirm
            .take(1)
            .subscribe(onNext: { date in
                onSelect(date)
            })
            .disposed(by: popup.disposeBag)
        navigationController?.presentPanModal(popup)
    }
}
