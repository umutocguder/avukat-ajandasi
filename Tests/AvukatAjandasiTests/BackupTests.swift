/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class BackupTests: XCTestCase {

    func testCreateAutonomousBackupGeneratesVerifiedSnapshot() {
        let manager = CaseManager(preloadSampleDataIfEmpty: true)
        let backupURL = manager.createAutonomousBackup()
        XCTAssertNotNil(backupURL, "Autonomous backup URL should not be nil")

        let isIntact = manager.verifyBackupIntegrity()
        XCTAssertTrue(isIntact, "Backup integrity must be true")
    }

    func testRestoreFromLatestBackupRestoresState() {
        let manager = CaseManager(preloadSampleDataIfEmpty: true)
        let originalCaseCount = manager.cases.count
        XCTAssertGreaterThan(originalCaseCount, 0)

        _ = manager.createAutonomousBackup()

        let restored = manager.restoreFromLatestBackup()
        XCTAssertTrue(restored, "Restore from latest backup should succeed")
        XCTAssertEqual(manager.cases.count, originalCaseCount, "Restored case count should match original")
    }

    func testChecksumLogContainsSHA256() {
        let manager = CaseManager(preloadSampleDataIfEmpty: true)
        _ = manager.createAutonomousBackup()

        let backupDir = manager.getBackupDirectory()
        let auditFile = backupDir.appendingPathComponent("lexilaw_checksums.json")
        XCTAssertTrue(FileManager.default.fileExists(atPath: auditFile.path))

        if let data = try? Data(contentsOf: auditFile),
           let log = try? JSONDecoder().decode([CaseManager.BackupAuditEntry].self, from: data) {
            XCTAssertFalse(log.isEmpty)
            XCTAssertFalse(log[0].sha256.isEmpty)
            XCTAssertGreaterThan(log[0].casesCount, 0)
        } else {
            XCTFail("Failed to read and decode checksums audit log")
        }
    }
}
