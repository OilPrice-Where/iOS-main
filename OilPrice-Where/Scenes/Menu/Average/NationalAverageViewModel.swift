//
//  NationalAverageViewModel.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import Combine
import Foundation


/// 전국 평균가 탭.
///
/// 시안은 주간 추이 그래프와 지역별 평균 막대를 함께 보여주지만, 현재 Opinet 연동은
/// `/avgAllPrice.do` 하나뿐이라 **오늘의 전국 평균과 전일 대비**까지만 만들 수 있다.
/// 시계열과 지역별 값은 각각 별도 엔드포인트가 필요하다.
final class NationalAverageViewModel {

    private let averageCostUseCase: AverageCostUseCase

    init(averageCostUseCase: AverageCostUseCase) {
        self.averageCostUseCase = averageCostUseCase
    }
}


extension NationalAverageViewModel {
    struct Input {
        var viewDidLoad: AnyPublisher<Void, Never>
    }

    struct Output {
        var updateAverageCosts: AnyPublisher<[AverageCost], Never>
    }

    func transform(input: Input) -> Output {
        let updateAverageCosts = input.viewDidLoad
            .flatMap { [weak self] _ -> AnyPublisher<[AverageCost], Never> in
                guard let self else {
                    return Empty().eraseToAnyPublisher()
                }
                return averageCostUseCase.updateAverageCosts()
            }
            .eraseToAnyPublisher()

        return .init(updateAverageCosts: updateAverageCosts)
    }
}
