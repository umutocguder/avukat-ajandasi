/**
 * Created by 11Hopem
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11Hopem Proprietary License.
 */

import XCTest
import SwiftUI
@testable import AvukatAjandasi

final class PlatformExtensionsTests: XCTestCase {

    func testThemeColorDefinitions() {
        XCTAssertNotNil(Color.pinkPrimary)
        XCTAssertNotNil(Color.pinkSecondary)
        XCTAssertNotNil(Color.appBackground)
        XCTAssertNotNil(Color.cardBackground)
        XCTAssertNotNil(Color.cardBorder)
        XCTAssertNotNil(Color.textPrimary)
        XCTAssertNotNil(Color.textSecondary)
        XCTAssertNotNil(Color.chipBackground)

        // Compatibility aliases
        XCTAssertNotNil(Color.pinkBackground)
        XCTAssertNotNil(Color.pinkCard)
        XCTAssertNotNil(Color.pinkBorder)
    }

    func testGradients() {
        XCTAssertNotNil(LinearGradient.pinkButtonGradient)
        XCTAssertNotNil(LinearGradient.pinkCoverGradient)
    }
}
