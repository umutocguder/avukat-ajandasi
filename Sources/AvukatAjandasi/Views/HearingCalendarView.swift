/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// Chronological hearing calendar with court session tracking and client messaging.
public struct HearingCalendarView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingWhatsAppSheet = false
    @State private var whatsAppTargetMessage = ""
    @State private var whatsAppTargetPhone = ""

    private let whatsAppConsultant = WhatsAppConsultant()

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    public var body: some View {
        NavigationStack {
            Group {
                if caseManager.allUpcomingHearings.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "calendar.badge.clock")
                            .font(.system(size: 44))
                            .foregroundColor(.secondary)
                        Text("Yaklaşan Duruşma Bulunmuyor")
                            .font(.headline)
                        Text("Dava dosyalarınızın içine yeni duruşma günleri eklediğinizde burada listelenecektir.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(caseManager.allUpcomingHearings) { hearing in
                            HearingCalendarRow(
                                hearing: hearing,
                                onWhatsAppTap: {
                                    sendWhatsAppNotice(for: hearing)
                                },
                                onStatusChange: { newStatus in
                                    updateHearingStatus(hearing: hearing, newStatus: newStatus)
                                }
                            )
                        }
                    }
                    .adaptiveListStyle()
                }
            }
            .navigationTitle("Duruşma Ajandası")
            .alert("WhatsApp Duruşma Bilgilendirmesi", isPresented: $showingWhatsAppSheet) {
                Button("Gönder") {
                    if let url = whatsAppConsultant.createWhatsAppURL(
                        phoneNumber: whatsAppTargetPhone,
                        messageText: whatsAppTargetMessage
                    ) {
                        #if canImport(UIKit)
                        UIApplication.shared.open(url)
                        #endif
                    }
                }
                Button("İptal", role: .cancel) {}
            } message: {
                Text(whatsAppTargetMessage)
            }
        }
    }

    private func sendWhatsAppNotice(for hearing: Hearing) {
        if let parentCase = caseManager.cases.first(where: { $0.id == hearing.caseId }) {
            whatsAppTargetPhone = parentCase.clientPhone
            whatsAppTargetMessage = whatsAppConsultant.generateHearingUpdateMessage(
                clientName: parentCase.clientName,
                courtName: parentCase.courtName,
                fileNumber: parentCase.fileNumber,
                ordersSummary: hearing.interlocutoryOrders,
                nextHearingDate: hearing.nextHearingDate
            )
            showingWhatsAppSheet = true
        }
    }

    private func updateHearingStatus(hearing: Hearing, newStatus: HearingStatus) {
        var updated = hearing
        updated.status = newStatus
        caseManager.updateHearing(in: hearing.caseId, hearing: updated)
    }
}

struct HearingCalendarRow: View {
    let hearing: Hearing
    let onWhatsAppTap: () -> Void
    let onStatusChange: (HearingStatus) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(hearing.formattedDate)
                        .font(.headline)
                    Text(hearing.formattedTime)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }
                Spacer()
                Menu {
                    ForEach(HearingStatus.allCases) { status in
                        Button(status.rawValue) {
                            onStatusChange(status)
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(hearing.status.rawValue)
                            .font(.caption2)
                            .fontWeight(.semibold)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.12))
                    .foregroundColor(.blue)
                    .clipShape(Capsule())
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                Text(hearing.courtName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(hearing.fileNumber)
                    .font(.caption)
                    .foregroundColor(.secondary)
                if !hearing.courtroom.isEmpty {
                    Text("Salon: \(hearing.courtroom)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            HStack {
                Label(hearing.clientName, systemImage: "person.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button(action: onWhatsAppTap) {
                    HStack(spacing: 4) {
                        Image(systemName: "message.fill")
                        Text("Müvekkile Bildir")
                    }
                    .font(.caption2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 6)
    }
}
