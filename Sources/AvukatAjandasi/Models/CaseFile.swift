/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Defines the branch/type of court proceedings.
public enum CaseType: String, Codable, CaseIterable, Identifiable, Sendable {
    case civil = "Hukuk"
    case criminal = "Ceza"
    case labor = "İş"
    case enforcement = "İcra"
    case family = "Aile"
    case commercial = "Ticaret"
    case administrative = "İdare"

    public var id: String { rawValue }
    
    public var iconName: String {
        switch self {
        case .civil: return "building.columns.fill"
        case .criminal: return "shield.lefthalf.filled"
        case .labor: return "briefcase.fill"
        case .enforcement: return "banknote.fill"
        case .family: return "person.2.fill"
        case .commercial: return "chart.bar.xaxis"
        case .administrative: return "flag.fill"
        }
    }
}

/// The legal capacity/standing of the represented client.
public enum ClientRole: String, Codable, CaseIterable, Identifiable, Sendable {
    case plaintiff = "Davacı"
    case defendant = "Davalı"
    case complainant = "Müşteki"
    case accused = "Sanık"
    case intervenor = "Katılan"
    case creditor = "Alacaklı"
    case debtor = "Borçlu"
    case thirdParty = "3. Şahıs"

    public var id: String { rawValue }
}

/// Progress stages in Turkish civil and criminal litigation.
public enum CaseStage: String, Codable, CaseIterable, Identifiable, Sendable {
    case filing = "Dava Açılışı"
    case pleadings = "Dilekçeler Teatisi"
    case preliminaryHearing = "Ön İnceleme"
    case investigation = "Tahkikat"
    case expertReview = "Bilirkişi İncelemesi"
    case oralArgument = "Sözlü Yargılama"
    case judgment = "Hüküm / Gerekçeli Karar"
    case regionalCourtOfAppeals = "İstinaf"
    case courtOfCassation = "Yargıtay"
    case enforcement = "İnfaz / Tahsilat"
    case closed = "Kapandı / Arşiv"

    public var id: String { rawValue }
}

/// Core model representing a legal case file docket.
public struct CaseFile: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var fileNumber: String
    public var decisionNumber: String?
    public var courtName: String
    public var caseType: CaseType
    public var clientName: String
    public var clientPhone: String
    public var clientRole: ClientRole
    public var opponentName: String
    public var opponentAttorney: String?
    public var currentStage: CaseStage
    public var subject: String
    public var claimAmount: Double?
    public var attorneyFee: Double?
    public var paidFee: Double
    public var expensesAdvance: Double
    public var hearings: [Hearing]
    public var deadlines: [LegalDeadline]
    public var notes: String
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        fileNumber: String,
        decisionNumber: String? = nil,
        courtName: String,
        caseType: CaseType = .civil,
        clientName: String,
        clientPhone: String = "",
        clientRole: ClientRole = .plaintiff,
        opponentName: String = "",
        opponentAttorney: String? = nil,
        currentStage: CaseStage = .pleadings,
        subject: String = "",
        claimAmount: Double? = nil,
        attorneyFee: Double? = nil,
        paidFee: Double = 0.0,
        expensesAdvance: Double = 0.0,
        hearings: [Hearing] = [],
        deadlines: [LegalDeadline] = [],
        notes: String = "",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.fileNumber = fileNumber
        self.decisionNumber = decisionNumber
        self.courtName = courtName
        self.caseType = caseType
        self.clientName = clientName
        self.clientPhone = clientPhone
        self.clientRole = clientRole
        self.opponentName = opponentName
        self.opponentAttorney = opponentAttorney
        self.currentStage = currentStage
        self.subject = subject
        self.claimAmount = claimAmount
        self.attorneyFee = attorneyFee
        self.paidFee = paidFee
        self.expensesAdvance = expensesAdvance
        self.hearings = hearings
        self.deadlines = deadlines
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Remaining unpaid balance of the agreed legal counsel fee.
    public var remainingFee: Double {
        let total = attorneyFee ?? 0.0
        let remaining = total - paidFee
        return remaining > 0.0 ? remaining : 0.0
    }

    /// Next scheduled hearing if any exists in the future.
    public var upcomingHearing: Hearing? {
        hearings
            .filter { $0.date >= Calendar.current.startOfDay(for: Date()) }
            .sorted { $0.date < $1.date }
            .first
    }
}
