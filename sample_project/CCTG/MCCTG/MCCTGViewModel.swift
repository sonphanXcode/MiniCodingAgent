import RxSwift
import PanModal
import RxCocoa

final class MCCTGViewModel: BaseViewModel {
    private let useCase: MCCTGUseCase
    private let navigator: MCCTGNavigator
    var session: MCCTGSessionData

    private let selectedHoldingDate: BehaviorRelay<Date?>

    init(useCase: MCCTGUseCase,
         navigator: MCCTGNavigator) {
        self.useCase = useCase
        self.navigator = navigator
        let session = useCase.createMCCTGSessionInput()
        self.session = session
        selectedHoldingDate = BehaviorRelay(value: session.holdingDate)
    }

    func transform(input: Input) -> Output {
        
        let backActionHandle = input.backAction.do(onNext: {
            self.navigator.pop()
        })
        
        let dismissActionHandle = input.dismissAction.do(onNext: {
            self.navigator.dismiss()
        })
        
        let amountState = input.amountText
            .map { [weak self] text -> CCTGAmountValidation in
                guard let self else { return .empty }
                return self.useCase.validateAmount(text: text, session: self.session)
            }
            .startWith(useCase.validateAmount(text: "", session: session))
        
        let continueActionHandle = input.continueAction
            .withLatestFrom(Driver.combineLatest(input.amountText, selectedHoldingDate.asDriver()))
            .compactMap { [weak self] amountText, date -> CCTGConfirmContent? in
                guard let self, let date else { return nil }
                return self.useCase.makeConfirmContent(
                    amountText: amountText,
                    holdingDate: date,
                    session: self.session
                )
            }
            .do(onNext: { [weak self] content in
                self?.navigator.goToConfirm(content)
            })
            .map { _ in () }

        let applyHoldingDate = input.holdingDateSelected
            .do(onNext: { [weak self] date in
                guard let self else { return }
                self.selectedHoldingDate.accept(date)
                self.session.holdingDate = date
            })
            .map { _ in () }

        let holdingDateText = selectedHoldingDate
            .asDriver()
            .map { [useCase] date -> (String, Bool) in
                guard let date else { return (useCase.holdingDatePlaceholder(), true) }
                return (useCase.formatHoldingDate(date), false)
            }

        let holdingPeriodText = selectedHoldingDate
            .asDriver()
            .map { [useCase] date -> String? in
                guard let date else { return nil }
                return useCase.makeHoldingPeriodText(until: date)
            }

        let presentCalendar = input.holdingDateTap
            .compactMap { [weak self] _ -> MCCTGCalendarConfig? in
                guard let self else { return nil }
                return self.useCase.makeCalendarConfig(selectedDate: self.selectedHoldingDate.value)
            }

        let yieldPreview = Driver.combineLatest(input.amountText, selectedHoldingDate.asDriver())
            .map { [useCase] amountText, date in
                useCase.makeYieldPreview(amountText: amountText, holdingDate: date)
            }

        let canContinue = Driver.combineLatest(amountState, selectedHoldingDate.asDriver())
            .map { state, date in
                state.isContinueEnabled && date != nil
            }
        
        return Output(
            session: .just(session),
            amountState: amountState,
            holdingDateText: holdingDateText,
            holdingPeriodText: holdingPeriodText,
            presentCalendar: presentCalendar,
            yieldPreview: yieldPreview,
            canContinue: canContinue,
            void: .merge(backActionHandle, dismissActionHandle, continueActionHandle, applyHoldingDate)
        )
    }
    
    func showAccountListBtmSheet() {
        
    }
}

extension MCCTGViewModel {
    struct Input {
        var viewDidload: Driver<Void>
        var backAction: Driver<Void>
        var dismissAction: Driver<Void>
        var amountText: Driver<String>
        var continueAction: Driver<Void>
        var holdingDateTap: Driver<Void>
        var holdingDateSelected: Driver<Date>
    }

    struct Output {
        let session: Driver<MCCTGSessionData>
        let amountState: Driver<CCTGAmountValidation>
        let holdingDateText: Driver<(String, Bool)>
        let holdingPeriodText: Driver<String?>
        let presentCalendar: Driver<MCCTGCalendarConfig>
        let yieldPreview: Driver<MCCTGYieldPreview>
        let canContinue: Driver<Bool>
        var void: Driver<Void>
    }
}
