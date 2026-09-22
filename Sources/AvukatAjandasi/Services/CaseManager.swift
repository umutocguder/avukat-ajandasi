/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation
import Combine

/// Central storage and state manager for attorney case files, hearings, and deadlines.
/// Ensures 100% Local Data Custody on the device disk.
public final class CaseManager: ObservableObject, @unchecked Sendable {
    @Published public var cases: [CaseFile] = []
    @Published public var searchText: String = ""
    @Published public var selectedTypeFilter: CaseType? = nil

    private let storageFileName = "lexilaw_cases.json"
    private let fileManager = FileManager.default
    private let lock = NSLock()

    public init(preloadSampleDataIfEmpty: Bool = true) {
        loadFromDisk()
        if cases.isEmpty && preloadSampleDataIfEmpty {
            seedSampleData()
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

    // MARK: - Local Persistence (100% Local Data Custody)

    private func getStorageURL() -> URL {
        let paths = fileManager.urls(for: .documentDirectory, in: .userDomainMask)
        let documentsDirectory = paths.first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        return documentsDirectory.appendingPathComponent(storageFileName)
    }

    public func saveToDisk() {
        do {
            let data = try JSONEncoder().encode(cases)
            try data.write(to: getStorageURL(), options: [.atomicWrite, .completeFileProtection])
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
            courtroom: "Salon 3 (Zemin Kat)",
            status: .scheduled,
            interlocutoryOrders: "Bilirkişi ek raporunun dönüşü beklenmekte",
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
            courtroom: "Büyük Duruşma Salonu",
            status: .scheduled,
            interlocutoryOrders: "HTS kayıtlarının Bilgi Teknolojileri Kurumu'ndan celbi bekleniyor",
            notes: "Tahliye talepli dilekçe sunulacak"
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

        cases = [case1, case2]
        saveToDisk()
    }
}
