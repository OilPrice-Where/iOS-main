//
//  PriceHistoryStorage.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import Foundation


/// 주유소별 일자 가격 기록.
///
/// Opinet API가 과거 가격을 제공하지 않으므로, 조회 결과를 하루 한 건씩 남겨
/// "어제 대비" 비교의 근거를 앱이 직접 만든다.
protocol PriceHistoryStorage {
    /// 조회된 주유소들의 오늘 가격을 기록한다. 같은 날 같은 유종은 덮어쓴다.
    func record(stations: [GasStationSummary], oilType: String) async

    /// 각 주유소의 직전 기록일 대비 변동을 돌려준다.
    ///
    /// 비교할 과거 기록이 없는 주유소는 결과에 담기지 않는다.
    /// - Returns: 주유소 코드 → 변동
    func priceChanges(stations: [GasStationSummary], oilType: String) -> [String: PriceChange]

    /// 보관 기간이 지난 기록을 정리한다.
    func pruneRecords(olderThan days: Int) async
}
