//
//  AppMetric.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit


/// 모서리 반경.
///
/// 리디자인 이전에는 11종(`4, 5, 5.0, 6, 8.0, 10, 10.0, 15.0, 20, 21, 25, 35`)이
/// 섞여 있었고 `20 / 21 / 25`는 각각 높이 `40 / 42 / 50` 요소에 쓰여
/// 사실상 전부 원·pill이었다. 고정 숫자 대신 `full`을 쓰면 높이가 바뀌어도
/// 모양이 깨지지 않는다.
enum AppRadius {
    /// 5 — 셀 카드, 버튼, 칩, 토스트
    static let sm: CGFloat = 5
    /// 10 — 입력 필드, 모달 카드, 배지
    static let md: CGFloat = 10
    /// 15 — 바텀시트 표면
    static let lg: CGFloat = 15
    /// 32 — 즐겨찾기 대형 카드
    static let xl: CGFloat = 32
    /// 0.5 — 지도 중심 십자선
    static let hairline: CGFloat = 0.5

    /// 높이의 절반 — 완전한 원 또는 pill
    static func full(height: CGFloat) -> CGFloat { height / 2 }
}


/// 간격 스케일. 기존 `14`는 `lg`(16)로 흡수한다.
enum AppSpacing {
    /// 4 — 아이콘과 라벨 사이
    static let xs: CGFloat = 4
    /// 8 — 스택 내부 간격
    static let sm: CGFloat = 8
    /// 12 — 셀 내부 세로 리듬
    static let md: CGFloat = 12
    /// 16 — 기본 좌우 인셋
    static let lg: CGFloat = 16
    /// 20 — 대형 카드 인셋
    static let xl: CGFloat = 20
    /// 24 — 메뉴 행 인셋
    static let xxl: CGFloat = 24
}


/// 그림자 3단계.
///
/// 기존에는 맵 컨트롤이 `offset (4,4) / opacity 0.4`, 카드 타일이
/// `offset (8,8) / opacity 0.6`으로 오른쪽 아래로 크게 치우쳐 있었다.
/// iOS 관행대로 수직 오프셋 + 낮은 불투명도로 통일한다.
enum AppElevation {
    case level1
    case level2
    case sheet

    var offset: CGSize {
        switch self {
        case .level1: return CGSize(width: 0, height: 1)
        case .level2: return CGSize(width: 0, height: 2)
        case .sheet:  return CGSize(width: 0, height: -4)
        }
    }

    var opacity: Float {
        switch self {
        case .level1: return 0.10
        case .level2: return 0.16
        case .sheet:  return 0.15
        }
    }

    var radius: CGFloat {
        switch self {
        case .level1: return 3
        case .level2: return 6
        case .sheet:  return 8
        }
    }
}


extension CALayer {
    /// 그림자 토큰을 레이어에 적용한다.
    func apply(_ elevation: AppElevation) {
        shadowColor = UIColor.black.cgColor
        shadowOffset = elevation.offset
        shadowOpacity = elevation.opacity
        shadowRadius = elevation.radius
    }
}
