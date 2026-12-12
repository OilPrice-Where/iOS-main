//
//  AverageCostType.swift
//  OilPrice-Where
//
//  Created by wargi on 1/19/25.
//  Copyright © 2025 sangwook park. All rights reserved.
//

import Foundation


enum AverageCostType: String, CaseIterable {
    case gasolin = "gasolinCost"
    case diesel = "dieselCost"
    case premium = "premiumCost"
    case lpg = "lpgCost"
}


extension AverageCostType {
    /// 화면에 표시할 유종명
    var displayName: String {
        switch self {
        case .gasolin:
            return "휘발유"
        case .diesel:
            return "경유"
        case .premium:
            return "고급휘발유"
        case .lpg:
            return "LPG"
        }
    }
}
