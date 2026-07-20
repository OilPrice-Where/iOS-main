//
//  CoreDataPriceHistoryStorage.swift
//  OilPrice-Where
//
//  Copyright © 2026 sangwook park. All rights reserved.
//

import CoreData
import Foundation


final class CoreDataPriceHistoryStorage: PriceHistoryStorage {

    private let manager = DataManager.shared
    private let calendar = Calendar.current

    func record(stations: [GasStationSummary], oilType: String) async {
        guard stations.isNotEmpty else { return }

        let today = calendar.startOfDay(for: Date())
        let prices = Dictionary(
            stations.map { ($0.stationID, Double($0.price)) },
            uniquingKeysWith: { first, _ in first }
        )

        await withCheckedContinuation { continuation in
            manager.performBackgroundTask { [weak self] context in
                guard let self else {
                    continuation.resume()
                    return
                }

                // 같은 날 같은 유종은 한 건만 유지한다. 지도를 여러 번 움직여도
                // 기록이 부풀지 않아야 "어제 대비"의 기준일이 흐트러지지 않는다.
                let request: NSFetchRequest<PriceHistoryEntity> = PriceHistoryEntity.fetchRequest()
                request.predicate = NSPredicate(
                    format: "recordedDate == %@ AND oilType == %@ AND stationID IN %@",
                    today as NSDate, oilType, Array(prices.keys)
                )

                let existing = (try? context.fetch(request)) ?? []
                var remaining = prices

                for entity in existing {
                    guard let id = entity.stationID, let price = remaining.removeValue(forKey: id) else {
                        continue
                    }
                    entity.price = price
                }

                for (stationID, price) in remaining {
                    let entity = PriceHistoryEntity(context: context)
                    entity.stationID = stationID
                    entity.oilType = oilType
                    entity.price = price
                    entity.recordedDate = today
                }

                try? context.save()
                continuation.resume()
            }
        }
    }

    func priceChanges(stations: [GasStationSummary], oilType: String) -> [String: PriceChange] {
        guard stations.isNotEmpty else { return [:] }

        let today = calendar.startOfDay(for: Date())
        let stationIDs = stations.map(\.stationID)

        let request: NSFetchRequest<PriceHistoryEntity> = PriceHistoryEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "recordedDate < %@ AND oilType == %@ AND stationID IN %@",
            today as NSDate, oilType, stationIDs
        )
        request.sortDescriptors = [NSSortDescriptor(key: "recordedDate", ascending: false)]

        guard let entities = try? manager.fetch(request: request) else { return [:] }

        // 정렬이 최신순이므로 주유소별 첫 건이 곧 직전 기록이다.
        // 어제 앱을 켜지 않았다면 그저께가 기준이 되며, 그 날짜를 함께 돌려준다.
        var latestByStation: [String: PriceHistoryEntity] = [:]
        for entity in entities {
            guard let id = entity.stationID, latestByStation[id] == nil else { continue }
            latestByStation[id] = entity
        }

        return stations.reduce(into: [:]) { result, station in
            guard let previous = latestByStation[station.stationID],
                  let comparedDate = previous.recordedDate else {
                return
            }
            result[station.stationID] = PriceChange(
                delta: station.price - Int(previous.price),
                comparedDate: comparedDate
            )
        }
    }

    func pruneRecords(olderThan days: Int) async {
        guard let cutoff = calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: Date())) else {
            return
        }

        await withCheckedContinuation { continuation in
            manager.performBackgroundTask { context in
                let request: NSFetchRequest<NSFetchRequestResult> = PriceHistoryEntity.fetchRequest()
                request.predicate = NSPredicate(format: "recordedDate < %@", cutoff as NSDate)

                let delete = NSBatchDeleteRequest(fetchRequest: request)
                _ = try? context.execute(delete)
                try? context.save()
                continuation.resume()
            }
        }
    }
}
