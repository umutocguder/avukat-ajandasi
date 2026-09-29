/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class CaseFileTests: XCTestCase {

    func testCaseTypeProperties() {
        XCTAssertEqual(CaseType.civil.rawValue, "Hukuk")
        XCTAssertEqual(CaseType.civil.iconName, "building.columns.fill")
        XCTAssertEqual(CaseType.civil.id, "Hukuk")

        XCTAssertEqual(CaseType.criminal.rawValue, "Ceza")
        XCTAssertEqual(CaseType.criminal.iconName, "shield.lefthalf.filled")

        XCTAssertEqual(CaseType.labor.rawValue, "İş")
        XCTAssertEqual(CaseType.labor.iconName, "briefcase.fill")

        XCTAssertEqual(CaseType.enforcement.rawValue, "İcra")
        XCTAssertEqual(CaseType.enforcement.iconName, "banknote.fill")

        XCTAssertEqual(CaseType.family.rawValue, "Aile")
        XCTAssertEqual(CaseType.family.iconName, "person.2.fill")

        XCTAssertEqual(CaseType.commercial.rawValue, "Ticaret")
        XCTAssertEqual(CaseType.commercial.iconName, "chart.bar.xaxis")

        XCTAssertEqual(CaseType.administrative.rawValue, "İdare")
        XCTAssertEqual(CaseType.administrative.iconName, "flag.fill")

        XCTAssertEqual(CaseType.allCases.count, 7)
    }

    func testClientRoleCases() {
        XCTAssertEqual(ClientRole.plaintiff.rawValue, "Davacı")
        XCTAssertEqual(ClientRole.defendant.rawValue, "Davalı")
        XCTAssertEqual(ClientRole.complainant.rawValue, "Müşteki")
        XCTAssertEqual(ClientRole.accused.rawValue, "Sanık")
        XCTAssertEqual(ClientRole.intervenor.rawValue, "Katılan")
        XCTAssertEqual(ClientRole.creditor.rawValue, "Alacaklı")
        XCTAssertEqual(ClientRole.debtor.rawValue, "Borçlu")
        XCTAssertEqual(ClientRole.thirdParty.rawValue, "3. Şahıs")
        XCTAssertEqual(ClientRole.allCases.count, 8)
    }

    func testCaseStageCases() {
        XCTAssertEqual(CaseStage.filing.rawValue, "Dava Açılışı")
        XCTAssertEqual(CaseStage.pleadings.rawValue, "Dilekçeler Teatisi")
        XCTAssertEqual(CaseStage.preliminaryHearing.rawValue, "Ön İnceleme")
        XCTAssertEqual(CaseStage.investigation.rawValue, "Tahkikat")
        XCTAssertEqual(CaseStage.expertReview.rawValue, "Bilirkişi İncelemesi")
        XCTAssertEqual(CaseStage.oralArgument.rawValue, "Sözlü Yargılama")
        XCTAssertEqual(CaseStage.judgment.rawValue, "Hüküm / Gerekçeli Karar")
        XCTAssertEqual(CaseStage.regionalCourtOfAppeals.rawValue, "İstinaf")
        XCTAssertEqual(CaseStage.courtOfCassation.rawValue, "Yargıtay")
        XCTAssertEqual(CaseStage.enforcement.rawValue, "İnfaz / Tahsilat")
        XCTAssertEqual(CaseStage.closed.rawValue, "Kapandı / Arşiv")
        XCTAssertEqual(CaseStage.allCases.count, 11)
    }

    func testRemainingFeeCalculation() {
        var caseFile = CaseFile(
            fileNumber: "2026/10 E.",
            courtName: "İstanbul 1. Asliye Hukuk",
            clientName: "Ali Yılmaz",
            attorneyFee: 50_000,
            paidFee: 20_000
        )
        XCTAssertEqual(caseFile.remainingFee, 30_000)

        // Fully paid
        caseFile.paidFee = 50_000
        XCTAssertEqual(caseFile.remainingFee, 0)

        // Overpaid (should not go below zero)
        caseFile.paidFee = 60_000
        XCTAssertEqual(caseFile.remainingFee, 0)

        // Zero initial fee
        caseFile.attorneyFee = 0
        caseFile.paidFee = 0
        XCTAssertEqual(caseFile.remainingFee, 0)
    }

    func testCaseFileJSONCodableRoundTrip() throws {
        let originalCase = CaseFile(
            fileNumber: "2026/99 E.",
            courtName: "Bakırköy 3. Asliye Ticaret",
            caseType: .commercial,
            clientName: "Delta Lojistik",
            clientPhone: "+905321112233",
            clientRole: .plaintiff,
            opponentName: "Beta Dağıtım",
            opponentAttorney: "Av. Murat Ak",
            currentStage: .investigation,
            subject: "İtirazın İptali",
            claimAmount: 250_000,
            attorneyFee: 40_000,
            paidFee: 15_000,
            expensesAdvance: 5_000,
            notes: "İlk celse tamamlandı."
        )

        let encoder = JSONEncoder()
        let data = try encoder.encode(originalCase)

        let decoder = JSONDecoder()
        let decodedCase = try decoder.decode(CaseFile.self, from: data)

        XCTAssertEqual(decodedCase.id, originalCase.id)
        XCTAssertEqual(decodedCase.fileNumber, originalCase.fileNumber)
        XCTAssertEqual(decodedCase.courtName, originalCase.courtName)
        XCTAssertEqual(decodedCase.caseType, originalCase.caseType)
        XCTAssertEqual(decodedCase.clientName, originalCase.clientName)
        XCTAssertEqual(decodedCase.clientRole, originalCase.clientRole)
        XCTAssertEqual(decodedCase.remainingFee, 25_000)
        XCTAssertEqual(decodedCase.notes, originalCase.notes)
    }
}
