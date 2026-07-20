//
//  PriceChange.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import Foundation


/// 직전 기록일 대비 가격 변동.
///
/// 리뉴얼 시안의 "어제 ▼12" 배지를 위한 값이다.
/// Opinet API는 주유소별 과거 가격을 주지 않으므로, 앱이 조회할 때마다 그날 가격을
/// 로컬에 남기고 그 기록끼리 비교한다. 따라서 **설치 직후에는 비교 대상이 없어 `nil`이다.**
struct PriceChange {
    /// 오늘 가격 − 직전 기록일 가격. 음수면 내렸다는 뜻이다.
    let delta: Int
    /// 비교 기준이 된 기록의 날짜
    let comparedDate: Date
}


extension PriceChange {
    var isDown: Bool { delta < 0 }
    var isUp: Bool { delta > 0 }
    var isUnchanged: Bool { delta == 0 }

    /// 부호를 뗀 변동폭
    var magnitude: Int { abs(delta) }
}
