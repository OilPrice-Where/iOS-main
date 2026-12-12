//
//  SettingsSectionView.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import Then
import SnapKit


/// 설정 화면의 섹션 카드.
///
/// 시안은 섹션 제목을 카드 밖 위쪽에 작게 두고, 행들을 흰 카드 안에 묶어
/// 구분선으로 나눈다.
final class SettingsSectionView: UIView {

    private let titleLabel = UILabel().then {
        $0.font = AppFont.callout
        $0.textColor = Asset.Colors.textTertiary.color
    }
    private let cardView = UIView().then {
        $0.backgroundColor = Asset.Colors.surfaceCard.color
        $0.layer.cornerRadius = AppRadius.md
        $0.clipsToBounds = true
    }
    private let rowStackView = UIStackView().then {
        $0.axis = .vertical
        $0.alignment = .fill
        $0.distribution = .fill
    }


    //MARK: - Initializer
    init(title: String, rows: [UIView]) {
        super.init(frame: .zero)

        titleLabel.text = title
        makeUI(rows: rows)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }
}


//MARK: - Set UI
private extension SettingsSectionView {
    enum UIConstants {
        static let titleBottomOffset: CGFloat = AppSpacing.sm
        static let titleLeftInset: CGFloat = AppSpacing.xs
        static let separatorHeight: CGFloat = 1
        static let separatorInset: CGFloat = AppSpacing.lg
    }

    func makeUI(rows: [UIView]) {
        configureUI(rows: rows)
        setConstraints()
    }

    func configureUI(rows: [UIView]) {
        addSubview(titleLabel)
        addSubview(cardView)
        cardView.addSubview(rowStackView)

        for (index, row) in rows.enumerated() {
            if index > 0 {
                rowStackView.addArrangedSubview(makeSeparator())
            }
            rowStackView.addArrangedSubview(row)
        }
    }

    func makeSeparator() -> UIView {
        let container = UIView()
        let line = UIView().then {
            $0.backgroundColor = Asset.Colors.borderSubtle.color
        }
        container.addSubview(line)
        line.snp.makeConstraints {
            $0.left.equalToSuperview().offset(UIConstants.separatorInset)
            $0.right.top.bottom.equalToSuperview()
            $0.height.equalTo(UIConstants.separatorHeight)
        }
        container.snp.makeConstraints {
            $0.height.equalTo(UIConstants.separatorHeight)
        }
        return container
    }

    func setConstraints() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.left.equalToSuperview().offset(UIConstants.titleLeftInset)
        }
        cardView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(UIConstants.titleBottomOffset)
            $0.horizontalEdges.bottom.equalToSuperview()
        }
        rowStackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }
}
