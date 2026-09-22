/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class DeadlineCalculatorTests: XCTestCase {
    var calculator: DeadlineCalculator!
    var calendar: Calendar!

    override func setUp() {
        super.setUp()
        calculator = DeadlineCalculator()
        calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "tr_TR")
        calendar.timeZone = TimeZone(identifier: "Europe/Istanbul")!
    }

    func testStandardCivilDeadlineWithoutRecess() {
        // Service on Wednesday, 11 March 2026. 14-day appeal deadline -> Wednesday, 25 March 2026.
        var comp = DateComponents()
        comp.year = 2026
        comp.month = 3
        comp.day = 11
        guard let serviceDate = calendar.date(from: comp) else {
            XCTFail("Failed to build service date")
            return
        }

        let result = calculator.calculateDeadline(
            serviceDate: serviceDate,
            durationDays: 14,
            isSubjectToJudicialRecess: true,
            calendar: calendar
        )

        let dueMonth = calendar.component(.month, from: result.finalDueDate)
        let dueDay = calendar.component(.day, from: result.finalDueDate)

        XCTAssertEqual(dueMonth, 3)
        XCTAssertEqual(dueDay, 25)
        XCTAssertFalse(result.isExtendedByJudicialRecess)
    }

    func testJudicialRecessExtensionHMKm104() {
        // Service on 10 July 2026. 14-day appeal deadline falls on 24 July 2026 (inside Adli Tatil: 20 July - 31 August).
        // Under HMK m. 104, it must extend to 7 September!
        var comp = DateComponents()
        comp.year = 2026
        comp.month = 7
        comp.day = 10
        guard let serviceDate = calendar.date(from: comp) else {
            XCTFail("Failed to build service date")
            return
        }

        let result = calculator.calculateDeadline(
            serviceDate: serviceDate,
            durationDays: 14,
            isSubjectToJudicialRecess: true,
            calendar: calendar
        )

        let dueMonth = calendar.component(.month, from: result.finalDueDate)
        let dueDay = calendar.component(.day, from: result.finalDueDate)

        XCTAssertTrue(result.isExtendedByJudicialRecess)
        XCTAssertEqual(dueMonth, 9)
        // In 2026, September 7 is Monday, so it remains September 7
        XCTAssertEqual(dueDay, 7)
    }

    func testJudicialRecessIgnoredWhenNotSubject() {
        // Same date as above, but for an enforcement/criminal matter not subject to recess
        var comp = DateComponents()
        comp.year = 2026
        comp.month = 7
        comp.day = 10
        guard let serviceDate = calendar.date(from: comp) else {
            XCTFail("Failed to build service date")
            return
        }

        let result = calculator.calculateDeadline(
            serviceDate: serviceDate,
            durationDays: 14,
            isSubjectToJudicialRecess: false,
            calendar: calendar
        )

        let dueMonth = calendar.component(.month, from: result.finalDueDate)
        let dueDay = calendar.component(.day, from: result.finalDueDate)

        XCTAssertFalse(result.isExtendedByJudicialRecess)
        XCTAssertEqual(dueMonth, 7)
        XCTAssertEqual(dueDay, 24)
    }

    func testWeekendRolloverHMKm93() {
        // Service on Friday, 6 February 2026. 8-day deadline falls on Saturday, 14 February 2026.
        // Must roll over to Monday, 16 February 2026!
        var comp = DateComponents()
        comp.year = 2026
        comp.month = 2
        comp.day = 6
        guard let serviceDate = calendar.date(from: comp) else {
            XCTFail("Failed to build service date")
            return
        }

        let result = calculator.calculateDeadline(
            serviceDate: serviceDate,
            durationDays: 8,
            isSubjectToJudicialRecess: false,
            calendar: calendar
        )

        let dueMonth = calendar.component(.month, from: result.finalDueDate)
        let dueDay = calendar.component(.day, from: result.finalDueDate)
        let weekday = calendar.component(.weekday, from: result.finalDueDate)

        XCTAssertEqual(dueMonth, 2)
        XCTAssertEqual(dueDay, 16)
        XCTAssertEqual(weekday, 2) // Monday
        XCTAssertTrue(result.isRolledOverWeekendOrHoliday)
    }

    func testPublicHolidayDetection() {
        var comp = DateComponents()
        comp.year = 2026
        comp.month = 10
        comp.day = 29 // 29 Ekim Cumhuriyet Bayramı
        let date = calendar.date(from: comp)!

        XCTAssertTrue(calculator.isTurkishFixedPublicHoliday(date, calendar: calendar))
    }
}
