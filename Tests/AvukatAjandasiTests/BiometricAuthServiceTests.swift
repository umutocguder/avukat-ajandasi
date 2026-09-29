/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import XCTest
@testable import AvukatAjandasi

final class BiometricAuthServiceTests: XCTestCase {

    func testInitialState() {
        let service = BiometricAuthService()
        XCTAssertFalse(service.isUnlocked)
        XCTAssertNil(service.errorMessage)
        XCTAssertFalse(service.biometricType.isEmpty)
    }

    func testLockImmediately() {
        let service = BiometricAuthService()
        service.isUnlocked = true

        let expectation = expectation(description: "Lock state updated on main queue")
        service.lockImmediately()

        DispatchQueue.main.async {
            XCTAssertFalse(service.isUnlocked)
            expectation.fulfill()
        }

        waitForExpectations(timeout: 1.0)
    }

    func testDetectBiometricTypeExecution() {
        let service = BiometricAuthService()
        service.detectBiometricType()
        XCTAssertFalse(service.biometricType.isEmpty)
    }
}
