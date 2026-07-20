//
//  UIButton+.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit


//MARK: - 즐겨찾기 토글 버튼
extension UIButton {
    /// 즐겨찾기 버튼의 on/off 표현을 한 곳에서 관리한다.
    ///
    /// 리스트 셀, 자주 방문 셀, 주유소 상세 시트가 모두 같은 버튼을 쓰므로
    /// 아이콘/틴트/배경 조합이 흩어지지 않도록 여기로 모았다.
    func applyFavoriteStyle(isFavorite: Bool) {
        let icon = isFavorite ? Asset.Images.favoriteOnIcon.image : Asset.Images.favoriteOffIcon.image
        setImage(icon.withRenderingMode(.alwaysTemplate), for: .normal)
        imageView?.tintColor = isFavorite
            ? Asset.Colors.textOnBrand.color
            : Asset.Colors.brandPrimary.color
        backgroundColor = isFavorite
            ? Asset.Colors.brandPrimary.color
            : Asset.Colors.surfaceCard.color
    }
}
