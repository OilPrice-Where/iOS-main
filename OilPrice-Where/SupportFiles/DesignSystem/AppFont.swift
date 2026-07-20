//
//  AppFont.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import CoreText


/// 앱 전역 타이포그래피 스케일.
///
/// 리뉴얼 시안(claude.ai/design · "어디주유 리디자인")의 실측값을 그대로 옮겼다.
/// 시안의 목업 프레임이 390px = iPhone 논리 폭이므로 px 값이 곧 pt다.
///
/// 서체는 Pretendard. 시안이 쓰는 웨이트는 Regular·Medium·SemiBold·Bold·ExtraBold 5종이다.
/// 사이즈는 아직 고정 pt이며, Dynamic Type 대응 시 `UIFontMetrics`를 여기서만 감싸면 되도록
/// 뷰는 반드시 이 토큰만 참조할 것.
enum AppFont {

    // MARK: - 가격
    // 가격 숫자는 자리수가 흔들리면 안 되므로 전부 tabular figures를 적용한다.

    /// 34 / ExtraBold — 주유소 상세의 대표 가격
    static let priceHero = FontFamily.Pretendard.extraBold.font(size: 34).tabularFigures()

    /// 27 / ExtraBold — 카드·리스트의 가격
    static let priceLarge = FontFamily.Pretendard.extraBold.font(size: 27).tabularFigures()

    /// 22 / ExtraBold — 시트·요약의 가격
    static let priceMedium = FontFamily.Pretendard.extraBold.font(size: 22).tabularFigures()

    /// 15 / ExtraBold — 지도 핀 가격
    static let priceMarker = FontFamily.Pretendard.extraBold.font(size: 15).tabularFigures()

    /// 13 / Bold — 보조 유종의 가격
    static let priceSmall = FontFamily.Pretendard.bold.font(size: 13).tabularFigures()

    // MARK: - 텍스트

    /// 19 / Bold — 화면 제목
    static let title = FontFamily.Pretendard.bold.font(size: 19)

    /// 16 / SemiBold — 섹션 제목, 항목 이름
    static let headline = FontFamily.Pretendard.semiBold.font(size: 16)

    /// 15 / Medium — 본문
    static let body = FontFamily.Pretendard.medium.font(size: 15)

    /// 13 / SemiBold — 버튼, 강조된 부제
    static let callout = FontFamily.Pretendard.semiBold.font(size: 13)

    /// 13 / Medium — 리스트 부제, 설명
    static let calloutRegular = FontFamily.Pretendard.medium.font(size: 13)

    /// 12 / Medium — 캡션
    static let caption = FontFamily.Pretendard.medium.font(size: 12)

    /// 10.5 / Bold — 전일 대비 배지, 칩 라벨
    static let badge = FontFamily.Pretendard.bold.font(size: 10.5).tabularFigures()

    /// 9 / SemiBold — 탭바 라벨 등 최소 텍스트
    static let micro = FontFamily.Pretendard.semiBold.font(size: 9)
}


extension UIFont {
    /// 숫자 폭을 고정한 변형을 돌려준다.
    ///
    /// 가격이 1,588 → 1,609처럼 바뀔 때 글리프 폭이 달라지면 우측 정렬된 숫자가
    /// 좌우로 떨리는데, tabular figures를 켜면 그 흔들림이 사라진다.
    /// 시안이 가격 전반에 `font-variant-numeric: tabular-nums`를 지정한 것과 같은 의도다.
    func tabularFigures() -> UIFont {
        let descriptor = fontDescriptor.addingAttributes([
            .featureSettings: [
                [
                    UIFontDescriptor.FeatureKey.type: kNumberSpacingType,
                    UIFontDescriptor.FeatureKey.selector: kMonospacedNumbersSelector
                ]
            ]
        ])
        return UIFont(descriptor: descriptor, size: pointSize)
    }
}
