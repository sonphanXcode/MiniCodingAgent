//
//  CCTGTermController.swift
//  SHB SAHA
//
//  Created by sp7 on 26/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import UIKit
import WebKit
import SnapKit
import RxSwift
import RxCocoa

final class CCTGTermController: BaseViewController {
    private let viewModel: CCTGTermViewModel
    private let headerView = CCTGHeaderView()
    private let reachedBottomRelay = PublishRelay<Void>()
    private var wasAtBottom = false
    private let scrollBottomThreshold: CGFloat = 44
    private var idleWorkItem: DispatchWorkItem?
    private var scrollLink: CADisplayLink?
    private var scrollStart: CGFloat = 0
    private var scrollEnd: CGFloat = 0
    private var scrollStartTime: CFTimeInterval = 0
    private let scrollDuration: CFTimeInterval = 20
    private var isAutoScrolling = false

    private lazy var webView: WKWebView = {
        let view = WKWebView()
        view.scrollView.delegate = self
        view.navigationDelegate = self
        return view
    }()

    private let continueButton: UIButton = {
        let button = UIButton(type: .custom)
        button.titleLabel?.font = .sfProDisplaySemibold(18)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white, for: .disabled)
        button.layer.cornerRadius = 8
        button.clipsToBounds = true
        button.backgroundColor = .appColor(.cl_FF7921)
        button.setBackground(color: .appColor(.cl_FF7921), forState: .normal)
        button.setBackground(color: .appColor(.cl_E9E8E7), forState: .disabled)
        button.isEnabled = false
        return button
    }()

    private let confirmationView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .top
        stack.isLayoutMarginsRelativeArrangement = true
        stack.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        stack.backgroundColor = .appColor(.cl_F2F2F2)
        stack.isHidden = true
        return stack
    }()

    private let checkButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: "ic_checkbox_off_ekyc"), for: .normal)
        button.setImage(UIImage(named: "ic_checkbox_on_ekyc"), for: .selected)
        return button
    }()

    private let confirmLabel: UILabel = {
        let label = UILabel()
        label.font = .sfProDisplayRegular(14)
        label.textColor = .appColor(.cl_201D0F)
        label.numberOfLines = 0
        return label
    }()

    private let readMoreButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setTitle("Đọc tiếp", for: .normal)
        button.setTitleColor(.appColor(.cl_FF7921), for: .normal)
        button.titleLabel?.font = .sfProDisplayRegular(16)
        button.setImage(UIImage(named: "ic_double_arrow_down_ekyc"), for: .normal)
        return button
    }()

    private let readMoreView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        return view
    }()

    init(viewModel: CCTGTermViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        bindViewModel()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        stopAutoScroll()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .darkContent }
}

private extension CCTGTermController {
    func setupViews() {
        view.backgroundColor = .white
        setupCCTGHeader(headerView, title: nil)
        confirmationView.addArrangedSubview(checkButton)
        confirmationView.addArrangedSubview(confirmLabel)
        readMoreView.addSubview(readMoreButton)
        view.addSubview(webView)
        view.addSubview(confirmationView)
        view.addSubview(readMoreView)
        view.addSubview(continueButton)

        checkButton.snp.makeConstraints { $0.size.equalTo(24) }
        readMoreButton.snp.makeConstraints { $0.center.equalToSuperview() }
        webView.snp.makeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(8)
            make.bottom.equalTo(continueButton.snp.top).offset(-8)
        }
        readMoreView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(continueButton.snp.top)
            make.height.equalTo(72)
        }
        confirmationView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(continueButton.snp.top)
        }
        continueButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
            make.height.equalTo(48)
        }
    }

    func bindViewModel() {
        let input = CCTGTermViewModel.Input(
            load: .just(()),
            backAction: headerView.backButton.rx.tap.asDriver(),
            closeAction: headerView.xButton.rx.tap.asDriver(),
            reachedBottom: reachedBottomRelay.asDriver(onErrorDriveWith: .empty()),
            toggleCheck: checkButton.rx.tap.asDriver(),
            continueAction: continueButton.rx.tap.asDriver()
        )
        let output = viewModel.transform(input: input)
        output.title.drive(onNext: { [weak self] title in
            self?.headerView.config(title: title)
        }).disposed(by: disposeBag)
        output.buttonTitle.drive(onNext: { [weak self] title in
            self?.continueButton.setTitle(title, for: .normal)
        }).disposed(by: disposeBag)
        output.confirmationText.drive(confirmLabel.rx.text).disposed(by: disposeBag)
        output.documentHTML.drive(onNext: { [weak self] html in
            guard let self, !html.isEmpty else { return }
            self.wasAtBottom = false
            self.scheduleIdleTimer()
            self.webView.loadHTMLString(html, baseURL: nil)
        }).disposed(by: disposeBag)
        output.showsConfirmation.drive(onNext: { [weak self] isShown in
            self?.applyConfirmation(isShown)
        }).disposed(by: disposeBag)
        output.isChecked.drive(checkButton.rx.isSelected).disposed(by: disposeBag)
        output.canContinue.drive(continueButton.rx.isEnabled).disposed(by: disposeBag)
        output.isLoading.drive(onNext: { isLoading in
            isLoading ? Utils.activityStartAnimating() : Utils.activityStopAnimating()
        }).disposed(by: disposeBag)
        output.void.drive().disposed(by: disposeBag)

        readMoreButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.resetIdleTimer()
                self?.scrollOnePage()
            })
            .disposed(by: disposeBag)
    }

    func applyConfirmation(_ isShown: Bool) {
        confirmationView.isHidden = !isShown
        readMoreView.isHidden = isShown
        if isShown { stopAutoScroll() }
        webView.snp.remakeConstraints { make in
            make.top.equalTo(headerView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(8)
            if isShown {
                make.bottom.equalTo(confirmationView.snp.top)
            } else {
                make.bottom.equalTo(continueButton.snp.top).offset(-8)
            }
        }
    }

    func scheduleIdleTimer() {
        idleWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.scrollToBottom()
        }
        idleWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: work)
    }

    func resetIdleTimer() {
        scrollLink?.invalidate()
        scrollLink = nil
        isAutoScrolling = false
        idleWorkItem?.cancel()
        scheduleIdleTimer()
    }

    func stopAutoScroll() {
        scrollLink?.invalidate()
        scrollLink = nil
        isAutoScrolling = false
        idleWorkItem?.cancel()
        idleWorkItem = nil
    }

    func scrollToBottom() {
        guard !readMoreView.isHidden else { return }
        let scrollView = webView.scrollView
        let maxY = max(0, scrollView.contentSize.height - scrollView.bounds.height)
        guard abs(scrollView.contentOffset.y - maxY) > 1 else { return }
        isAutoScrolling = true
        scrollStart = scrollView.contentOffset.y
        scrollEnd = maxY
        scrollStartTime = CACurrentMediaTime()
        scrollLink = CADisplayLink(target: self, selector: #selector(tickScroll))
        scrollLink?.add(to: .main, forMode: .common)
    }

    @objc func tickScroll() {
        let progress = min(1, (CACurrentMediaTime() - scrollStartTime) / scrollDuration)
        let y = scrollStart + (scrollEnd - scrollStart) * CGFloat(progress)
        webView.scrollView.setContentOffset(CGPoint(x: 0, y: y), animated: false)
        if progress >= 1 { stopAutoScroll() }
    }

    func scrollOnePage() {
        let scrollView = webView.scrollView
        let maxY = max(0, scrollView.contentSize.height - scrollView.bounds.height)
        let target = min(scrollView.contentOffset.y + scrollView.bounds.height, maxY)
        scrollView.setContentOffset(CGPoint(x: 0, y: target), animated: true)
    }
}

extension CCTGTermController: UIScrollViewDelegate {
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        resetIdleTimer()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if !isAutoScrolling { resetIdleTimer() }
        notifyIfAtBottom(scrollView)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        notifyIfAtBottom(scrollView)
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        notifyIfAtBottom(scrollView)
    }

    private func notifyIfAtBottom(_ scrollView: UIScrollView) {
        let atBottom = scrollView.contentSize.height > scrollView.bounds.height
            && scrollView.contentOffset.y + scrollView.bounds.height >= scrollView.contentSize.height - scrollBottomThreshold
        if atBottom && !wasAtBottom {
            wasAtBottom = true
            reachedBottomRelay.accept(())
        } else if !atBottom {
            wasAtBottom = false
        }
    }
}

extension CCTGTermController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self else { return }
            let scrollView = webView.scrollView
            if scrollView.contentSize.height <= scrollView.bounds.height + 1 {
                self.reachedBottomRelay.accept(())
            }
        }
    }
}
