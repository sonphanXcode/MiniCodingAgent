//
//  CCTGRepository.swift
//  SHB SAHA
//
//  Created by sp7 on 29/10/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation
import RxSwift

struct CCTGProductIntroduceLineDTO {
    let text: String
    let isHighlighted: Bool
}

struct CCTGProductIntroduceDTO {
    let imageName: String?
    let lines: [CCTGProductIntroduceLineDTO]
}

struct CCTGFAQDTO {
    let question: String
    let answer: String
}

protocol CCTGRepositoryProtocol {
    func getProductIntroduce() -> Observable<[CCTGProductIntroduceDTO]>
    func getFAQ() -> Observable<[CCTGFAQDTO]>
    func fetchTermDocument(kind: CCTGTermKind) -> Observable<String>
    func createPurchaseOtp(order: CCTGPurchaseOrder) -> Observable<CCTGOtpChallenge>
    func submitPurchase(order: CCTGPurchaseOrder, otp: String, transactionId: String) -> Observable<CCTGPurchaseReceipt>
}

final class CCTGRepository: CCTGRepositoryProtocol {
    func getProductIntroduce() -> Observable<[CCTGProductIntroduceDTO]> {
        .just([
            CCTGProductIntroduceDTO(imageName: "ic_personal_store", lines: [
                CCTGProductIntroduceLineDTO(text: "Lợi suất\nvượt trội lên tới", isHighlighted: false),
                CCTGProductIntroduceLineDTO(text: "8,3%/năm", isHighlighted: true)
            ]),
            CCTGProductIntroduceDTO(imageName: "ic_personal_store", lines: [
                CCTGProductIntroduceLineDTO(text: "Chuyển nhượng\nlinh hoạt", isHighlighted: false)
            ]),
            CCTGProductIntroduceDTO(imageName: "ic_personal_store", lines: [
                CCTGProductIntroduceLineDTO(text: "Chỉ từ", isHighlighted: false),
                CCTGProductIntroduceLineDTO(text: "10,000,000 VND", isHighlighted: true)
            ])
        ])
    }

    func getFAQ() -> Observable<[CCTGFAQDTO]> {
        .just([
            CCTGFAQDTO(
                question: "Chứng chỉ tiền gửi là gì?",
                answer: "Chứng chỉ tiền gửi là sản phẩm đầu tư do SHB phát hành, an toàn và sinh lời theo thời gian nắm giữ thực tế."
            ),
            CCTGFAQDTO(
                question: "Tôi có thể rút tiền từ chứng chỉ tiền gửi bất cứ lúc nào không?",
                answer: "Với CCTG linh hoạt, quý khách có thể chuyển nhượng theo điều kiện của sản phẩm. CCTG cố định được nắm giữ đến ngày đáo hạn."
            ),
            CCTGFAQDTO(
                question: "Lãi được tính và cộng vào tài khoản như thế nào?",
                answer: "Lãi được tính theo ngày sở hữu và cộng vào tài khoản thanh toán theo kỳ trả lãi của từng chứng chỉ."
            ),
            CCTGFAQDTO(
                question: "Tôi có thể xem chi tiết lãi và giao dịch chứng chỉ tiền gửi ở đâu?",
                answer: "Quý khách xem chi tiết lãi và lịch sử giao dịch trong mục Chứng chỉ tiền gửi trên ứng dụng SAHA."
            )
        ])
    }

    func fetchTermDocument(kind: CCTGTermKind) -> Observable<String> {
        let title = kind == .terms ? "Điều khoản & Điều kiện" : "Hợp đồng mua Tiền gửi Sinh Lộc"
        let paragraphs = (1...12).map { index in
            "<p><b>\(index).</b> \(title): Quý khách xác nhận đã đọc và hiểu nội dung sản phẩm Tiền gửi Sinh Lộc cố định, bao gồm kỳ hạn nắm giữ, lợi suất áp dụng và việc không hỗ trợ rút trước hạn. Nội dung này là bản mô phỏng để xem trước trên ứng dụng.</p>"
        }.joined()
        let html = """
        <html><head><meta name="viewport" content="width=device-width, initial-scale=1">
        <style>body{font-family:-apple-system;font-size:16px;color:#201D0F;line-height:1.5;padding:8px;} h1{font-size:18px;} </style>
        </head><body><h1>\(title)</h1>\(paragraphs)</body></html>
        """
        return .just(html)
    }

    func createPurchaseOtp(order: CCTGPurchaseOrder) -> Observable<CCTGOtpChallenge> {
        .just(CCTGOtpChallenge(transactionId: "CCTG-\(order.content.accountNumber)"))
    }

    func submitPurchase(order: CCTGPurchaseOrder, otp: String, transactionId: String) -> Observable<CCTGPurchaseReceipt> {
        let content = order.content
        return .just(CCTGPurchaseReceipt(
            amountText: content.amountText,
            holdingPeriodText: content.holdingPeriodText,
            expectedProfitText: content.expectedProfitText,
            totalReceiveText: content.totalReceiveText,
            statusTitle: "Yêu cầu đã được tiếp nhận",
            note: "Quý khách vui lòng chọn Xem chi tiết để kiểm tra trạng thái giao dịch."
        ))
    }
}
