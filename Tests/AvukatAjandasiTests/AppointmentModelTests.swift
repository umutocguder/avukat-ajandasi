/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class AppointmentModelTests: XCTestCase {

    func testAppointmentStatusProperties() {
        XCTAssertEqual(AppointmentStatus.scheduled.rawValue, "Planlandı")
        XCTAssertEqual(AppointmentStatus.scheduled.iconName, "clock.badge.checkmark")

        XCTAssertEqual(AppointmentStatus.completed.rawValue, "Tamamlandı")
        XCTAssertEqual(AppointmentStatus.completed.iconName, "checkmark.circle.fill")

        XCTAssertEqual(AppointmentStatus.postponed.rawValue, "Ertelendi")
        XCTAssertEqual(AppointmentStatus.postponed.iconName, "arrow.clockwise.circle")

        XCTAssertEqual(AppointmentStatus.cancelled.rawValue, "İptal Edildi")
        XCTAssertEqual(AppointmentStatus.cancelled.iconName, "xmark.circle")

        XCTAssertEqual(AppointmentStatus.allCases.count, 4)
    }

    func testAppointmentLocationProperties() {
        XCTAssertEqual(AppointmentLocation.office.rawValue, "Ofis / Hukuk Bürosu")
        XCTAssertEqual(AppointmentLocation.office.iconName, "building.2.fill")

        XCTAssertEqual(AppointmentLocation.courthouse.rawValue, "Adliye / Mahkeme")
        XCTAssertEqual(AppointmentLocation.courthouse.iconName, "building.columns.fill")

        XCTAssertEqual(AppointmentLocation.online.rawValue, "Online / Görüntülü Görüşme")
        XCTAssertEqual(AppointmentLocation.online.iconName, "video.fill")

        XCTAssertEqual(AppointmentLocation.clientLocation.rawValue, "Müvekkil Adresi / Dış Mekan")
        XCTAssertEqual(AppointmentLocation.clientLocation.iconName, "mappin.and.ellipse")

        XCTAssertEqual(AppointmentLocation.allCases.count, 4)
    }

    func testAppointmentFormattingAndIsUpcoming() {
        var components = DateComponents()
        components.year = 2026
        components.month = 11
        components.day = 5
        components.hour = 14
        components.minute = 30
        let calendar = Calendar(identifier: .gregorian)
        let futureDate = calendar.date(from: components)!

        let appt = ClientAppointment(
            clientName: "Canan Yurt",
            clientPhone: "+905324445566",
            appointmentDate: futureDate,
            durationMinutes: 60,
            topic: "Dava Ön Görüşmesi",
            location: .office,
            status: .scheduled
        )

        XCTAssertEqual(appt.formattedTime, "14:30")
        XCTAssertTrue(appt.formattedDateTime.contains("14:30"))
        XCTAssertTrue(appt.formattedDateTime.contains("2026"))

        // Scheduled in future -> isUpcoming == true
        XCTAssertTrue(appt.isUpcoming)

        // Cancelled in future -> isUpcoming == false
        var cancelledAppt = appt
        cancelledAppt.status = .cancelled
        XCTAssertFalse(cancelledAppt.isUpcoming)
    }

    func testAppointmentJSONCodableRoundTrip() throws {
        let original = ClientAppointment(
            clientName: "Serkan Doğan",
            clientPhone: "+905553332211",
            appointmentDate: Date(),
            durationMinutes: 30,
            topic: "Tazminat Hesaplama",
            notes: "Ek belgeler incelenecek.",
            location: .online,
            status: .scheduled
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(ClientAppointment.self, from: data)

        XCTAssertEqual(decoded.id, original.id)
        XCTAssertEqual(decoded.clientName, original.clientName)
        XCTAssertEqual(decoded.clientPhone, original.clientPhone)
        XCTAssertEqual(decoded.durationMinutes, original.durationMinutes)
        XCTAssertEqual(decoded.topic, original.topic)
        XCTAssertEqual(decoded.location, original.location)
        XCTAssertEqual(decoded.status, original.status)
        XCTAssertEqual(decoded.notes, original.notes)
    }
}
