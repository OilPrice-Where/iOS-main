//
//  SettingsRowView.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import Then
import SnapKit


/// 설정 화면의 한 줄.
///
/// 리뉴얼 시안의 설정 화면은 세 가지 형태만 쓴다.
/// - `disclosure`: 값 + 화살표, 탭하면 하위 화면
/// - `toggle`: 스위치
/// - `slider`: 값 + 슬라이더 (검색 반경)
final class SettingsRowView: UIControl {

    enum Accessory {
        case disclosure
        case toggle
        case slider(min: Float, max: Float, step: Float)
    }

    private let accessory: Accessory

    private let titleLabel = UILabel().then {
        $0.font = AppFont.body
        $0.textColor = Asset.Colors.textPrimary.color
    }
    private let subtitleLabel = UILabel().then {
        $0.font = AppFont.caption
        $0.textColor = Asset.Colors.textTertiary.color
        $0.numberOfLines = 2
        $0.isHidden = true
    }
    private let valueLabel = UILabel().then {
        $0.font = AppFont.calloutRegular
        $0.textColor = Asset.Colors.textTertiary.color
        $0.textAlignment = .right
    }
    private let chevronImageView = UIImageView().then {
        $0.image = UIImage(systemName: "chevron.right")
        $0.tintColor = Asset.Colors.textQuaternary.color
        $0.contentMode = .scaleAspectFit
        $0.isHidden = true
    }
    let toggle = UISwitch().then {
        $0.onTintColor = Asset.Colors.brandPrimary.color
        $0.isHidden = true
    }
    let slider = UISlider().then {
        $0.minimumTrackTintColor = Asset.Colors.brandPrimary.color
        $0.maximumTrackTintColor = Asset.Colors.borderSubtle.color
        $0.isHidden = true
    }
    /// 슬라이더 행에서만 쓰는 배지 스타일 값 라벨
    private let badgeLabel = UILabel().then {
        $0.font = AppFont.callout
        $0.textColor = Asset.Colors.brandPrimary.color
        $0.textAlignment = .right
        $0.isHidden = true
    }

    private lazy var textStackView = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel]).then {
        $0.axis = .vertical
        $0.spacing = 2
        $0.alignment = .leading
    }


    //MARK: - Initializer
    init(title: String, accessory: Accessory) {
        self.accessory = accessory
        super.init(frame: .zero)

        titleLabel.text = title
        makeUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }
}


//MARK: - Configure
extension SettingsRowView {
    func configure(value: String?) {
        switch accessory {
        case .slider:
            badgeLabel.text = value
        default:
            valueLabel.text = value
        }
    }

    func configure(subtitle: String?) {
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = subtitle?.isEmpty ?? true
    }

    func configure(isOn: Bool) {
        toggle.isOn = isOn
    }

    func configure(sliderValue: Float) {
        slider.value = sliderValue
    }

    /// 슬라이더 값을 step 단위로 반올림해 돌려준다.
    func steppedSliderValue() -> Float {
        guard case let .slider(_, _, step) = accessory, step > 0 else {
            return slider.value
        }
        return (slider.value / step).rounded() * step
    }
}


//MARK: - Set UI
private extension SettingsRowView {
    enum UIConstants {
        static let horizontalInset: CGFloat = AppSpacing.lg
        static let verticalInset: CGFloat = 14
        static let chevronSize: CGFloat = 13
        static let sliderTopOffset: CGFloat = 10
    }

    func makeUI() {
        configureUI()
        setConstraints()
    }

    func configureUI() {
        backgroundColor = .clear

        addSubview(textStackView)
        addSubview(valueLabel)
        addSubview(chevronImageView)
        addSubview(toggle)
        addSubview(slider)
        addSubview(badgeLabel)

        switch accessory {
        case .disclosure:
            chevronImageView.isHidden = false
        case .toggle:
            toggle.isHidden = false
            // 스위치를 직접 조작하므로 행 전체 탭은 받지 않는다.
            isUserInteractionEnabled = true
        case let .slider(min, max, _):
            slider.isHidden = false
            slider.minimumValue = min
            slider.maximumValue = max
            badgeLabel.isHidden = false
        }
    }

    func setConstraints() {
        textStackView.snp.makeConstraints {
            $0.left.equalToSuperview().offset(UIConstants.horizontalInset)
            $0.top.equalToSuperview().offset(UIConstants.verticalInset)
        }

        switch accessory {
        case .disclosure:
            chevronImageView.snp.makeConstraints {
                $0.right.equalToSuperview().offset(-UIConstants.horizontalInset)
                $0.centerY.equalTo(titleLabel)
                $0.size.equalTo(UIConstants.chevronSize)
            }
            valueLabel.snp.makeConstraints {
                $0.right.equalTo(chevronImageView.snp.left).offset(-AppSpacing.sm)
                $0.centerY.equalTo(titleLabel)
                $0.left.greaterThanOrEqualTo(textStackView.snp.right).offset(AppSpacing.sm)
            }
            textStackView.snp.makeConstraints {
                $0.bottom.equalToSuperview().offset(-UIConstants.verticalInset)
            }

        case .toggle:
            toggle.snp.makeConstraints {
                $0.right.equalToSuperview().offset(-UIConstants.horizontalInset)
                $0.centerY.equalTo(titleLabel)
            }
            textStackView.snp.makeConstraints {
                $0.right.lessThanOrEqualTo(toggle.snp.left).offset(-AppSpacing.md)
                $0.bottom.equalToSuperview().offset(-UIConstants.verticalInset)
            }

        case .slider:
            badgeLabel.snp.makeConstraints {
                $0.right.equalToSuperview().offset(-UIConstants.horizontalInset)
                $0.centerY.equalTo(titleLabel)
            }
            slider.snp.makeConstraints {
                $0.top.equalTo(textStackView.snp.bottom).offset(UIConstants.sliderTopOffset)
                $0.horizontalEdges.equalToSuperview().inset(UIConstants.horizontalInset)
                $0.bottom.equalToSuperview().offset(-UIConstants.verticalInset)
            }
        }
    }
}
