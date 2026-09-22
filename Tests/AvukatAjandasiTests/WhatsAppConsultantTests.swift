/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class WhatsAppConsultantTests: XCTestCase {
    var consultant: WhatsAppConsultant!

    override func setUp() {
        super.setUp()
        consultant = WhatsAppConsultant()
    }

    func testSanitizePhoneNumber() {
        // Leading zero format (Turkish mobile 0532...) -> 90532...
        XCTAssertEqual(consultant.sanitizePhoneNumber("05321112233"), "905321112233")

        // International format with plus (+90532...) -> 90532...
        XCTAssertEqual(consultant.sanitizePhoneNumber("+905321112233"), "905321112233")

        // 10 digits without leading zero (532...) -> 90532...
        XCTAssertEqual(consultant.sanitizePhoneNumber("5321112233"), "905321112233")

        // Formatted with spaces and dashes
        XCTAssertEqual(consultant.sanitizePhoneNumber("0 (532) 111-22-33"), "905321112233")
    }

    func testGenerateHearingUpdateMessage() {
        let msg = consultant.generateHearingUpdateMessage(
            clientName: "Murat Bey",
            courtName: "Ankara 1. Asliye Ticaret",
            fileNumber: "2024/45 E.",
            ordersSummary: "Bilirkişi heyeti inceleme yapacak.",
            attorneyName: "Av. Umut"
        )

        XCTAssertTrue(msg.contains("Sayın Murat Bey"))
        XCTAssertTrue(msg.contains("Ankara 1. Asliye Ticaret"))
        XCTAssertTrue(msg.contains("2024/45 E."))
        XCTAssertTrue(msg.contains("Bilirkişi heyeti inceleme yapacak."))
        XCTAssertTrue(msg.contains("Av. Umut"))
    }

    func testCreateWhatsAppURL() {
        let url = consultant.createWhatsAppURL(
            phoneNumber: "05321112233",
            messageText: "Duruşma gününüz 12 Mayıs"
        )

        XCTAssertNotNil(url)
        let urlString = url?.absoluteString ?? ""
        XCTAssertTrue(urlString.hasPrefix("https://wa.me/905321112233?text="))
        XCTAssertTrue(urlString.contains("%20") || urlString.contains("+"))
    }
}
