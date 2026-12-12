import UIKit

protocol CCTGIntroPageNavigator {
    func pop()
    func goToMCCTG()
    func goToProfitEstimate()
}

final class CCTGIntroPageNavigatorImpl {
    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }
}

extension CCTGIntroPageNavigatorImpl: CCTGIntroPageNavigator {
    
    func pop() {
        navigationController?.popViewController(animated: true)
    }
    
    func goToMCCTG() {
        CCTGBuilder.MCCTG.build(with: navigationController)
    }

    func goToProfitEstimate() {
        CCTGBuilder.ProfitEstimate.build(with: navigationController)
    }
}
