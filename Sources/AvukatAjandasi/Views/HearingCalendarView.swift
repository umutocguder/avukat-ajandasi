/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// High-contrast chronological hearing calendar with court session tracking, CELSE sync, and client messaging.
public struct HearingCalendarView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingWhatsAppSheet = false
    @State private var whatsAppTargetMessage = ""
    @State private var whatsAppTargetPhone = ""
    @State private var isSyncingCelse = false
    @State private var showingCelseAlert = false
    @State private var celseAlertMessage = ""

    private let whatsAppConsultant = WhatsAppConsultant()
    private let celseService = CelseSyncService()

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // CELSE Sync Quick Banner
                celseSyncBanner

                Group {
                    if caseManager.allUpcomingHearings.isEmpty {
                        VStack(spacing: 14) {
                            Spacer()
                            Image(systemName: "calendar.badge.clock")
                                .font(.system(size: 56))
                                .foregroundColor(.pinkPrimary)

                            Text("Yaklaşan Duruşma Bulunmuyor")
                                .font(.headline.weight(.bold))
                                .foregroundColor(.textPrimary)

                            Text("Dava dosyalarınızın içine yeni celseler ekleyebilir ya da CELSE üzerinden duruşmaları çekebilirsiniz.")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)

                            Button {
                                syncWithCelse()
                            } label: {
                                HStack(spacing: 8) {
                                    if isSyncingCelse {
                                        ProgressView().tint(.white)
                                    } else {
                                        Image(systemName: "arrow.triangle.2.circlepath")
                                    }
                                    Text("CELSE'den Duruşmaları Çek")
                                }
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 22)
                                .padding(.vertical, 14)
                                .background(LinearGradient.pinkButtonGradient)
                                .cornerRadius(14)
                                .shadow(color: Color.pinkPrimary.opacity(0.2), radius: 6, x: 0, y: 3)
                            }
                            .padding(.top, 8)
                            .disabled(isSyncingCelse)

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
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                        }
                        .adaptiveListStyle()
                    }
                }
            }
            .background(Color.appBackground)
            .navigationTitle("Duruşma Ajandası")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button {
                        syncWithCelse()
                    } label: {
                        HStack(spacing: 4) {
                            if isSyncingCelse {
                                ProgressView()
                                    .tint(.pinkPrimary)
                            } else {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                    .foregroundColor(.pinkPrimary)
                            }
                        }
                    }
                    .disabled(isSyncingCelse)
                }
            }
            .alert("CELSE Senkronizasyonu", isPresented: $showingCelseAlert) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(celseAlertMessage)
            }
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

    private var celseSyncBanner: some View {
        HStack {
            Image(systemName: "building.columns.fill")
                .foregroundColor(.pinkPrimary)
                .font(.subheadline)

            Text("Adalet Bakanlığı CELSE Sistemi")
                .font(.caption.weight(.bold))
                .foregroundColor(.textPrimary)

            Spacer()

            Button {
                syncWithCelse()
            } label: {
                HStack(spacing: 4) {
                    Text("Duruşmaları Çek")
                    Image(systemName: "arrow.clockwise")
                }
                .font(.caption.weight(.bold))
                .foregroundColor(.pinkPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.pinkPrimary.opacity(0.12))
                .cornerRadius(8)
            }
            .disabled(isSyncingCelse)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.cardBackground)
        .overlay(Rectangle().frame(height: 1).foregroundColor(Color.cardBorder), alignment: .bottom)
    }

    private func syncWithCelse() {
        Task {
            isSyncingCelse = true
            let report = await celseService.syncHearings(with: caseManager)
            celseAlertMessage = report.message
            showingCelseAlert = true
            isSyncingCelse = false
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
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(hearing.formattedDate)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.textPrimary)
                    Text(hearing.formattedTime)
                        .font(.subheadline.weight(.heavy))
                        .foregroundColor(.pinkPrimary)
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
                            .font(.caption2.weight(.bold))
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.pinkPrimary.opacity(0.14))
                    .foregroundColor(.pinkPrimary)
                    .clipShape(Capsule())
                }
            }

            Divider()
                .overlay(Color.cardBorder)

            VStack(alignment: .leading, spacing: 4) {
                Text(hearing.courtName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.textPrimary)
                HStack {
                    Text(hearing.fileNumber)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.textSecondary)
                    if !hearing.courtroom.isEmpty {
                        Text("•")
                            .foregroundColor(.textSecondary)
                        Text(hearing.courtroom)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.pinkPrimary)
                    }
                }
            }

            HStack {
                Label(hearing.clientName, systemImage: "person.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Button(action: onWhatsAppTap) {
                    HStack(spacing: 4) {
                        Image(systemName: "message.fill")
                        Text("Müvekkile WhatsApp")
                    }
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .pinkCardStyle()
    }
}
