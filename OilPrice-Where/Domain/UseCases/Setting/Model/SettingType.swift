//
//  SettingType.swift
//  OilPrice-Where
//
//  Created by wargi on 1/19/25.
//  Copyright © 2025 sangwook park. All rights reserved.
//

import Foundation


enum SettingType: CaseIterable {
    case fuelType
    case findBrands
    case navigationType
    case favorites
    /// 주변 주유소 검색 반경 (미터)
    case searchDistance
}


extension SettingType {
    var key: String {
        switch self {
        case .fuelType:
            return "OilType"
        case .findBrands:
            return "Brands"
        case .navigationType:
            return "NaviType"
        case .favorites:
            return "Favorites"
        case .searchDistance:
            return "SearchDistance"
        }
    }
    
    var notificationName: Notification.Name {
        Notification.Name(rawValue: key)
    }
    
    var defaultValue: Any {
        switch self {
        case .fuelType:
            return "B027"
        case .findBrands:
            return [
                "SKE", "GSC", "HDO",
                "SOL", "RTO", "RTX",
                "NHO", "ETC", "E1G",
                "SKG"
            ]
        case .navigationType:
            return "kakao"
        case .favorites:
            return [String]()
        case .searchDistance:
            return SearchDistance.five.meters
        }
    }
}
