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
}
