//
//  RootTabBarController.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import Then


/// 앱의 최상위 내비게이션.
///
/// 리뉴얼 이전에는 지도 화면이 루트였고 사이드 메뉴(드로어)로 나머지 화면에 접근했다.
/// 시안은 드로어를 없애고 지도·즐겨찾기·전국평균·설정 4탭으로 바꾼다.
final class RootTabBarController: UITabBarController {

    enum Tab: Int {
        case map
        case favorite
        case average
        case settings
    }

    private let mainViewModel: MainViewModel
    private let stationInfoViewModel: StationInfoViewModel
    private let settingUseCase: SettingUseCase


    //MARK: - Initializer
    init(mainViewModel: MainViewModel,
         stationInfoViewModel: StationInfoViewModel,
         settingUseCase: SettingUseCase) {
        self.mainViewModel = mainViewModel
        self.stationInfoViewModel = stationInfoViewModel
        self.settingUseCase = settingUseCase

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }


    override func viewDidLoad() {
        super.viewDidLoad()

        makeUI()
        setControllers()
    }
}


//MARK: - Set UI
private extension RootTabBarController {
    enum UIConstants {
        enum Map {
            static let title: String = "지도"
            static let icon: String = "map"
            static let selectedIcon: String = "map.fill"
        }
        enum Favorite {
            static let title: String = "즐겨찾기"
            static let icon: String = "star"
            static let selectedIcon: String = "star.fill"
        }
        enum Average {
            static let title: String = "전국평균"
            static let icon: String = "chart.bar"
            static let selectedIcon: String = "chart.bar.fill"
        }
        enum Settings {
            static let title: String = "설정"
            static let icon: String = "slider.horizontal.3"
            static let selectedIcon: String = "slider.horizontal.3"
        }
    }

    func makeUI() {
        configureUI()
    }

    func configureUI() {
        let appearance = UITabBarAppearance().then {
            $0.configureWithOpaqueBackground()
            $0.backgroundColor = Asset.Colors.surfaceCard.color
            $0.shadowColor = Asset.Colors.borderSubtle.color
        }
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = Asset.Colors.brandPrimary.color
        tabBar.unselectedItemTintColor = Asset.Colors.textQuaternary.color
    }

    func setControllers() {
        viewControllers = [
            makeMapTab(),
            makeFavoriteTab(),
            makeAverageTab(),
            makeSettingsTab()
        ]
    }

    func makeMapTab() -> UIViewController {
        let mainVC = MainVC(
            viewModel: mainViewModel,
            stationInfoViewModel: stationInfoViewModel
        )
        return wrap(
            mainVC,
            title: UIConstants.Map.title,
            icon: UIConstants.Map.icon,
            selectedIcon: UIConstants.Map.selectedIcon
        )
    }

    func makeFavoriteTab() -> UIViewController {
        let stationRepository: StationRepository = StationRepositoryImpl()
        let visitedStationStorage: VisitedStationStorage = CoreDataVisitedStationStorage()
        let viewModel = FavoriteStationsViewModel(
            settingUseCase: settingUseCase,
            stationRepository: stationRepository,
            visitedStationStorage: visitedStationStorage
        )
        return wrap(
            FavoriteStationsVC(viewModel: viewModel),
            title: UIConstants.Favorite.title,
            icon: UIConstants.Favorite.icon,
            selectedIcon: UIConstants.Favorite.selectedIcon
        )
    }

    func makeAverageTab() -> UIViewController {
        let stationRepository: StationRepository = StationRepositoryImpl()
        let averageCostRepository: AverageCostRepository = FirebaseAverageCostRepository(
            stationRepository: stationRepository
        )
        let averageCostUseCase: AverageCostUseCase = AverageCostUseCaseImpl(
            averageCostRepository: averageCostRepository
        )
        let viewModel = NationalAverageViewModel(averageCostUseCase: averageCostUseCase)
        return wrap(
            NationalAverageVC(viewModel: viewModel),
            title: UIConstants.Average.title,
            icon: UIConstants.Average.icon,
            selectedIcon: UIConstants.Average.selectedIcon
        )
    }

    func makeSettingsTab() -> UIViewController {
        wrap(
            SettingsVC(settingUseCase: settingUseCase),
            title: UIConstants.Settings.title,
            icon: UIConstants.Settings.icon,
            selectedIcon: UIConstants.Settings.selectedIcon
        )
    }

    func wrap(_ viewController: UIViewController,
              title: String,
              icon: String,
              selectedIcon: String) -> UINavigationController {
        UINavigationController(rootViewController: viewController).then {
            $0.tabBarItem = UITabBarItem(
                title: title,
                image: UIImage(systemName: icon),
                selectedImage: UIImage(systemName: selectedIcon)
            )
            $0.navigationBar.tintColor = Asset.Colors.textPrimary.color
            $0.navigationBar.titleTextAttributes = [
                .font: AppFont.title,
                .foregroundColor: Asset.Colors.textPrimary.color
            ]
        }
    }
}
