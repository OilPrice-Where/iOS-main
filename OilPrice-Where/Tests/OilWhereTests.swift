//
//  OilWhereTests.swift
//  OilWhereTests
//

import XCTest
@testable import OilWhere

final class OilWhereTests: XCTestCase {
    // MARK: - SettingType

    func test_fuelType_defaultValue_isGasoline() {
        XCTAssertEqual(SettingType.fuelType.defaultValue as? String, "B027")
    }
}
