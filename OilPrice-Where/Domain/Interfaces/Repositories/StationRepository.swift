//
//  StationRepository.swift
//  OilPrice-Where
//
//  Created by wargi on 1/18/25.
//  Copyright © 2025 sangwook park. All rights reserved.
//

import Foundation


protocol StationRepository {
    /// 주변 주유소 정보를 조회합니다.
    func fetchNearbyGasStations(x: Double, y: Double, prodcd: String, radius: Int) async throws -> [GasStationSummary]
    /// 특정 주유소의 상세 정보를 조회합니다.
    func fetchStationDetails(id: String) async throws -> [GasStationDetail]
    /// 유가 정보를 조회합니다.
    func fetchOilPriceResult() async throws -> [OilPrice]
}
