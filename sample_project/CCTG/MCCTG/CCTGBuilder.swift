//
//  CCTGBuilder.swift
//  SHB SAHA
//
//  Created by sp7 on 10/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit

enum CCTGBuilder {
    
    // MARK: MCCTG
    enum MCCTG {
        static func build(with navigation: UINavigationController?) {
            guard let navigation else { return }
            
            let navigator = MCCTGNavigatorImpl(navigationController: navigation)
            let repository = CCTGRepository()
            let useCase = MCCTGUseCaseImpl(repository: repository, navigator: navigator)
            let viewModel = MCCTGViewModel(useCase: useCase, navigator: navigator)
            
            let vc = MCCTGController(viewModel: viewModel, navigator: navigator)
            navigation.pushViewController(vc, animated: true)
        }
    }

    enum Confirm {
        static func build(with navigation: UINavigationController?, content: CCTGConfirmContent) {
            guard let navigation else { return }
            let navigator = CCTGConfirmNavigatorImpl(navigationController: navigation)
            let useCase = CCTGConfirmUseCaseImpl()
            let viewModel = CCTGConfirmViewModel(content: content, useCase: useCase, navigator: navigator)
            let controller = CCTGConfirmController(viewModel: viewModel)
            navigation.pushViewController(controller, animated: true)
        }
    }

    enum Term {
        static func build(with navigation: UINavigationController?, order: CCTGPurchaseOrder, kind: CCTGTermKind) {
            guard let navigation else { return }
            let navigator = CCTGTermNavigatorImpl(navigationController: navigation)
            let useCase = CCTGTermUseCaseImpl(repository: CCTGRepository())
            let viewModel = CCTGTermViewModel(kind: kind, order: order, useCase: useCase, navigator: navigator)
            let controller = CCTGTermController(viewModel: viewModel)
            navigation.pushViewController(controller, animated: true)
        }
    }

    enum Result {
        static func build(with navigation: UINavigationController?, receipt: CCTGPurchaseReceipt) {
            guard let navigation else { return }
            let navigator = CCTGResultNavigatorImpl(navigationController: navigation)
            let useCase = CCTGResultUseCaseImpl(receipt: receipt)
            let viewModel = CCTGResultViewModel(useCase: useCase, navigator: navigator)
            let controller = CCTGResultController(viewModel: viewModel)
            navigation.pushViewController(controller, animated: true)
        }
    }

    enum ProfitEstimate {
        static func build(with navigation: UINavigationController?) {
            guard let navigation else { return }
            let navigator = CCTGProfitEstimateNavigatorImpl(navigationController: navigation)
            let useCase = CCTGProfitEstimateUseCaseImpl()
            let viewModel = CCTGProfitEstimateViewModel(useCase: useCase, navigator: navigator)
            let controller = CCTGProfitEstimateController(viewModel: viewModel, navigator: navigator)
            navigation.pushViewController(controller, animated: true)
        }
    }
}
