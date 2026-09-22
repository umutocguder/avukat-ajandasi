/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Common statutory procedural deadlines under Turkish Law.
public enum DeadlineType: String, Codable, CaseIterable, Identifiable, Sendable {
    case civilPleadingsResponse = "Cevap Dilekçesi Verme (HMK m. 127 - 2 Hafta)"
    case civilExpertObjection = "Bilirkişi Raporuna İtiraz (HMK m. 281 - 2 Hafta)"
    case civilAppeal = "İstinaf Kanun Yolu (HMK m. 345 - 2 Hafta)"
    case civilCassation = "Temyiz Kanun Yolu (HMK m. 361 - 2 Hafta)"
    case criminalAppeal = "İstinaf Kanun Yolu (CMK m. 273 - 7 Gün)"
    case criminalCassation = "Temyiz Kanun Yolu (CMK m. 291 - 15 Gün)"
    case enforcementOrderObjection = "İlamsız İcrada Ödeme Emrine İtiraz (İİK m. 62 - 7 Gün)"
    case enforcementBillObjection = "Kambiyo Senetlerine İtiraz (İİK m. 168 - 5 Gün)"
    case custom = "Özel Süre"

    public var id: String { rawValue }

    /// Standard day count or equivalent duration.
    public var defaultDays: Int {
        switch self {
        case .civilPleadingsResponse, .civilExpertObjection, .civilAppeal, .civilCassation:
            return 14 // 2 Weeks
        case .criminalAppeal, .enforcementOrderObjection:
            return 7
        case .criminalCassation:
            return 15
        case .enforcementBillObjection:
            return 5
        case .custom:
            return 7
        }
    }

    /// Whether this deadline is subjected to Judicial Recess under HMK m. 104 (Adli Tatil).
    public var isJudicialRecessApplicableByDefault: Bool {
        switch self {
        case .civilPleadingsResponse, .civilExpertObjection, .civilAppeal, .civilCassation:
            return true
        case .criminalAppeal, .criminalCassation:
            return true
        case .enforcementOrderObjection, .enforcementBillObjection:
            // İİK deadlines generally run during judicial recess except certain trial procedures
            return false
        case .custom:
            return false
        }
    }
}

/// Represents a statutory or court-ordered legal deadline.
public struct LegalDeadline: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var caseId: UUID?
    public var title: String
    public var deadlineType: DeadlineType
    public var serviceDate: Date // Tebliğ / Başlangıç Tarihi
    public var statutoryDurationDays: Int
    public var isSubjectToJudicialRecess: Bool
    public var calculatedDueDate: Date
    public var isExtendedByJudicialRecess: Bool
    public var isCompleted: Bool
    public var notes: String

    public init(
        id: UUID = UUID(),
        caseId: UUID? = nil,
        title: String,
        deadlineType: DeadlineType,
        serviceDate: Date,
        statutoryDurationDays: Int,
        isSubjectToJudicialRecess: Bool,
        calculatedDueDate: Date,
        isExtendedByJudicialRecess: Bool = false,
        isCompleted: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.caseId = caseId
        self.title = title
        self.deadlineType = deadlineType
        self.serviceDate = serviceDate
        self.statutoryDurationDays = statutoryDurationDays
        self.isSubjectToJudicialRecess = isSubjectToJudicialRecess
        self.calculatedDueDate = calculatedDueDate
        self.isExtendedByJudicialRecess = isExtendedByJudicialRecess
        self.isCompleted = isCompleted
        self.notes = notes
    }

    /// Remaining days from today until due date. Negative indicates overdue.
    public var daysRemaining: Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let due = calendar.startOfDay(for: calculatedDueDate)
        let components = calendar.dateComponents([.day], from: today, to: due)
        return components.day ?? 0
    }

    /// Turkish status label (e.g. "Bugün Son Gün", "3 Gün Kaldı", "Süresi Geçti")
    public var statusBadgeText: String {
        if isCompleted { return "Tamamlandı" }
        let diff = daysRemaining
        if diff < 0 { return "\(abs(diff)) Gün Geçti" }
        if diff == 0 { return "Bugün Son Gün!" }
        if diff == 1 { return "Yarın Son Gün" }
        return "\(diff) Gün Kaldı"
    }
}
