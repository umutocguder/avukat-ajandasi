/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Defines the scheduling status of a client appointment.
public enum AppointmentStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case scheduled = "Planlandı"
    case completed = "Tamamlandı"
    case postponed = "Ertelendi"
    case cancelled = "İptal Edildi"

    public var id: String { rawValue }

    public var iconName: String {
        switch self {
        case .scheduled: return "clock.badge.checkmark"
        case .completed: return "checkmark.circle.fill"
        case .postponed: return "arrow.clockwise.circle"
        case .cancelled: return "xmark.circle"
        }
    }
}

/// Meeting location type for client consultations.
public enum AppointmentLocation: String, Codable, CaseIterable, Identifiable, Sendable {
    case office = "Ofis / Hukuk Bürosu"
    case courthouse = "Adliye / Mahkeme"
    case online = "Online / Görüntülü Görüşme"
    case clientLocation = "Müvekkil Adresi / Dış Mekan"

    public var id: String { rawValue }

    public var iconName: String {
        switch self {
        case .office: return "building.2.fill"
        case .courthouse: return "building.columns.fill"
        case .online: return "video.fill"
        case .clientLocation: return "mappin.and.ellipse"
        }
    }
}

/// Represents a lawyer-client consultation appointment.
public struct ClientAppointment: Identifiable, Codable, Sendable, Hashable {
    public let id: UUID
    public var clientName: String
    public var clientPhone: String
    public var appointmentDate: Date
    public var durationMinutes: Int
    public var topic: String
    public var notes: String
    public var location: AppointmentLocation
    public var status: AppointmentStatus
    public var associatedCaseId: UUID?
    public var createdAt: Date

    public init(
        id: UUID = UUID(),
        clientName: String,
        clientPhone: String,
        appointmentDate: Date,
        durationMinutes: Int = 45,
        topic: String,
        notes: String = "",
        location: AppointmentLocation = .office,
        status: AppointmentStatus = .scheduled,
        associatedCaseId: UUID? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.clientName = clientName
        self.clientPhone = clientPhone
        self.appointmentDate = appointmentDate
        self.durationMinutes = durationMinutes
        self.topic = topic
        self.notes = notes
        self.location = location
        self.status = status
        self.associatedCaseId = associatedCaseId
        self.createdAt = createdAt
    }

    /// User-facing formatted Turkish date & time.
    public var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter.string(from: appointmentDate)
    }

    /// User-facing short time representation (e.g., 14:30).
    public var formattedTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: appointmentDate)
    }

    /// Check if the appointment is in the future.
    public var isUpcoming: Bool {
        appointmentDate >= Calendar.current.startOfDay(for: Date()) && status == .scheduled
    }
}
