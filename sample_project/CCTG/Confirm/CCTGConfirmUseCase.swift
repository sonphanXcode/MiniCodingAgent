//
//  CCTGConfirmUseCase.swift
//  SHB SAHA
//
//  Created by sp7 on 25/11/26.
//  Copyright © 2026 SHB. All rights reserved.
//

import Foundation

protocol CCTGConfirmUseCase {
    func lookupReferrer(code: String) -> String?
}

final class CCTGConfirmUseCaseImpl: CCTGConfirmUseCase {
    func lookupReferrer(code: String) -> String? {
        switch code.trimmingCharacters(in: .whitespacesAndNewlines) {
        case "123456":
            return "DO VAN ANH"
        default:
            return nil
        }
    }
}
