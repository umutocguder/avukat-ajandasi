/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class CaseManagerTests: XCTestCase {
    var manager: CaseManager!

    override func setUp() {
        super.setUp()
        // Initialize without auto-seeding to keep test state isolated
        manager = CaseManager(preloadSampleDataIfEmpty: false)
        manager.cases = []
    }

    func testAddAndFindCase() {
        let newCase = CaseFile(
            fileNumber: "2026/100 E.",
            courtName: "Ankara 2. Asliye Hukuk Mahkemesi",
            caseType: .civil,
            clientName: "Ayşe Çelik",
            clientPhone: "+905559998877",
            clientRole: .plaintiff,
            opponentName: "Zeynep Demir",
            subject: "Tapu İptal ve Tescil"
        )

        manager.addCase(newCase)

        XCTAssertEqual(manager.cases.count, 1)
        XCTAssertEqual(manager.cases.first?.fileNumber, "2026/100 E.")
        XCTAssertEqual(manager.cases.first?.clientName, "Ayşe Çelik")
    }

    func testUpdateCase() {
        let id = UUID()
        var newCase = CaseFile(
            id: id,
            fileNumber: "2026/101 E.",
            courtName: "İzmir 4. İş Mahkemesi",
            clientName: "Kemal Sunal",
            currentStage: .pleadings
        )
        manager.addCase(newCase)

        newCase.currentStage = .investigation
        newCase.opponentAttorney = "Av. Ali Veli"
        manager.updateCase(newCase)

        XCTAssertEqual(manager.cases.first?.currentStage, .investigation)
        XCTAssertEqual(manager.cases.first?.opponentAttorney, "Av. Ali Veli")
    }

    func testDeleteCase() {
        let id = UUID()
        let newCase = CaseFile(
            id: id,
            fileNumber: "2026/102 E.",
            courtName: "Bursa 1. Asliye Ticaret",
            clientName: "Mehmet Öz"
        )
        manager.addCase(newCase)
        XCTAssertEqual(manager.cases.count, 1)

        manager.deleteCase(id: id)
        XCTAssertTrue(manager.cases.isEmpty)
    }

    func testAddHearingAndSort() {
        let caseId = UUID()
        let newCase = CaseFile(
            id: caseId,
            fileNumber: "2026/103 E.",
            courtName: "Antalya 3. Ağır Ceza",
            clientName: "Caner Erkin"
        )
        manager.addCase(newCase)

        let date1 = Date().addingTimeInterval(86400 * 5)
        let date2 = Date().addingTimeInterval(86400 * 2)

        let h1 = Hearing(caseId: caseId, courtName: newCase.courtName, fileNumber: newCase.fileNumber, clientName: newCase.clientName, date: date1)
        let h2 = Hearing(caseId: caseId, courtName: newCase.courtName, fileNumber: newCase.fileNumber, clientName: newCase.clientName, date: date2)

        manager.addHearing(to: caseId, hearing: h1)
        manager.addHearing(to: caseId, hearing: h2)

        guard let firstHearing = manager.cases.first?.hearings.first else {
            XCTFail("No hearings found")
            return
        }
        // h2 (2 days later) should come before h1 (5 days later)
        XCTAssertEqual(firstHearing.id, h2.id)
    }

    func testSearchAndFilterCases() {
        let case1 = CaseFile(
            fileNumber: "2026/201 E.",
            courtName: "İstanbul 1. Fikri ve Sınai Haklar",
            caseType: .civil,
            clientName: "Tarkan Tevetoğlu",
            opponentName: "Müzik Yapım A.Ş."
        )
        let case2 = CaseFile(
            fileNumber: "2026/202 E.",
            courtName: "İstanbul 2. Ağır Ceza",
            caseType: .criminal,
            clientName: "Sezen Aksu",
            opponentName: "K.H."
        )
        manager.addCase(case1)
        manager.addCase(case2)

        // Search text
        manager.searchText = "Tarkan"
        XCTAssertEqual(manager.filteredCases.count, 1)
        XCTAssertEqual(manager.filteredCases.first?.clientName, "Tarkan Tevetoğlu")

        // Reset search and test type filter
        manager.searchText = ""
        manager.selectedTypeFilter = .criminal
        XCTAssertEqual(manager.filteredCases.count, 1)
        XCTAssertEqual(manager.filteredCases.first?.clientName, "Sezen Aksu")
    }

    func testDeadlineCRUDAndToggle() {
        let caseId = UUID()
        let testCase = CaseFile(
            id: caseId,
            fileNumber: "2026/300 E.",
            courtName: "İstanbul 12. Asliye Hukuk",
            clientName: "Murat Can"
        )
        manager.addCase(testCase)

        let d1 = LegalDeadline(
            caseId: caseId,
            title: "Bilirkişi İtiraz",
            deadlineType: .civilExpertObjection,
            serviceDate: Date(),
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: Date().addingTimeInterval(86400 * 14)
        )

        manager.addDeadline(to: caseId, deadline: d1)
        XCTAssertEqual(manager.cases.first?.deadlines.count, 1)
        XCTAssertFalse(manager.cases.first?.deadlines.first?.isCompleted ?? true)

        // Toggle completion
        manager.toggleDeadline(caseId: caseId, deadlineId: d1.id)
        XCTAssertTrue(manager.cases.first?.deadlines.first?.isCompleted ?? false)

        // Toggle back
        manager.toggleDeadline(caseId: caseId, deadlineId: d1.id)
        XCTAssertFalse(manager.cases.first?.deadlines.first?.isCompleted ?? true)
    }

    func testAllUpcomingDeadlinesSorting() {
        let caseId = UUID()
        let testCase = CaseFile(
            id: caseId,
            fileNumber: "2026/301 E.",
            courtName: "İzmir 2. Ticaret",
            clientName: "Mert Taş"
        )
        manager.addCase(testCase)

        let d1 = LegalDeadline(
            caseId: caseId,
            title: "Daha İleri Süre",
            deadlineType: .civilAppeal,
            serviceDate: Date(),
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: Date().addingTimeInterval(86400 * 10)
        )
        let d2 = LegalDeadline(
            caseId: caseId,
            title: "Daha Yakın Süre",
            deadlineType: .enforcementBillObjection,
            serviceDate: Date(),
            statutoryDurationDays: 5,
            isSubjectToJudicialRecess: false,
            calculatedDueDate: Date().addingTimeInterval(86400 * 3)
        )
        let dCompleted = LegalDeadline(
            caseId: caseId,
            title: "Tamamlanan Süre",
            deadlineType: .criminalAppeal,
            serviceDate: Date(),
            statutoryDurationDays: 7,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: Date().addingTimeInterval(86400 * 1),
            isCompleted: true
        )

        manager.addDeadline(to: caseId, deadline: d1)
        manager.addDeadline(to: caseId, deadline: d2)
        manager.addDeadline(to: caseId, deadline: dCompleted)

        let upcoming = manager.allUpcomingDeadlines
        // Completed deadline should be excluded
        XCTAssertEqual(upcoming.count, 2)
        // d2 (3 days) must come before d1 (10 days)
        XCTAssertEqual(upcoming.first?.id, d2.id)
    }

    func testUpdateHearing() {
        let caseId = UUID()
        let testCase = CaseFile(
            id: caseId,
            fileNumber: "2026/302 E.",
            courtName: "Ankara 5. İş",
            clientName: "Burak Alp"
        )
        manager.addCase(testCase)

        let hearing = Hearing(
            caseId: caseId,
            courtName: testCase.courtName,
            fileNumber: testCase.fileNumber,
            clientName: testCase.clientName,
            date: Date().addingTimeInterval(86400),
            courtroom: "Salon 1",
            status: .scheduled
        )
        manager.addHearing(to: caseId, hearing: hearing)

        var updated = hearing
        updated.courtroom = "Salon 9 (Değişti)"
        updated.status = .attended
        manager.updateHearing(in: caseId, hearing: updated)

        let savedHearing = manager.cases.first?.hearings.first
        XCTAssertEqual(savedHearing?.courtroom, "Salon 9 (Değişti)")
        XCTAssertEqual(savedHearing?.status, .attended)
    }

    func testDiskPersistenceRoundTrip() {
        let testCase = CaseFile(
            fileNumber: "2026/999 E.",
            courtName: "Yargıtay 9. Hukuk Dairesi",
            clientName: "Test Müvekkil",
            notes: "Kalıcı veri testi"
        )
        manager.addCase(testCase)
        manager.saveToDisk()

        // Create new manager instance and load
        let newManager = CaseManager(preloadSampleDataIfEmpty: false)
        XCTAssertTrue(newManager.cases.contains(where: { $0.fileNumber == "2026/999 E." }))

        // Clean up
        manager.deleteCase(id: testCase.id)
    }
}
