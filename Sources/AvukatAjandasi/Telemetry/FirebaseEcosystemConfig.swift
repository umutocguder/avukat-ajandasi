/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Central configuration for 11hopem cloud ecosystem and Firebase Crashlytics telemetry.
/// Strictly bound to umutocgdr@gmail.com Firebase Cloud Project.
public struct FirebaseEcosystemConfig: Sendable {
    public static let projectId = "hopem-software-cloud"
    public static let appName = "Avukat Ajandası (LexiLaw)"
    public static let bundleId = "com.11hopem.avukatajandasi"
    public static let accountEmail = "umutocgdr@gmail.com"
    public static let organization = "11 Hopem Software Ltd. Şti."
    public static let appVersion = "1.0.0"
    public static let buildNumber = "1"

    /// Endpoint for non-blocking telemetry event ingestion.
    public static let cloudLoggingEndpoint = "https://europe-west3-hopem-software-cloud.cloudfunctions.net/appTelemetricLog"
}
