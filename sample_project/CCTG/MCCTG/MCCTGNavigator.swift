import UIKit
import RxSwift
import RxCocoa

protocol MCCTGNavigator {
    func pop()
    func dismiss()
    func goTo()
    func goToConfirm(_ content: CCTGConfirmContent)
    func presentCalendar(config: MCCTGCalendarConfig, onSelect: @escaping (Date) -> Void)
}

final class MCCTGNavigatorImpl {
    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController?) {
        self.navigationController = navigationController
    }
}

extension MCCTGNavigatorImpl: MCCTGNavigator {
    func pop() {
        navigationController?.popViewController(animated: true)
    }
    
    func dismiss() {
        navigationController?.dismiss(animated: true)
    }
    
    func goTo() {
        //TODO: - implement navigation logic
    }

    func goToConfirm(_ content: CCTGConfirmContent) {
        CCTGBuilder.Confirm.build(with: navigationController, content: content)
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
