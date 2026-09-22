/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Status of a trial court session/hearing.
public enum HearingStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case scheduled = "Bekliyor"
    case attended = "Katılım Sağlandı"
    case excused = "Mazeret Sunuldu"
    case postponed = "Ertelendi"
    case concluded = "Karara Çıktı"

    public var id: String { rawValue }

    public var badgeColorName: String {
        switch self {
        case .scheduled: return "blue"
        case .attended: return "green"
        case .excused: return "orange"
        case .postponed: return "yellow"
        case .concluded: return "purple"
        }
    }
}

/// Represents an individual court trial hearing (Celse).
public struct Hearing: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var caseId: UUID
    public var courtName: String
    public var fileNumber: String
    public var clientName: String
    public var date: Date
    public var courtroom: String
    public var status: HearingStatus
    public var interlocutoryOrders: String
    public var notes: String
    public var nextHearingDate: Date?

    public init(
        id: UUID = UUID(),
        caseId: UUID,
        courtName: String,
        fileNumber: String,
        clientName: String,
        date: Date,
        courtroom: String = "",
        status: HearingStatus = .scheduled,
        interlocutoryOrders: String = "",
        notes: String = "",
        nextHearingDate: Date? = nil
    ) {
        self.id = id
        self.caseId = caseId
        self.courtName = courtName
        self.fileNumber = fileNumber
        self.clientName = clientName
        self.date = date
        self.courtroom = courtroom
        self.status = status
        self.interlocutoryOrders = interlocutoryOrders
        self.notes = notes
        self.nextHearingDate = nextHearingDate
    }

    /// Formatted time string (e.g. "10:30")
    public var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }

    /// Formatted Turkish date string (e.g. "24 Ekim 2026")
    public var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}
