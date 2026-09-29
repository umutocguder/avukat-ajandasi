/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class LegalDeadlineTests: XCTestCase {

    func testDeadlineTypeProperties() {
        XCTAssertEqual(DeadlineType.civilPleadingsResponse.defaultDays, 14)
        XCTAssertTrue(DeadlineType.civilPleadingsResponse.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.civilExpertObjection.defaultDays, 14)
        XCTAssertTrue(DeadlineType.civilExpertObjection.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.civilAppeal.defaultDays, 14)
        XCTAssertTrue(DeadlineType.civilAppeal.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.civilCassation.defaultDays, 14)
        XCTAssertTrue(DeadlineType.civilCassation.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.criminalAppeal.defaultDays, 7)
        XCTAssertTrue(DeadlineType.criminalAppeal.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.criminalCassation.defaultDays, 15)
        XCTAssertTrue(DeadlineType.criminalCassation.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.enforcementOrderObjection.defaultDays, 7)
        XCTAssertFalse(DeadlineType.enforcementOrderObjection.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.enforcementBillObjection.defaultDays, 5)
        XCTAssertFalse(DeadlineType.enforcementBillObjection.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.custom.defaultDays, 7)
        XCTAssertFalse(DeadlineType.custom.isJudicialRecessApplicableByDefault)

        XCTAssertEqual(DeadlineType.allCases.count, 9)
    }

    func testLegalDeadlineDaysRemainingAndBadges() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        // 1. Completed
        var deadline = LegalDeadline(
            title: "Cevap Dilekçesi",
            deadlineType: .civilPleadingsResponse,
            serviceDate: today,
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: calendar.date(byAdding: .day, value: 5, to: today)!,
            isCompleted: true
        )
        XCTAssertEqual(deadline.statusBadgeText, "Tamamlandı")

        // 2. Due today
        deadline.isCompleted = false
        deadline.calculatedDueDate = today
        XCTAssertEqual(deadline.daysRemaining, 0)
        XCTAssertEqual(deadline.statusBadgeText, "Bugün Son Gün!")

        // 3. Due tomorrow
        deadline.calculatedDueDate = calendar.date(byAdding: .day, value: 1, to: today)!
        XCTAssertEqual(deadline.daysRemaining, 1)
        XCTAssertEqual(deadline.statusBadgeText, "Yarın Son Gün")

        // 4. In 5 days
        deadline.calculatedDueDate = calendar.date(byAdding: .day, value: 5, to: today)!
        XCTAssertEqual(deadline.daysRemaining, 5)
        XCTAssertEqual(deadline.statusBadgeText, "5 Gün Kaldı")

        // 5. Overdue by 3 days
        deadline.calculatedDueDate = calendar.date(byAdding: .day, value: -3, to: today)!
        XCTAssertEqual(deadline.daysRemaining, -3)
        XCTAssertEqual(deadline.statusBadgeText, "3 Gün Geçti")
    }

    func testLegalDeadlineJSONCodableRoundTrip() throws {
        let originalDeadline = LegalDeadline(
            caseId: UUID(),
            title: "İstinaf Başvuru Dilekçesi",
            deadlineType: .civilAppeal,
            serviceDate: Date(),
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: Date().addingTimeInterval(86400 * 14),
            isExtendedByJudicialRecess: false,
            isCompleted: false,
            notes: "HMK m. 345 uyarınca"
        )

        let data = try JSONEncoder().encode(originalDeadline)
        let decoded = try JSONDecoder().decode(LegalDeadline.self, from: data)

        XCTAssertEqual(decoded.id, originalDeadline.id)
        XCTAssertEqual(decoded.title, originalDeadline.title)
        XCTAssertEqual(decoded.deadlineType, originalDeadline.deadlineType)
        XCTAssertEqual(decoded.statutoryDurationDays, originalDeadline.statutoryDurationDays)
        XCTAssertEqual(decoded.isSubjectToJudicialRecess, originalDeadline.isSubjectToJudicialRecess)
        XCTAssertEqual(decoded.isCompleted, originalDeadline.isCompleted)
        XCTAssertEqual(decoded.notes, originalDeadline.notes)
    }
}
