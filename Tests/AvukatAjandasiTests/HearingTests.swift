/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class HearingTests: XCTestCase {

    func testHearingStatusProperties() {
        XCTAssertEqual(HearingStatus.scheduled.rawValue, "Bekliyor")
        XCTAssertEqual(HearingStatus.scheduled.badgeColorName, "blue")
        XCTAssertEqual(HearingStatus.scheduled.id, "Bekliyor")

        XCTAssertEqual(HearingStatus.attended.rawValue, "Katılım Sağlandı")
        XCTAssertEqual(HearingStatus.attended.badgeColorName, "green")

        XCTAssertEqual(HearingStatus.excused.rawValue, "Mazeret Sunuldu")
        XCTAssertEqual(HearingStatus.excused.badgeColorName, "orange")

        XCTAssertEqual(HearingStatus.postponed.rawValue, "Ertelendi")
        XCTAssertEqual(HearingStatus.postponed.badgeColorName, "yellow")

        XCTAssertEqual(HearingStatus.concluded.rawValue, "Karara Çıktı")
        XCTAssertEqual(HearingStatus.concluded.badgeColorName, "purple")

        XCTAssertEqual(HearingStatus.allCases.count, 5)
    }

    func testHearingDateAndTimeFormatting() {
        var components = DateComponents()
        components.year = 2026
        components.month = 10
        components.day = 14
        components.hour = 11
        components.minute = 45
        let calendar = Calendar(identifier: .gregorian)
        let testDate = calendar.date(from: components)!

        let hearing = Hearing(
            caseId: UUID(),
            courtName: "İstanbul 8. Asliye Hukuk",
            fileNumber: "2026/10 E.",
            clientName: "Ahmet Kaya",
            date: testDate,
            courtroom: "Salon 4"
        )

        XCTAssertEqual(hearing.formattedTime, "11:45")
        XCTAssertTrue(hearing.formattedDate.contains("2026"))
        XCTAssertTrue(hearing.formattedDate.contains("14"))
    }

    func testHearingJSONCodableRoundTrip() throws {
        let originalHearing = Hearing(
            caseId: UUID(),
            courtName: "Ankara 1. Fikri ve Sınai Haklar",
            fileNumber: "2026/22 E.",
            clientName: "Bilişim Ltd.",
            date: Date(),
            courtroom: "Salon 2",
            status: .scheduled,
            interlocutoryOrders: "Bilirkişi raporuna itiraz süresi verildi.",
            notes: "Vekil katıldı."
        )

        let data = try JSONEncoder().encode(originalHearing)
        let decoded = try JSONDecoder().decode(Hearing.self, from: data)

        XCTAssertEqual(decoded.id, originalHearing.id)
        XCTAssertEqual(decoded.courtName, originalHearing.courtName)
        XCTAssertEqual(decoded.fileNumber, originalHearing.fileNumber)
        XCTAssertEqual(decoded.courtroom, originalHearing.courtroom)
        XCTAssertEqual(decoded.status, originalHearing.status)
        XCTAssertEqual(decoded.interlocutoryOrders, originalHearing.interlocutoryOrders)
    }
}
