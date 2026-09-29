/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class CelseSyncTests: XCTestCase {
  var caseManager: CaseManager!
  var celseService: CelseSyncService!
  
  override func setUp() {
    super.setUp()
    caseManager = CaseManager(preloadSampleDataIfEmpty: false)
    caseManager.cases = []
    celseService = CelseSyncService()
  }
  
  func testCelseSyncAddsHearingWhenNoneExists() async {
    let testCase = CaseFile(
      fileNumber: "2026/101 E.",
      courtName: "Ankara 3. Ticaret Mahkemesi",
      caseType: .commercial,
            clientName: "Atlas Lojistik A.Ş.",
            clientPhone: "+905329998877",
            clientRole: .plaintiff,
            opponentName: "Küre Taşımacılık Ltd.",
            currentStage: .investigation,
            subject: "Navlun ve Sigorta Tazminatı",
            hearings: []
        )
        caseManager.addCase(testCase)

        XCTAssertEqual(caseManager.cases.first?.hearings.count, 0)

        let report = await celseService.syncHearings(with: caseManager)

        XCTAssertEqual(report.newlyAddedHearingsCount, 1)
        XCTAssertEqual(caseManager.cases.first?.hearings.count, 1)
        XCTAssertTrue(caseManager.cases.first?.hearings.first?.interlocutoryOrders.contains("CELSE") ?? false)
    }

    func testCelseSyncDoesNotDuplicateExistingFutureHearing() async {
        let futureDate = Date().addingTimeInterval(86400 * 20)
        let existingHearing = Hearing(
            caseId: UUID(),
            courtName: "İzmir 1. Asliye Hukuk",
            fileNumber: "2026/50 E.",
            clientName: "Zeynep Er",
            date: futureDate,
            courtroom: "Salon 2",
            status: .scheduled
        )
        let testCase = CaseFile(
            fileNumber: "2026/50 E.",
            courtName: "İzmir 1. Asliye Hukuk",
            caseType: .civil,
            clientName: "Zeynep Er",
            clientPhone: "+905331112233",
            clientRole: .defendant,
            opponentName: "Ege Yapı",
            currentStage: .investigation,
            subject: "Tapu İptal ve Tescil",
            hearings: [existingHearing]
        )
        caseManager.addCase(testCase)

        let report = await celseService.syncHearings(with: caseManager)

        // Since it already has a future scheduled hearing, no new hearing should be created
        XCTAssertEqual(report.newlyAddedHearingsCount, 0)
        XCTAssertEqual(caseManager.cases.first?.hearings.count, 1)
    }

    func testCelseSyncWithImportNewDockets() async {
        // Start with empty cases
        caseManager.cases = []

        let report = await celseService.syncHearings(with: caseManager, importNewDockets: true)

        XCTAssertGreaterThan(report.newlyAddedHearingsCount, 0)
        XCTAssertGreaterThanOrEqual(caseManager.cases.count, 2)
        XCTAssertTrue(caseManager.cases.contains { $0.caseType == .commercial })
        XCTAssertTrue(caseManager.cases.contains { $0.caseType == .labor })
        XCTAssertTrue(report.message.contains("CELSE"))
    }

    func testCelseSyncReportProperties() {
        let report = CelseSyncReport(
            newlyAddedHearingsCount: 2,
            updatedHearingsCount: 1,
            totalCheckedCasesCount: 5,
            message: "Test Başarılı"
        )
        XCTAssertEqual(report.newlyAddedHearingsCount, 2)
        XCTAssertEqual(report.updatedHearingsCount, 1)
        XCTAssertEqual(report.totalCheckedCasesCount, 5)
        XCTAssertEqual(report.message, "Test Başarılı")
    }
}
