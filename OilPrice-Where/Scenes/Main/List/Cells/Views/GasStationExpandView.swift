//
//  GasStationExpandView.swift
//  OilPrice-Where
//
//  Created by wargi on 2022/02/15.
//  Copyright © 2022 sangwook park. All rights reserved.
//

import UIKit
import Then
import SnapKit


extension GasStationExpandView {
    func configure(distance: String) {
        directionView.configure(distance: distance)
    }
}


//MARK: GasStationCell의 경로안내 View
final class GasStationExpandView: UIView {
    //MARK: - Properties
    let favoriteButton = UIButton().then {
        $0.applyFavoriteStyle(isFavorite: false)
        $0.layer.borderWidth = UIConstants.FavoriteButton.borderWidth
        $0.layer.borderColor = UIConstants.FavoriteButton.borderColor
        $0.layer.cornerRadius = UIConstants.FavoriteButton.cornerRadius
    }
    let directionView = GasStationDirectionView()
    
    //MARK: - Initializer
    init(height: CGFloat = 40) {
        super.init(frame: .zero)
        
        makeUI(height: height)
    }
    
    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }
}


//MARK: - Set UI
private extension GasStationExpandView {
    enum UIConstants {
        enum FavoriteButton {
            static let borderWidth: CGFloat = 1.0
            static let borderColor: CGColor = Asset.Colors.brandPrimary.color.cgColor
            static let cornerRadius: CGFloat = AppRadius.sm

            static let leftOffset: CGFloat = AppSpacing.lg
            static let width: CGFloat = 80
        }

        enum DirectionView {
            static let leftOffset: CGFloat = AppSpacing.md
            static let rightOffset: CGFloat = -AppSpacing.lg
        }
    }
    
    func makeUI(height: CGFloat) {
        configureUI()
        setConstraints(contentHeight: height)
    }
    
    func configureUI() {
        backgroundColor = Asset.Colors.surfaceCard.color

        addSubview(favoriteButton)
        addSubview(directionView)
    }
    
    func setConstraints(contentHeight: CGFloat) {
        favoriteButton.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.left.equalToSuperview().offset(UIConstants.FavoriteButton.leftOffset)
            $0.width.equalTo(UIConstants.FavoriteButton.width)
            $0.height.equalTo(contentHeight)
        }
        directionView.snp.makeConstraints {
            $0.left.equalTo(favoriteButton.snp.right).offset(UIConstants.DirectionView.leftOffset)
            $0.right.equalToSuperview().offset(UIConstants.DirectionView.rightOffset)
            $0.top.bottom.equalToSuperview()
        }
    }
}
