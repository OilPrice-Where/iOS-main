//
//  NationalAverageVC.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import UIKit
import Combine
import Then
import SnapKit


/// 전국 평균가 탭.
///
/// 시안의 주간 추이 그래프·지역별 막대는 데이터가 없어 아직 넣지 않았다.
/// 그 자리에 무엇이 빠졌는지 안내를 두어, 비어 보이는 화면이 되지 않게 한다.
final class NationalAverageVC: CommonViewController {

    private let viewModel: NationalAverageViewModel
    private let viewDidLoadPublisher = PassthroughSubject<Void, Never>()

    private let scrollView = UIScrollView().then {
        $0.showsVerticalScrollIndicator = false
        $0.alwaysBounceVertical = true
    }
    private let contentStackView = UIStackView().then {
        $0.axis = .vertical
        $0.spacing = AppSpacing.md
        $0.alignment = .fill
    }
    private let captionLabel = UILabel().then {
        $0.font = AppFont.caption
        $0.textColor = Asset.Colors.textTertiary.color
    }
    private let pendingLabel = UILabel().then {
        $0.font = AppFont.caption
        $0.textColor = Asset.Colors.textQuaternary.color
        $0.numberOfLines = 0
        $0.textAlignment = .center
        $0.text = "주간 추이와 지역별 평균은 준비 중입니다."
    }


    //MARK: - Initializer
    init(viewModel: NationalAverageViewModel) {
        self.viewModel = viewModel

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }


    override func viewDidLoad() {
        super.viewDidLoad()

        makeUI()
        bindViewModel()
        viewDidLoadPublisher.send(())
    }
}


//MARK: - BindViewModel
private extension NationalAverageVC {
    func bindViewModel() {
        let output = viewModel.transform(input: .init(
            viewDidLoad: viewDidLoadPublisher.eraseToAnyPublisher()
        ))

        output.updateAverageCosts
            .receive(on: DispatchQueue.main)
            .sink { [weak self] costs in
                self?.updateCosts(costs)
            }
            .store(in: &cancellable)
    }

    func updateCosts(_ costs: [AverageCost]) {
        // 값이 갱신될 때마다 카드를 다시 만든다. 항목이 4개뿐이라 재사용 이득이 없다.
        contentStackView.arrangedSubviews
            .filter { $0 is AverageCostCardView }
            .forEach {
                contentStackView.removeArrangedSubview($0)
                $0.removeFromSuperview()
            }

        for (index, cost) in costs.enumerated() {
            let card = AverageCostCardView(cost: cost)
            contentStackView.insertArrangedSubview(card, at: index + 1)
        }

        let today = Date().formatted(.dateTime.year().month().day().locale(Locale(identifier: "ko_KR")))
        captionLabel.text = "\(today) 기준 · 오피넷"
    }
}


//MARK: - Set UI
private extension NationalAverageVC {
    enum UIConstants {
        static let horizontalInset: CGFloat = AppSpacing.lg
        static let topInset: CGFloat = AppSpacing.lg
        static let bottomInset: CGFloat = 40
        static let pendingTopOffset: CGFloat = AppSpacing.xl
    }

    func makeUI() {
        configureUI()
        setConstraints()
    }

    func configureUI() {
        title = "전국 평균가"
        view.backgroundColor = Asset.Colors.surfaceBackground.color

        view.addSubview(scrollView)
        scrollView.addSubview(contentStackView)

        contentStackView.addArrangedSubview(captionLabel)
        contentStackView.addArrangedSubview(pendingLabel)
        contentStackView.setCustomSpacing(UIConstants.pendingTopOffset, after: captionLabel)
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


//MARK: 유종별 전국 평균가 카드
private final class AverageCostCardView: UIView {

    private let typeLabel = UILabel().then {
        $0.font = AppFont.headline
        $0.textColor = Asset.Colors.textSecondary.color
    }
    private let priceLabel = UILabel().then {
        $0.font = AppFont.priceMedium
        $0.textColor = Asset.Colors.textPrimary.color
        $0.textAlignment = .right
    }
    private let unitLabel = UILabel().then {
        $0.font = AppFont.caption
        $0.textColor = Asset.Colors.textTertiary.color
        $0.text = "원/L"
    }
    private let trendLabel = UILabel().then {
        $0.font = AppFont.badge
        $0.textAlignment = .right
    }


    init(cost: AverageCost) {
        super.init(frame: .zero)

        typeLabel.text = cost.type.displayName
        priceLabel.text = cost.price
        trendLabel.text = cost.isPriceIncreased ? "▲ 전일 대비 상승" : "▼ 전일 대비 하락"
        trendLabel.textColor = cost.isPriceIncreased
            ? Asset.Colors.priceHigh.color
            : Asset.Colors.priceLow.color

        makeUI()
    }

    required init?(coder: NSCoder) {
        fatalError("Not Created View")
    }
}


private extension AverageCostCardView {
    enum UIConstants {
        static let inset: CGFloat = AppSpacing.lg
    }

    func makeUI() {
        backgroundColor = Asset.Colors.surfaceCard.color
        layer.cornerRadius = AppRadius.md

        addSubview(typeLabel)
        addSubview(priceLabel)
        addSubview(unitLabel)
        addSubview(trendLabel)

        typeLabel.snp.makeConstraints {
            $0.left.equalToSuperview().offset(UIConstants.inset)
            $0.top.equalToSuperview().offset(UIConstants.inset)
        }
        unitLabel.snp.makeConstraints {
            $0.right.equalToSuperview().offset(-UIConstants.inset)
            $0.firstBaseline.equalTo(priceLabel.snp.firstBaseline)
        }
        priceLabel.snp.makeConstraints {
            $0.right.equalTo(unitLabel.snp.left).offset(-AppSpacing.xs)
            $0.top.equalToSuperview().offset(UIConstants.inset)
        }
        trendLabel.snp.makeConstraints {
            $0.right.equalToSuperview().offset(-UIConstants.inset)
            $0.top.equalTo(priceLabel.snp.bottom).offset(AppSpacing.xs)
            $0.bottom.equalToSuperview().offset(-UIConstants.inset)
        }
    }
}
