/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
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
    }

    func testLogLevelsAndMethods() {
        logger.debug("Debug message", tag: "Test")
        logger.warning("Warning message", tag: "Test")
        logger.error("Error message", tag: "Test")

        let logFileURL = logger.getLocalLogFileURL()
        if let content = try? String(contentsOf: logFileURL, encoding: .utf8) {
            XCTAssertTrue(content.contains("Debug message"))
            XCTAssertTrue(content.contains("Warning message"))
            XCTAssertTrue(content.contains("Error message"))
        } else {
            XCTFail("Could not read local log file")
        }
    }

    func testLogEventJSONCodableRoundTrip() throws {
        let event = LogEvent(
            level: .warning,
            tag: "Network",
            message: "CELSE timeout handled gracefully",
            metadata: ["retryCount": "2"]
        )

        let data = try JSONEncoder().encode(event)
        let decoded = try JSONDecoder().decode(LogEvent.self, from: data)

        XCTAssertEqual(decoded.level, .warning)
        XCTAssertEqual(decoded.tag, "Network")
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
