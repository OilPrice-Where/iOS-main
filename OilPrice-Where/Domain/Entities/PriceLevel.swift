//
//  PriceLevel.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import Foundation


/// 검색 결과 안에서 각 주유소 가격이 어느 수준인지 나타낸다.
///
/// 절대 금액이 아니라 **현재 결과 집합 내 상대 위치**로 판단한다.
/// 전국 유가가 통째로 오르내려도 "이 근처에서 싼 곳"이라는 의미가 유지되어야 하기 때문이다.
enum PriceLevel {
    /// 지역 최저가권
    case low
    /// 중간가권
    case mid
    /// 고가권
    case high
}


extension PriceLevel {
    /// 결과 집합의 최저·최고가를 기준으로 가격 수준을 판정한다.
    ///
    /// 최저가에서 얼마나 떨어져 있는지를 0…1로 환산해 3등분한다.
    /// 단순 정렬 순위가 아니라 금액 간격을 쓰는 이유는, 상위 몇 곳이
    /// 몰려 있고 나머지가 크게 비싼 경우에 순위 기준이 실제 체감과
    /// 어긋나기 때문이다.
    ///
    /// - Parameters:
    ///   - price: 판정할 가격
    ///   - minPrice: 결과 집합의 최저가
    ///   - maxPrice: 결과 집합의 최고가
    init(price: Int, minPrice: Int, maxPrice: Int) {
        guard maxPrice > minPrice else {
            // 결과가 하나거나 전부 동일가 — 비교 대상이 없으므로 최저가로 본다.
            self = .low
            return
        }

        let ratio = Double(price - minPrice) / Double(maxPrice - minPrice)

        switch ratio {
        case ..<0.34:      self = .low
        case 0.34..<0.67:  self = .mid
        default:           self = .high
        }
    }
}


extension Collection where Element == GasStationSummary {
    /// 결과 집합 전체에 대한 가격 수준을 한 번에 계산한다.
    ///
    /// 셀마다 min/max를 다시 구하지 않도록 화면 진입 시 한 번만 호출해
    /// 결과를 들고 다니는 것을 권장한다.
    ///
    /// - Returns: 주유소 코드 → 가격 수준
    func priceLevels() -> [String: PriceLevel] {
        let prices = map(\.price)
        guard let minPrice = prices.min(), let maxPrice = prices.max() else {
            return [:]
        }

        return reduce(into: [:]) { result, station in
            result[station.stationID] = PriceLevel(
                price: station.price,
                minPrice: minPrice,
                maxPrice: maxPrice
            )
        }
    }
}
