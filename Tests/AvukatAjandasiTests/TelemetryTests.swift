/**
 * Created by 11Hopem
 * Copyright (c) 2026 11Hopem. All rights reserved.
 * Licensed under 11Hopem Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class TelemetryTests: XCTestCase {
    var logger: SecureLogger!

    override func setUp() {
        super.setUp()
        logger = SecureLogger()
    }

    func testScrubTurkishTCKNAndPhone() {
        let sensitiveText = "Müvekkil Ali Veli TCKN: 12345678901 ve telefon: 05321112233 duruşmaya katıldı."
        let scrubbed = logger.scrubSensitiveData(sensitiveText)

        XCTAssertFalse(scrubbed.contains("12345678901"))
        XCTAssertFalse(scrubbed.contains("05321112233"))
        XCTAssertTrue(scrubbed.contains("[TCKN_REDACTED]"))
        XCTAssertTrue(scrubbed.contains("[PHONE_REDACTED]"))
    }

    func testScrubCreditCardAndBearerToken() {
        let text = "Kart: 4543 1234 5678 9012 ile Bearer eyJhbGciOi token kullanıldı"
        let scrubbed = logger.scrubSensitiveData(text)

        XCTAssertFalse(scrubbed.contains("4543 1234 5678 9012"))
        XCTAssertFalse(scrubbed.contains("eyJhbGciOi"))
        XCTAssertTrue(scrubbed.contains("***CARD_REDACTED***"))
        XCTAssertTrue(scrubbed.contains("Bearer ***REDACTED***"))
    }

    func testLocalLoggingAppend() {
        let testTag = "TestRun"
        let testMessage = "Verification test message for local JSONL custody."

        logger.info(testMessage, tag: testTag)

        let logFileURL = logger.getLocalLogFileURL()
        XCTAssertTrue(FileManager.default.fileExists(atPath: logFileURL.path))

        if let content = try? String(contentsOf: logFileURL, encoding: .utf8) {
            XCTAssertTrue(content.contains(testMessage))
            XCTAssertTrue(content.contains(testTag))
            XCTAssertTrue(content.contains(FirebaseEcosystemConfig.projectId))
        } else {
            XCTFail("Could not read local log file")
        }
    }

    func testFirebaseEcosystemConfigAccount() {
        XCTAssertEqual(FirebaseEcosystemConfig.accountEmail, "umutocgdr@gmail.com")
        XCTAssertEqual(FirebaseEcosystemConfig.projectId, "hopem-software-cloud")
        XCTAssertEqual(FirebaseEcosystemConfig.bundleId, "com.11hopem.avukatajandasi")
        XCTAssertTrue(FirebaseEcosystemConfig.firestoreBaseUrl.contains("hopem-software-cloud"))
    }

    func testLogLevelsAndMethods() {
        logger.debug("Debug message", tag: "Test")
        logger.warning("Warning message", tag: "Test")
        logger.error("Error message", tag: "Test")
        logger.crash("App crash simulated", tag: "Test")
        logger.security("Unauthorized access attempt", tag: "Auth")
        logger.telemetry("Docket imported", tag: "CELSE")
        logger.visitor("Case detail opened", tag: "UI")
        logger.performance(metric: "sync_duration", durationMs: 145.2)

        let logFileURL = logger.getLocalLogFileURL()
        if let content = try? String(contentsOf: logFileURL, encoding: .utf8) {
            XCTAssertTrue(content.contains("Debug message"))
            XCTAssertTrue(content.contains("Warning message"))
            XCTAssertTrue(content.contains("Error message"))
            XCTAssertTrue(content.contains("App crash simulated"))
            XCTAssertTrue(content.contains("Unauthorized access attempt"))
            XCTAssertTrue(content.contains("Docket imported"))
            XCTAssertTrue(content.contains("Case detail opened"))
            XCTAssertTrue(content.contains("Metric: sync_duration - 145.2ms"))
        } else {
            XCTFail("Could not read local log file")
        }
    }

    func testLogEventJSONCodableRoundTrip() throws {
        let event = LogEvent(
            level: .warning,
            tag: "Network",
            message: "CELSE timeout handled gracefully",
            targetCollection: "app_logs",
            metadata: ["retryCount": "2"]
        )

        let data = try JSONEncoder().encode(event)
        let decoded = try JSONDecoder().decode(LogEvent.self, from: data)

        XCTAssertEqual(decoded.level, .warning)
        XCTAssertEqual(decoded.tag, "Network")
        XCTAssertEqual(decoded.targetCollection, "app_logs")
        XCTAssertEqual(decoded.message, "CELSE timeout handled gracefully")
        XCTAssertEqual(decoded.metadata?["retryCount"], "2")
        XCTAssertEqual(decoded.projectId, FirebaseEcosystemConfig.projectId)
    }

    func testScrubSensitiveDataEmailAndEdgeCases() {
        let input = "İletişim: avukat@ornek.com ve TCKN 98765432109, tel +90 532 999 88 77"
        let scrubbed = logger.scrubSensitiveData(input)

        XCTAssertFalse(scrubbed.contains("avukat@ornek.com"))
        XCTAssertFalse(scrubbed.contains("98765432109"))
        XCTAssertTrue(scrubbed.contains("[EMAIL_REDACTED]"))
        XCTAssertTrue(scrubbed.contains("[TCKN_REDACTED]"))
        XCTAssertTrue(scrubbed.contains("[PHONE_REDACTED]"))
    }
}
