/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class AppointmentsTests: XCTestCase {
    var caseManager: CaseManager!

    override func setUp() {
        super.setUp()
        caseManager = CaseManager(preloadSampleDataIfEmpty: false)
        caseManager.appointments = []
    }

    func testAddAndFindAppointment() {
        let apptDate = Date().addingTimeInterval(86400) // tomorrow
        let appointment = ClientAppointment(
            clientName: "Ayşe Yılmaz",
            clientPhone: "+905321112233",
            appointmentDate: apptDate,
            durationMinutes: 45,
            topic: "Miras Taksim Sözleşmesi",
            notes: "Veraset ilamı getirilecek",
            location: .office,
            status: .scheduled
        )

        caseManager.addAppointment(appointment)

        XCTAssertEqual(caseManager.appointments.count, 1)
        XCTAssertEqual(caseManager.appointments.first?.clientName, "Ayşe Yılmaz")
        XCTAssertEqual(caseManager.appointments.first?.status, .scheduled)
        XCTAssertTrue(appointment.isUpcoming)
    }

    func testUpdateAppointmentStatus() {
        let appointment = ClientAppointment(
            clientName: "Mehmet Demir",
            clientPhone: "+905332223344",
            appointmentDate: Date().addingTimeInterval(3600),
            topic: "Kira Tahliye İhtarnamesi",
            status: .scheduled
        )
        caseManager.addAppointment(appointment)

        var updated = appointment
        updated.status = .completed
        caseManager.updateAppointment(updated)

        XCTAssertEqual(caseManager.appointments.first?.status, .completed)
    }

    func testDeleteAppointment() {
        let appointment = ClientAppointment(
            clientName: "Canan Çelik",
            clientPhone: "+905443334455",
            appointmentDate: Date().addingTimeInterval(7200),
            topic: "Ticari Arabuluculuk",
            status: .scheduled
        )
        caseManager.addAppointment(appointment)
        XCTAssertEqual(caseManager.appointments.count, 1)

        caseManager.deleteAppointment(id: appointment.id)
        XCTAssertEqual(caseManager.appointments.count, 0)
    }

    func testUpcomingAppointmentsFilter() {
        let pastAppt = ClientAppointment(
            clientName: "Geçmiş Randevu",
            clientPhone: "+905001112233",
            appointmentDate: Date().addingTimeInterval(-86400 * 3),
            topic: "Eski Görüşme",
            status: .scheduled
        )
        let futureAppt = ClientAppointment(
            clientName: "Gelecek Randevu",
            clientPhone: "+905004445566",
            appointmentDate: Date().addingTimeInterval(86400 * 2),
            topic: "Yeni Görüşme",
            status: .scheduled
        )

        caseManager.addAppointment(pastAppt)
        caseManager.addAppointment(futureAppt)

        let upcoming = caseManager.allUpcomingAppointments
        XCTAssertEqual(upcoming.count, 1)
        XCTAssertEqual(upcoming.first?.clientName, "Gelecek Randevu")
    }
}
