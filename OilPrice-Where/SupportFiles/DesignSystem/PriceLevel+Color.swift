//
//  PriceLevel+Color.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit


extension PriceLevel {
    /// 가격 수준을 나타내는 색.
    ///
    /// 이 앱의 본질은 가격 비교이므로, 램프는 장식이 아니라 주요 데이터 표현이다.
    /// 브랜드색(틸)에서 시작해 앰버로 넘어가는 한 계열이라 화면 전체가 하나의 시스템으로 읽힌다.
    var color: UIColor {
        switch self {
        case .low:  return Asset.Colors.priceLow.color
        case .mid:  return Asset.Colors.priceMid.color
        case .high: return Asset.Colors.priceHigh.color
        }
    }
}
