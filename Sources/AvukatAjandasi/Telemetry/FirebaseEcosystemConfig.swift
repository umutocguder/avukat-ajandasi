/**
 * Created by 11Hopem
 * Copyright (c) 2026 11Hopem. All rights reserved.
 * Licensed under 11Hopem Proprietary License.
 */

import Foundation

/// Central configuration for 11Hopem cloud ecosystem and Firebase Crashlytics telemetry.
/// Strictly bound to umutocgdr@gmail.com Firebase Cloud Project.
public struct FirebaseEcosystemConfig: Sendable {
    public static let projectId = "hopem-software-cloud"
    public static let projectNumber = "691994382715"
    public static let appName = "Avukat Ajandası (LexiLaw)"
    public static let bundleId = "com.11hopem.avukatajandasi"
    public static let googleAppId = "1:691994382715:ios:c0b9b10ad64a2e0f232dde"
    public static let apiKey = "AIzaSyDzrpB6HxJFyi6qBtjldlS9OcJrGuJwF8s"
    public static let accountEmail = "umutocgdr@gmail.com"
    public static let organization = "11Hopem"
    public static let appVersion = "1.0.0"
    public static let buildNumber = "1"

    /// Cloud Firestore REST API endpoint base URL
    public static let firestoreBaseUrl = "https://firestore.googleapis.com/v1/projects/hopem-software-cloud/databases/(default)/documents"

    /// Endpoint for non-blocking telemetry event ingestion.
    public static let cloudLoggingEndpoint = "https://europe-west3-hopem-software-cloud.cloudfunctions.net/appTelemetricLog"
}
