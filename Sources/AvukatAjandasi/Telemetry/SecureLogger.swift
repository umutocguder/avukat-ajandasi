/**
 * Created by 11Hopem
 * Copyright (c) 2026 11Hopem. All rights reserved.
 * Licensed under 11Hopem Proprietary License.
 */

import Foundation

/// Severity level for internal telemetry and diagnostics.
public enum LogLevel: String, Codable, Sendable {
    case debug = "DEBUG"
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
    case fatal = "FATAL"
    case crash = "CRASH"
    case security = "SECURITY"
    case telemetry = "TELEMETRY"
    case visitor = "VISITOR"
    case performance = "PERF"
}

/// A structured telemetry event logged locally and mirrored to Firebase.
public struct LogEvent: Codable, Sendable {
    public let timestamp: String
    public let level: LogLevel
    public let tag: String
    public let targetCollection: String
    public let message: String
    public let metadata: [String: String]?
    public let appVersion: String
    public let projectId: String

    public init(
        level: LogLevel,
        tag: String,
        message: String,
        targetCollection: String = "app_logs",
        metadata: [String: String]? = nil
    ) {
        let formatter = ISO8601DateFormatter()
        self.timestamp = formatter.string(from: Date())
        self.level = level
        self.tag = tag
        self.targetCollection = targetCollection
        self.message = message
        self.metadata = metadata
        self.appVersion = FirebaseEcosystemConfig.appVersion
        self.projectId = FirebaseEcosystemConfig.projectId
    }
}

/// Embedded dual-tier telemetry logger (100% Local Data Custody + Zero-Crash Cloud Reporting).
/// Designed strictly according to Rule 7 (In-Project Firebase / Crashlytics Standard).
public final class SecureLogger: @unchecked Sendable {
    public static let shared = SecureLogger()

    private let fileManager = FileManager.default
    private let logFileName = "telemetry_events.jsonl"
    private let lock = NSLock()
    private let session: URLSession
    private var offlineQueue: [[String: Any]] = []

    public static var logDirectoryOverride: URL?

    public init(session: URLSession = .shared) {
        self.session = session
        cleanLegacyDocumentsLogs()
    }

    private func cleanLegacyDocumentsLogs() {
        let paths = fileManager.urls(for: .documentDirectory, in: .userDomainMask)
        guard let docs = paths.first else { return }
        let legacyLogFile = docs.appendingPathComponent("logs/telemetry_events.jsonl")
        if fileManager.fileExists(atPath: legacyLogFile.path) {
            try? fileManager.removeItem(at: legacyLogFile)
            let legacyLogDir = docs.appendingPathComponent("logs")
            if let contents = try? fileManager.contentsOfDirectory(atPath: legacyLogDir.path), contents.isEmpty {
                try? fileManager.removeItem(at: legacyLogDir)
            }
        }
    }

    /// Logs a debug event.
    public func debug(_ message: String, tag: String = "App", metadata: [String: String]? = nil) {
        log(level: .debug, tag: tag, message: message, targetCollection: "app_logs", metadata: metadata)
    }

    /// Logs an informational event.
    public func info(_ message: String, tag: String = "App", metadata: [String: String]? = nil) {
        log(level: .info, tag: tag, message: message, targetCollection: "app_logs", metadata: metadata)
    }

    /// Logs a warning event.
    public func warning(_ message: String, tag: String = "App", metadata: [String: String]? = nil) {
        log(level: .warning, tag: tag, message: message, targetCollection: "app_logs", metadata: metadata)
    }

    /// Logs an error or non-fatal exception event.
    public func error(_ message: String, tag: String = "App", metadata: [String: String]? = nil) {
        log(level: .error, tag: tag, message: message, targetCollection: "app_logs", metadata: metadata)
    }

    /// Logs a crash or fatal application event.
    public func crash(_ message: String, tag: String = "App", metadata: [String: String]? = nil) {
        log(level: .crash, tag: tag, message: message, targetCollection: "crash_logs", metadata: metadata)
    }

    /// Logs a security audit event.
    public func security(_ message: String, tag: String = "Security", metadata: [String: String]? = nil) {
        log(level: .security, tag: tag, message: message, targetCollection: "security_audit_logs", metadata: metadata)
    }

    /// Logs a telemetry / usage metric event.
    public func telemetry(_ message: String, tag: String = "Telemetry", metadata: [String: String]? = nil) {
        log(level: .telemetry, tag: tag, message: message, targetCollection: "telemetry_logs", metadata: metadata)
    }

    /// Logs a client/visitor analytics event.
    public func visitor(_ message: String, tag: String = "Visitor", metadata: [String: String]? = nil) {
        log(level: .visitor, tag: tag, message: message, targetCollection: "visitor_logs", metadata: metadata)
    }

    /// Logs execution duration for latency tracking.
    public func performance(metric: String, durationMs: Double, metadata: [String: String]? = nil) {
        var meta = metadata ?? [:]
        meta["metric"] = metric
        meta["durationMs"] = String(format: "%.2f", durationMs)
        log(level: .performance, tag: "Performance", message: "Metric: \(metric) - \(durationMs)ms", targetCollection: "telemetry_logs", metadata: meta)
    }

    /// Core logging method: writes to local JSONL and dispatches non-blocking cloud reporting.
    public func log(
        level: LogLevel,
        tag: String,
        message: String,
        targetCollection: String = "app_logs",
        metadata: [String: String]? = nil
    ) {
        // Scrub any sensitive data (Avukatlık Kanunu m. 36 privacy compliance)
        let sanitizedMessage = scrubSensitiveData(message)
        var sanitizedMeta: [String: String]? = nil
        if let meta = metadata {
            var scrubbedDict: [String: String] = [:]
            for (k, v) in meta {
                scrubbedDict[k] = scrubSensitiveData(v)
            }
            sanitizedMeta = scrubbedDict
        }

        let event = LogEvent(
            level: level,
            tag: tag,
            message: sanitizedMessage,
            targetCollection: targetCollection,
            metadata: sanitizedMeta
        )

        // 1. Local Data Custody (Append to JSON Lines file)
        appendLocalLog(event)

        // 2. Non-blocking Cloud Firestore REST telemetry dispatch
        dispatchCloudReport(event)
    }

    /// Appends event locally in thread-safe manner.
    public func appendLocalLog(_ event: LogEvent) {
        lock.lock()
        defer { lock.unlock() }

        do {
            let data = try JSONEncoder().encode(event)
            guard var string = String(data: data, encoding: .utf8) else { return }
            string.append("\n")

            let fileURL = getLocalLogFileURL()
            if let handle = try? FileHandle(forWritingTo: fileURL) {
                defer { handle.closeFile() }
                handle.seekToEndOfFile()
                if let lineData = string.data(using: .utf8) {
                    handle.write(lineData)
                }
            } else {
                try string.write(to: fileURL, atomically: true, encoding: .utf8)
            }
        } catch {
            // Zero-Crash guarantee: Never crash caller on logging failure
            print("[SecureLogger] Local log error: \(error.localizedDescription)")
        }
    }

    /// Returns path to local JSON Lines file.
    public func getLocalLogFileURL() -> URL {
        if let override = Self.logDirectoryOverride {
            if !fileManager.fileExists(atPath: override.path) {
                try? fileManager.createDirectory(at: override, withIntermediateDirectories: true)
            }
            return override.appendingPathComponent(logFileName)
        }

        #if os(iOS)
        let paths = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let baseDir = paths.first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let logsDir = baseDir.appendingPathComponent("AvukatAjandasi/logs", isDirectory: true)
        #else
        // On macOS: Check if running inside project workspace (where Package.swift exists)
        let currentDir = URL(fileURLWithPath: fileManager.currentDirectoryPath)
        let isProjectWorkspace = fileManager.fileExists(atPath: currentDir.appendingPathComponent("Package.swift").path)
        let logsDir: URL
        if isProjectWorkspace {
            logsDir = currentDir.appendingPathComponent("logs", isDirectory: true)
        } else {
            let paths = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
            let baseDir = paths.first ?? URL(fileURLWithPath: NSTemporaryDirectory())
            logsDir = baseDir.appendingPathComponent("AvukatAjandasi/logs", isDirectory: true)
        }
        #endif

        if !fileManager.fileExists(atPath: logsDir.path) {
            try? fileManager.createDirectory(at: logsDir, withIntermediateDirectories: true)
        }
        return logsDir.appendingPathComponent(logFileName)
    }

    /// Dispatches telemetry payload to Cloud Firestore REST API endpoint asynchronously.
    private func dispatchCloudReport(_ event: LogEvent) {
        let firestoreUrlString = "\(FirebaseEcosystemConfig.firestoreBaseUrl)/\(event.targetCollection)?key=\(FirebaseEcosystemConfig.apiKey)"
        guard let url = URL(string: firestoreUrlString) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 3.0

        var fields: [String: Any] = [
            "timestamp": ["stringValue": event.timestamp],
            "level": ["stringValue": event.level.rawValue],
            "tag": ["stringValue": event.tag],
            "appName": ["stringValue": FirebaseEcosystemConfig.appName],
            "appVersion": ["stringValue": event.appVersion],
            "projectId": ["stringValue": event.projectId],
            "message": ["stringValue": String(event.message.prefix(1000))]
        ]

        if let meta = event.metadata, !meta.isEmpty {
            if let metaData = try? JSONSerialization.data(withJSONObject: meta),
               let metaString = String(data: metaData, encoding: .utf8) {
                fields["metadata"] = ["stringValue": String(metaString.prefix(1000))]
            }
        }

        let bodyPayload: [String: Any] = ["fields": fields]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: bodyPayload)
            let task = session.dataTask(with: request) { [weak self] _, response, error in
                if error != nil, let self = self {
                    self.lock.lock()
                    if self.offlineQueue.count < 50 {
                        self.offlineQueue.append(bodyPayload)
                    }
                    self.lock.unlock()
                }
            }
            task.resume()
        } catch {
            // Non-blocking zero-crash safety
        }
    }

    public func scrubSensitiveData(_ input: String) -> String {
        // Bearer tokens
        var result = input.replacingOccurrences(
            of: "Bearer\\s+[A-Za-z0-9\\-._~+/]+=*",
            with: "Bearer ***REDACTED***",
            options: .regularExpression
        )
        // Credit cards
        result = result.replacingOccurrences(
            of: "\\b(?:\\d{4}[ -]?){3}\\d{4}\\b",
            with: "***CARD_REDACTED***",
            options: .regularExpression
        )
        // Email address regex
        result = result.replacingOccurrences(
            of: "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}",
            with: "[EMAIL_REDACTED]",
            options: .regularExpression
        )
        // Formatted phone number regex (e.g. +90 532 999 88 77 or 05321112233)
        result = result.replacingOccurrences(
            of: "(?:\\+?90[\\s.-]?)?(?:0[\\s.-]?)?5\\d{2}[\\s.-]?\\d{3}[\\s.-]?\\d{2}[\\s.-]?\\d{2}",
            with: "[PHONE_REDACTED]",
            options: .regularExpression
        )
        // Unformatted phone number fallback
        result = result.replacingOccurrences(
            of: "(?:\\+90|0)?5\\d{9}",
            with: "[PHONE_REDACTED]",
            options: .regularExpression
        )
        // TCKN regex (11 digits, first digit is 1-9 under Turkish Nüfus ve Vatandaşlık Kanunu)
        result = result.replacingOccurrences(
            of: "\\b[1-9]\\d{10}\\b",
            with: "[TCKN_REDACTED]",
            options: .regularExpression
        )
        return result
    }
}
