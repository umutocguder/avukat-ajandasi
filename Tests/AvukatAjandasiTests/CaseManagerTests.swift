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
}
