//
//  SettingsVC.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import Combine
import Then
import SnapKit


/// 설정 탭.
///
/// 리뉴얼 시안에서 사이드 메뉴(드로어)가 사라지면서, 드로어에 있던 항목들이
/// 이 화면으로 들어왔다. 시안에 없는 방문 내역·자주 방문·About us도 하단에 둔다.
/// 진입점이 사라지면 CoreData에 쌓인 방문 기록에 접근할 길이 없어지기 때문이다.
final class SettingsVC: CommonViewController {

    private let settingUseCase: SettingUseCase

    private let scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.alwaysBounceVertical = true
    }
    private let contentStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = AppSpacing.xxl
        $0.alignment = .fill
    }

    // 검색 조건
    private let fuelTypeRow = SettingsRowView(title: "기본 유종", accessory: .disclosure)
    private let searchDistanceRow = SettingsRowView(
        title: "검색 반경",
        accessory: .slider(min: 1000, max: 5000, step: 2000)
    )
    private let brandFilterRow = SettingsRowView(title: "브랜드 필터", accessory: .disclosure)

    // 할인 & 길안내
    private let cardSaleRow = SettingsRowView(title: "주유 할인카드 적용", accessory: .toggle)
    private let navigationRow = SettingsRowView(title: "기본 내비게이션", accessory: .disclosure)

    // 화면 & 실험실
    private let darkModeRow = SettingsRowView(title: "다크 모드", accessory: .disclosure)
    private let backgroundSearchRow = SettingsRowView(title: "백그라운드 탐색 (BETA)", accessory: .toggle)

    // 기록
    private let historiesRow = SettingsRowView(title: "방문 내역", accessory: .disclosure)
    private let frequentVisitRow = SettingsRowView(title: "자주 방문", accessory: .disclosure)

    // 정보
    private let aboutRow = SettingsRowView(title: "About us", accessory: .disclosure)
    private let reviewRow = SettingsRowView(title: "App 평가하기", accessory: .disclosure)

    private let versionLabel = UILabel().then {
        $0.font = AppFont.caption
        $0.textColor = Asset.Colors.textQuaternary.color
        $0.textAlignment = .center
    }


    //MARK: - Initializer
    init(settingUseCase: SettingUseCase) {
        self.settingUseCase = settingUseCase

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }


    override func viewDidLoad() {
        super.viewDidLoad()

        makeUI()
        bindActions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        // 하위 화면에서 값을 바꾸고 돌아올 수 있으므로 매번 새로 읽는다.
        updateValues()
    }
}


//MARK: - BindActions
private extension SettingsVC {
    func bindActions() {
        searchDistanceRow.slider.addTarget(
            self, action: #selector(didChangeSearchDistance), for: .valueChanged
        )

        let destinations: [(SettingsRowView, () -> UIViewController?)] = [
            (fuelTypeRow, { [weak self] in self?.makeSelectionVC(type: .fuelType) }),
            (brandFilterRow, { [weak self] in self?.makeBrandFilterVC() }),
            (navigationRow, { [weak self] in self?.makeSelectionVC(type: .navigation) }),
            (historiesRow, { [weak self] in self?.makeHistoriesVC() }),
            (frequentVisitRow, { [weak self] in self?.makeFrequentVisitVC() }),
            (aboutRow, { [weak self] in self?.makeAboutVC() })
        ]

        for (row, makeDestination) in destinations {
            row.addAction(UIAction { [weak self] _ in
                guard let destination = makeDestination() else { return }
                self?.show(destination)
            }, for: .touchUpInside)
        }

        reviewRow.addAction(UIAction { [weak self] _ in
            self?.openAppReview()
        }, for: .touchUpInside)
    }

    @objc func didChangeSearchDistance() {
        let stepped = searchDistanceRow.steppedSliderValue()
        searchDistanceRow.configure(sliderValue: stepped)

        let meters = Int(stepped)
        settingUseCase.save(meters, type: .searchDistance)
        searchDistanceRow.configure(value: distanceText(meters: meters))
    }

    /// 선택 화면은 모달, 목록 화면은 푸시로 띄운다.
    func show(_ viewController: UIViewController) {
        if viewController is SelectionOptionVC {
            present(viewController, animated: false)
        } else {
            navigationController?.pushViewController(viewController, animated: true)
        }
    }

    func openAppReview() {
        let appID = "1435350344"
        guard let url = URL(string: "itms-apps://itunes.apple.com/app/itunes-u/id\(appID)?ls=1&mt=8&action=write-review") else {
            return
        }
        UIApplication.shared.open(url)
    }
}


//MARK: - Values
private extension SettingsVC {
    func updateValues() {
        let fuelCode: String = (try? settingUseCase.load(type: .fuelType)) ?? ""
        fuelTypeRow.configure(value: FuelType(code: fuelCode).displayName)

        let meters: Int = (try? settingUseCase.load(type: .searchDistance)) ?? SearchDistance.five.meters
        searchDistanceRow.configure(sliderValue: Float(meters))
        searchDistanceRow.configure(value: distanceText(meters: meters))

        let brandCodes: [String] = (try? settingUseCase.load(type: .findBrands)) ?? []
        brandFilterRow.configure(value: brandFilterText(codes: brandCodes))

        let navigationType: String = (try? settingUseCase.load(type: .navigationType)) ?? ""
        navigationRow.configure(value: SearchNavigation(type: navigationType).displayName)

        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
        versionLabel.text = "어디주유 버전 \(version)"
    }

    func distanceText(meters: Int) -> String {
        "\(meters / 1000) km"
    }

    func brandFilterText(codes: [String]) -> String {
        guard let first = codes.first else { return "선택 안 함" }

        let name = StationBrand(code: first).name
        return codes.count > 1 ? "\(name) 외 \(codes.count - 1)" : name
    }
}


//MARK: - Make VC
private extension SettingsVC {
    func makeSelectionVC(type: SelectionOptionViewModel.SelectionType) -> UIViewController {
        let viewModel = SelectionOptionViewModel(type: type, settingUseCase: settingUseCase)
        return SelectionOptionVC(viewModel: viewModel).then {
            $0.modalPresentationStyle = .overFullScreen
        }
    }

    func makeBrandFilterVC() -> UIViewController {
        FindBrandVC(viewModel: .init(settingUseCase: settingUseCase))
    }

    func makeHistoriesVC() -> UIViewController {
        let storage: VisitedStationStorage = CoreDataVisitedStationStorage()
        let viewModel = HistoriesViewModel(storage: storage, settingUseCase: settingUseCase)
        return HistoriesVC(viewModel: viewModel)
    }

    func makeFrequentVisitVC() -> UIViewController {
        let storage: VisitedStationStorage = CoreDataVisitedStationStorage()
        let viewModel = FrequentVisitViewModel(storage: storage, settingUseCase: settingUseCase)
        return FrequentVisitVC(viewModel: viewModel)
    }

    func makeAboutVC() -> UIViewController {
        SettingAboutUsVC(viewModel: SettingAboutUsViewModel())
    }
}


//MARK: - Set UI
private extension SettingsVC {
    enum UIConstants {
        static let horizontalInset: CGFloat = AppSpacing.lg
        static let topInset: CGFloat = AppSpacing.lg
        static let bottomInset: CGFloat = 40
        static let versionTopOffset: CGFloat = AppSpacing.sm
        static let disabledAlpha: CGFloat = 0.45
        static let pendingNote: String = "준비 중"
    }

    func makeUI() {
        configureUI()
        setConstraints()
    }

    func configureUI() {
        title = "설정"
        view.backgroundColor = Asset.Colors.surfaceBackground.color

        // 데이터 소스나 다크 팔레트가 아직 없는 항목은 비활성으로 두고 이유를 적는다.
        // 켜지지만 아무 일도 일어나지 않는 스위치보다 낫다.
        [cardSaleRow, darkModeRow, backgroundSearchRow].forEach {
            $0.configure(subtitle: UIConstants.pendingNote)
            $0.isUserInteractionEnabled = false
            $0.alpha = UIConstants.disabledAlpha
        }
        cardSaleRow.toggle.isEnabled = false
        backgroundSearchRow.toggle.isEnabled = false
        darkModeRow.configure(value: "시스템 설정")

        view.addSubview(scrollView)
        scrollView.addSubview(contentStackView)

        [
            SettingsSectionView(title: "검색 조건", rows: [fuelTypeRow, searchDistanceRow, brandFilterRow]),
            SettingsSectionView(title: "할인 & 길안내", rows: [cardSaleRow, navigationRow]),
            SettingsSectionView(title: "화면 & 실험실", rows: [darkModeRow, backgroundSearchRow]),
            SettingsSectionView(title: "기록", rows: [historiesRow, frequentVisitRow]),
            SettingsSectionView(title: "정보", rows: [aboutRow, reviewRow])
        ].forEach { contentStackView.addArrangedSubview($0) }

        contentStackView.addArrangedSubview(versionLabel)
        contentStackView.setCustomSpacing(UIConstants.versionTopOffset, after: contentStackView.arrangedSubviews[4])
    }

    func setConstraints() {
        scrollView.snp.makeConstraints {
            $0.edges.equalTo(view.safeAreaLayoutGuide)
        }
        contentStackView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(UIConstants.topInset)
            $0.bottom.equalToSuperview().offset(-UIConstants.bottomInset)
            $0.horizontalEdges.equalTo(view).inset(UIConstants.horizontalInset)
        }
    }
}
