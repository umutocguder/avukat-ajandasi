/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation
import Combine
import CryptoKit

/// Central storage and state manager for attorney case files, hearings, and deadlines.
/// Ensures 100% Local Data Custody on the device disk.
public final class CaseManager: ObservableObject, @unchecked Sendable {
    @Published public var cases: [CaseFile] = []
    @Published public var appointments: [ClientAppointment] = []
    @Published public var searchText: String = ""
    @Published public var selectedTypeFilter: CaseType? = nil

    private let storageFileName = "lexilaw_cases.json"
    private let appointmentsStorageFileName = "lexilaw_appointments.json"
    private let fileManager = FileManager.default
    private let lock = NSLock()

    public init(preloadSampleDataIfEmpty: Bool = true) {
        migrateLegacyDocumentsFiles()
        loadFromDisk()
        loadAppointmentsFromDisk()
        if cases.isEmpty && preloadSampleDataIfEmpty {
            seedSampleData()
        }
        if appointments.isEmpty && preloadSampleDataIfEmpty {
            seedSampleAppointments()
        }
    }

    /// Automatically migrates any legacy files mistakenly placed in user's Documents folder to Application Support and removes them.
    private func migrateLegacyDocumentsFiles() {
        let paths = fileManager.urls(for: .documentDirectory, in: .userDomainMask)
        guard let docs = paths.first else { return }

        let legacyCases = docs.appendingPathComponent(storageFileName)
        let legacyAppointments = docs.appendingPathComponent(appointmentsStorageFileName)
        let legacyBackups = docs.appendingPathComponent("backups")

        let targetStorage = getStorageURL()
        if fileManager.fileExists(atPath: legacyCases.path) {
            if !fileManager.fileExists(atPath: targetStorage.path) {
                try? fileManager.copyItem(at: legacyCases, to: targetStorage)
            }
            try? fileManager.removeItem(at: legacyCases)
        }

        let targetAppointments = getAppointmentsStorageURL()
        if fileManager.fileExists(atPath: legacyAppointments.path) {
            if !fileManager.fileExists(atPath: targetAppointments.path) {
                try? fileManager.copyItem(at: legacyAppointments, to: targetAppointments)
            }
            try? fileManager.removeItem(at: legacyAppointments)
        }

        let checksumFile = legacyBackups.appendingPathComponent("lexilaw_checksums.json")
        if fileManager.fileExists(atPath: checksumFile.path) {
            try? fileManager.removeItem(at: legacyBackups)
        }
    }

    // MARK: - CRUD Operations

    public func addCase(_ caseFile: CaseFile) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        cases.insert(caseFile, at: 0)
    }

    public func updateCase(_ updatedCase: CaseFile) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        if let index = cases.firstIndex(where: { $0.id == updatedCase.id }) {
            cases[index] = updatedCase
        }
    }

    public func deleteCase(id: UUID) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        cases.removeAll { $0.id == id }
    }

    public func addHearing(to caseId: UUID, hearing: Hearing) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        if let index = cases.firstIndex(where: { $0.id == caseId }) {
            cases[index].hearings.append(hearing)
            cases[index].hearings.sort { $0.date < $1.date }
            cases[index].updatedAt = Date()
        }
    }

    public func updateHearing(in caseId: UUID, hearing: Hearing) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        if let caseIndex = cases.firstIndex(where: { $0.id == caseId }) {
            if let hearingIndex = cases[caseIndex].hearings.firstIndex(where: { $0.id == hearing.id }) {
                cases[caseIndex].hearings[hearingIndex] = hearing
                cases[caseIndex].hearings.sort { $0.date < $1.date }
                cases[caseIndex].updatedAt = Date()
            }
        }
    }

    public func addDeadline(to caseId: UUID, deadline: LegalDeadline) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        if let index = cases.firstIndex(where: { $0.id == caseId }) {
            cases[index].deadlines.append(deadline)
            cases[index].deadlines.sort { $0.calculatedDueDate < $1.calculatedDueDate }
            cases[index].updatedAt = Date()
        }
    }

    public func toggleDeadline(caseId: UUID, deadlineId: UUID) {
        lock.lock()
        defer {
            lock.unlock()
            saveToDisk()
        }
        if let caseIndex = cases.firstIndex(where: { $0.id == caseId }) {
            if let deadlineIndex = cases[caseIndex].deadlines.firstIndex(where: { $0.id == deadlineId }) {
                cases[caseIndex].deadlines[deadlineIndex].isCompleted.toggle()
                cases[caseIndex].updatedAt = Date()
            }
        }
    }

    // MARK: - Query & Filter

    public var filteredCases: [CaseFile] {
        cases.filter { file in
            let matchesType = (selectedTypeFilter == nil || file.caseType == selectedTypeFilter)
            let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if trimmedSearch.isEmpty {
                return matchesType
            }
            let matchesSearch = file.clientName.lowercased().contains(trimmedSearch)
                || file.fileNumber.lowercased().contains(trimmedSearch)
                || file.courtName.lowercased().contains(trimmedSearch)
                || file.opponentName.lowercased().contains(trimmedSearch)
                || file.subject.lowercased().contains(trimmedSearch)
            return matchesType && matchesSearch
        }
    }

    public var allUpcomingHearings: [Hearing] {
        let now = Calendar.current.startOfDay(for: Date())
        var list: [Hearing] = []
        for file in cases {
            list.append(contentsOf: file.hearings.filter { $0.date >= now })
        }
        return list.sorted { $0.date < $1.date }
    }

    public var allUrgentDeadlines: [LegalDeadline] {
        var list: [LegalDeadline] = []
        for file in cases {
            list.append(contentsOf: file.deadlines.filter { !$0.isCompleted })
        }
        return list.sorted { $0.calculatedDueDate < $1.calculatedDueDate }
    }

    /// Alias for all active, non-completed procedural deadlines.
    public var allUpcomingDeadlines: [LegalDeadline] {
        allUrgentDeadlines
    }

    // MARK: - Client Appointments Operations

    public func addAppointment(_ appointment: ClientAppointment) {
        lock.lock()
        defer {
            lock.unlock()
            saveAppointmentsToDisk()
        }
        appointments.append(appointment)
        appointments.sort { $0.appointmentDate < $1.appointmentDate }
    }

    public func updateAppointment(_ appointment: ClientAppointment) {
        lock.lock()
        defer {
            lock.unlock()
            saveAppointmentsToDisk()
        }
        if let index = appointments.firstIndex(where: { $0.id == appointment.id }) {
            appointments[index] = appointment
            appointments.sort { $0.appointmentDate < $1.appointmentDate }
        }
    }

    public func deleteAppointment(id: UUID) {
        lock.lock()
        defer {
            lock.unlock()
            saveAppointmentsToDisk()
        }
        appointments.removeAll { $0.id == id }
    }

    public var allUpcomingAppointments: [ClientAppointment] {
        let now = Calendar.current.startOfDay(for: Date())
        return appointments
            .filter { $0.appointmentDate >= now && $0.status == .scheduled }
            .sorted { $0.appointmentDate < $1.appointmentDate }
    }

    // MARK: - Local Persistence (100% Local Data Custody)

    public static var baseDirectoryOverride: URL?

    public func getBaseDirectory() -> URL {
        if let override = Self.baseDirectoryOverride {
            if !fileManager.fileExists(atPath: override.path) {
                try? fileManager.createDirectory(at: override, withIntermediateDirectories: true)
            }
            return override
        }
        let paths = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let base = paths.first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let appDir = base.appendingPathComponent("AvukatAjandasi", isDirectory: true)
        if !fileManager.fileExists(atPath: appDir.path) {
            try? fileManager.createDirectory(at: appDir, withIntermediateDirectories: true)
        }
        return appDir
    }

    private func getStorageURL() -> URL {
        return getBaseDirectory().appendingPathComponent(storageFileName)
    }

    public func saveToDisk() {
        do {
            let data = try JSONEncoder().encode(cases)
            try data.write(to: getStorageURL(), options: [.atomicWrite, .completeFileProtection])
            createAutonomousBackup()
        } catch {
            print("Failed to persist case files locally: \(error)")
        }
    }

    public func loadFromDisk() {
        let url = getStorageURL()
        guard fileManager.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            cases = try JSONDecoder().decode([CaseFile].self, from: data)
        } catch {
            print("Failed to decode local case files: \(error)")
        }
    }

    public func seedSampleData() {
        let calendar = Calendar.current
        let today = Date()

        let sampleCase1Id = UUID()
        let hearing1 = Hearing(
            caseId: sampleCase1Id,
            courtName: "İstanbul 8. Asliye Hukuk Mahkemesi",
            fileNumber: "2024/112 E.",
            clientName: "Ahmet Yılmaz",
            date: calendar.date(byAdding: .day, value: 2, to: today) ?? today,
            courtroom: "İstanbul Adalet Sarayı (Çağlayan) B Blok Zemin Kat Duruşma Salonu 4",
            status: .scheduled,
            interlocutoryOrders: "1- Bilirkişi ek raporuna karşı beyan sunulması için taraflara 2 hafta kesin süre verilmesine,\n2- Mimar bilirkişiden ek açıklama istenmesine karar verildi.",
            notes: "Tanıklar salonda hazır edilecek"
        )
        let deadline1 = LegalDeadline(
            caseId: sampleCase1Id,
            title: "Bilirkişi Raporuna İtiraz ve Beyan",
            deadlineType: .civilExpertObjection,
            serviceDate: calendar.date(byAdding: .day, value: -7, to: today) ?? today,
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: calendar.date(byAdding: .day, value: 7, to: today) ?? today
        )
        let case1 = CaseFile(
            id: sampleCase1Id,
            fileNumber: "2024/112 E.",
            courtName: "İstanbul 8. Asliye Hukuk Mahkemesi",
            caseType: .civil,
            clientName: "Ahmet Yılmaz",
            clientPhone: "+905551112233",
            clientRole: .plaintiff,
            opponentName: "Demir İnşaat Taah. A.Ş.",
            opponentAttorney: "Av. Mehmet Kaya",
            currentStage: .investigation,
            subject: "Müteahhit Ayıplı İfa Nedeniyle Tazminat ve Alacak",
            claimAmount: 450_000,
            attorneyFee: 65_000,
            paidFee: 30_000,
            expensesAdvance: 8_500,
            hearings: [hearing1],
            deadlines: [deadline1],
            notes: "Keşif yapıldı, mimar ve inşaat mühendisi heyet raporu sundu."
        )

        let sampleCase2Id = UUID()
        let hearing2 = Hearing(
            caseId: sampleCase2Id,
            courtName: "İstanbul 14. Ağır Ceza Mahkemesi",
            fileNumber: "2024/85 E.",
            clientName: "Burak Kaya",
            date: calendar.date(byAdding: .day, value: 6, to: today) ?? today,
            courtroom: "İstanbul Adalet Sarayı (Çağlayan) A Blok 1. Kat Duruşma Salonu 2",
            status: .scheduled,
            interlocutoryOrders: "1- HTS kayıtlarının BTK'dan celbinin beklenilmesine,\n2- Sanık müdafiinin tahliye talebinin delil durumu gözetilerek reddine,\n3- Esas hakkındaki mütalaa için dosyanın savcılığa tevdiine karar verildi.",
            notes: "Tahliye talepli savunma dilekçesi sunulacak"
        )
        let deadline2 = LegalDeadline(
            caseId: sampleCase2Id,
            title: "Tutukluluğa İtiraz Dilekçesi",
            deadlineType: .criminalAppeal,
            serviceDate: today,
            statutoryDurationDays: 7,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: calendar.date(byAdding: .day, value: 7, to: today) ?? today
        )
        let case2 = CaseFile(
            id: sampleCase2Id,
            fileNumber: "2024/85 E.",
            courtName: "İstanbul 14. Ağır Ceza Mahkemesi",
            caseType: .criminal,
            clientName: "Burak Kaya",
            clientPhone: "+905324445566",
            clientRole: .accused,
            opponentName: "K.H. / Müşteki Canan Ak",
            opponentAttorney: "Av. Selin Er",
            currentStage: .investigation,
            subject: "Nitelikli Dolandırıcılık İddiası",
            attorneyFee: 120_000,
            paidFee: 120_000,
            expensesAdvance: 5_000,
            hearings: [hearing2],
            deadlines: [deadline2],
            notes: "İddianame tebliğ alındı, savunma delilleri toplandı."
        )

        let sampleCase3Id = UUID()
        let hearing3 = Hearing(
            caseId: sampleCase3Id,
            courtName: "İstanbul 12. Asliye Ticaret Mahkemesi",
            fileNumber: "2024/314 E.",
            clientName: "Boğaziçi Lojistik A.Ş.",
            date: calendar.date(byAdding: .day, value: 14, to: today) ?? today,
            courtroom: "İstanbul Adalet Sarayı (Çağlayan) C Blok 2. Kat Salon 14",
            status: .scheduled,
            interlocutoryOrders: "1- Ticari defter ve irsaliye kayıtlarının incelenmesi için 3 kişilik bilirkişi heyetine dosyanın tevdiine,\n2- Duruşmanın ertelenmesine karar verildi.",
            notes: "Celse No: 4 • UYAP / CELSE Kaydı"
        )
        let deadline3 = LegalDeadline(
            caseId: sampleCase3Id,
            title: "Ticari Bilirkişi Raporuna İtiraz",
            deadlineType: .civilExpertObjection,
            serviceDate: today,
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: true,
            calculatedDueDate: calendar.date(byAdding: .day, value: 14, to: today) ?? today
        )
        let case3 = CaseFile(
            id: sampleCase3Id,
            fileNumber: "2024/314 E.",
            courtName: "İstanbul 12. Asliye Ticaret Mahkemesi",
            caseType: .commercial,
            clientName: "Boğaziçi Lojistik A.Ş.",
            clientPhone: "+905335557788",
            clientRole: .plaintiff,
            opponentName: "Mavi Marmara Dağıtım San. Ltd. Şti.",
            opponentAttorney: "Av. Caner Erdem",
            currentStage: .investigation,
            subject: "Ticari Satımdan Kaynaklanan İtirazın İptali",
            claimAmount: 840_000,
            attorneyFee: 95_000,
            paidFee: 45_000,
            expensesAdvance: 12_000,
            hearings: [hearing3],
            deadlines: [deadline3],
            notes: "CELSE UYAP dökümü üzerinden aktarıldı."
        )

        let sampleCase4Id = UUID()
        let hearing4 = Hearing(
            caseId: sampleCase4Id,
            courtName: "Bakırköy 7. İş Mahkemesi",
            fileNumber: "2024/482 E.",
            clientName: "Zeynep Demir",
            date: calendar.date(byAdding: .day, value: 21, to: today) ?? today,
            courtroom: "Bakırköy Adalet Sarayı Ana Bina Zemin Kat Salon 7",
            status: .scheduled,
            interlocutoryOrders: "1- SGK İl Müdürlüğü'ne yazılan emsal ücret müzekkeresi akıbetinin sorulmasına,\n2- Gelecek celse taraf tanıklarının dinlenmesine karar verildi.",
            notes: "Celse No: 3 • UYAP / CELSE Kaydı"
        )
        let deadline4 = LegalDeadline(
            caseId: sampleCase4Id,
            title: "İş Mahkemesi Tanık Listesi ve Delil Avansı",
            deadlineType: .custom,
            serviceDate: today,
            statutoryDurationDays: 14,
            isSubjectToJudicialRecess: false,
            calculatedDueDate: calendar.date(byAdding: .day, value: 14, to: today) ?? today
        )
        let case4 = CaseFile(
            id: sampleCase4Id,
            fileNumber: "2024/482 E.",
            courtName: "Bakırköy 7. İş Mahkemesi",
            caseType: .labor,
            clientName: "Zeynep Demir",
            clientPhone: "+905329991122",
            clientRole: .plaintiff,
            opponentName: "Global Perakende Mağazacılık A.Ş.",
            opponentAttorney: "Av. Selin Arslan",
            currentStage: .investigation,
            subject: "İşe İade, Kıdem, İhbar ve Fazla Mesai Alacakları",
            claimAmount: 320_000,
            attorneyFee: 50_000,
            paidFee: 25_000,
            expensesAdvance: 6_000,
            hearings: [hearing4],
            deadlines: [deadline4],
            notes: "CELSE UYAP dökümü üzerinden aktarıldı."
        )

        cases = [case1, case2, case3, case4]
        saveToDisk()
    }

    private func getAppointmentsStorageURL() -> URL {
        return getBaseDirectory().appendingPathComponent(appointmentsStorageFileName)
    }

    public func saveAppointmentsToDisk() {
        do {
            let data = try JSONEncoder().encode(appointments)
            try data.write(to: getAppointmentsStorageURL(), options: [.atomicWrite, .completeFileProtection])
            createAutonomousBackup()
        } catch {
            print("Failed to persist appointments locally: \(error)")
        }
    }

    public func loadAppointmentsFromDisk() {
        let url = getAppointmentsStorageURL()
        guard fileManager.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            appointments = try JSONDecoder().decode([ClientAppointment].self, from: data)
        } catch {
            print("Failed to decode local appointments: \(error)")
        }
    }

    public func seedSampleAppointments() {
        let calendar = Calendar.current
        let today = Date()

        let appt1 = ClientAppointment(
            clientName: "Ahmet Yılmaz",
            clientPhone: "+905551112233",
            appointmentDate: calendar.date(byAdding: .day, value: 1, to: today) ?? today,
            durationMinutes: 60,
            topic: "Bilirkişi Raporu Değerlendirmesi & Savunma Stratejisi",
            notes: "Mimar raporundaki eksik imalat bedelleri incelenecek.",
            location: .office,
            status: .scheduled
        )

        let appt2 = ClientAppointment(
            clientName: "Selin Aksoy",
            clientPhone: "+905328889900",
            appointmentDate: calendar.date(byAdding: .day, value: 3, to: today) ?? today,
            durationMinutes: 45,
            topic: "İşe İade & Kıdem Tazminatı Protokol Görüşmesi",
            notes: "Arabuluculuk tutanağı öncesi uzlaşma şartları belirlenecek.",
            location: .online,
            status: .scheduled
        )

        appointments = [appt1, appt2]
        saveAppointmentsToDisk()
    }

    // MARK: - Autonomous Backup & Integrity System (Rule 17)

    public struct BackupAuditEntry: Codable, Sendable {
        public let timestamp: String
        public let casesCount: Int
        public let appointmentsCount: Int
        public let sha256: String
        public let backupFileName: String
    }

    public func getBackupDirectory() -> URL {
        let backupDir = getBaseDirectory().appendingPathComponent("backups", isDirectory: true)
        if !fileManager.fileExists(atPath: backupDir.path) {
            try? fileManager.createDirectory(at: backupDir, withIntermediateDirectories: true)
        }
        return backupDir
    }

    @discardableResult
    public func createAutonomousBackup() -> URL? {
        let backupDir = getBackupDirectory()
        let dateFormatter = ISO8601DateFormatter()
        let nowString = dateFormatter.string(from: Date())
        let cleanTimestamp = nowString.replacingOccurrences(of: ":", with: "-").replacingOccurrences(of: ".", with: "-")

        struct BackupPayload: Codable {
            let version: String
            let timestamp: String
            let casesCount: Int
            let appointmentsCount: Int
            let cases: [CaseFile]
            let appointments: [ClientAppointment]
        }

        let payload = BackupPayload(
            version: "1.0.0",
            timestamp: nowString,
            casesCount: cases.count,
            appointmentsCount: appointments.count,
            cases: cases,
            appointments: appointments
        )

        do {
            let data = try JSONEncoder().encode(payload)
            let backupFile = backupDir.appendingPathComponent("lexilaw_backup_\(cleanTimestamp).json")
            let latestFile = backupDir.appendingPathComponent("lexilaw_latest_backup.json")

            try data.write(to: backupFile, options: [.atomicWrite, .completeFileProtection])
            try data.write(to: latestFile, options: [.atomicWrite, .completeFileProtection])

            let hashed = SHA256.hash(data: data)
            let hashString = hashed.compactMap { String(format: "%02x", $0) }.joined()

            let auditEntry = BackupAuditEntry(
                timestamp: nowString,
                casesCount: cases.count,
                appointmentsCount: appointments.count,
                sha256: hashString,
                backupFileName: backupFile.lastPathComponent
            )

            let auditFile = backupDir.appendingPathComponent("lexilaw_checksums.json")
            var logEntries: [BackupAuditEntry] = []
            if let existingData = try? Data(contentsOf: auditFile),
               let decoded = try? JSONDecoder().decode([BackupAuditEntry].self, from: existingData) {
                logEntries = decoded
            }
            logEntries.insert(auditEntry, at: 0)
            if logEntries.count > 30 {
                logEntries = Array(logEntries.prefix(30))
            }
            if let logData = try? JSONEncoder().encode(logEntries) {
                try? logData.write(to: auditFile, options: [.atomicWrite])
            }

            return latestFile
        } catch {
            print("[CaseManager Auto-Backup Error]: \(error)")
            return nil
        }
    }

    public func verifyBackupIntegrity() -> Bool {
        let latestFile = getBackupDirectory().appendingPathComponent("lexilaw_latest_backup.json")
        guard fileManager.fileExists(atPath: latestFile.path),
              let data = try? Data(contentsOf: latestFile) else {
            return false
        }
        struct QuickCheck: Codable {
            let cases: [CaseFile]?
            let appointments: [ClientAppointment]?
        }
        guard let check = try? JSONDecoder().decode(QuickCheck.self, from: data) else {
            return false
        }
        return check.cases != nil && check.appointments != nil
    }

    public func restoreFromLatestBackup() -> Bool {
        let latestFile = getBackupDirectory().appendingPathComponent("lexilaw_latest_backup.json")
        guard fileManager.fileExists(atPath: latestFile.path),
              let data = try? Data(contentsOf: latestFile) else {
            return false
        }
        struct RestoreCheck: Codable {
            let cases: [CaseFile]
            let appointments: [ClientAppointment]
        }
        guard let restored = try? JSONDecoder().decode(RestoreCheck.self, from: data) else {
            return false
        }
        lock.lock()
        defer { lock.unlock() }
        self.cases = restored.cases
        self.appointments = restored.appointments
        saveToDisk()
        saveAppointmentsToDisk()
        return true
    }
}

