/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// Main command center for 'elifi seviyorum' attorney workspace.
/// High contrast, razor-sharp typography with UYAP portal launch, CELSE sync, and appointments.
public struct DashboardView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingNewCaseSheet = false
    @State private var showingNewAppointmentSheet = false
    @State private var showingCalculatorSheet = false
    @State private var isSyncingCelse = false
    @State private var showingCelseAlert = false
    @State private var celseAlertMessage = ""

    private let celseService = CelseSyncService()

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // Quick Action Launchers (UYAP & CELSE)
                    quickPortalsSection

                    // Quick Stats Overview
                    statsOverviewGrid

                    // Upcoming Client Appointments
                    upcomingAppointmentsSection

                    // Upcoming Hearings Section
                    upcomingHearingsSection

                    // Critical Deadlines Section
                    urgentDeadlinesSection

                    // Compliance & Branding Footer
                    attributionFooter
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("elifi seviyorum")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Menu {
                        Button {
                            showingNewAppointmentSheet = true
                        } label: {
                            Label("Yeni Randevu Ekle", systemImage: "person.crop.calendar.badge.plus")
                        }

                        Button {
                            showingNewCaseSheet = true
                        } label: {
                            Label("Yeni Dava Ekle", systemImage: "folder.badge.plus")
                        }

                        Button {
                            showingCalculatorSheet = true
                        } label: {
                            Label("Yasal Süre Hesapla", systemImage: "hourglass")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.pinkPrimary)
                    }
                }
            }
            .sheet(isPresented: $showingCalculatorSheet) {
                DeadlineCalculatorView(caseManager: caseManager, isModal: true)
            }
            .sheet(isPresented: $showingNewAppointmentSheet) {
                NewAppointmentSheet(caseManager: caseManager)
            }
            .alert("CELSE Senkronizasyonu", isPresented: $showingCelseAlert) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(celseAlertMessage)
            }
        }
    }

    // MARK: - Subviews

    private var quickPortalsSection: some View {
        VStack(spacing: 12) {
            // UYAP Quick Link
            Button {
                if let url = URL(string: "https://avukat.uyap.gov.tr/") {
                    #if canImport(UIKit)
                    UIApplication.shared.open(url)
                    #endif
                }
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(Color.pinkPrimary.opacity(0.14))
                            .frame(width: 44, height: 44)
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.pinkPrimary)
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Text("UYAP Avukat Portal")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.textPrimary)
                            Text("Kısayol")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.pinkPrimary.opacity(0.15))
                                .foregroundColor(.pinkPrimary)
                                .cornerRadius(6)
                        }
                        Text("avukat.uyap.gov.tr sistemine doğrudan geçiş yapın")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }

                    Spacer()

                    Image(systemName: "arrow.up.right.square.fill")
                        .font(.title2)
                        .foregroundColor(.pinkPrimary)
                }
                .pinkCardStyle()
            }
            .buttonStyle(.plain)

            // CELSE Automated Sync Button
            Button {
                Task {
                    isSyncingCelse = true
                    let report = await celseService.syncHearings(with: caseManager, importNewDockets: true)
                    celseAlertMessage = report.message
                    showingCelseAlert = true
                    isSyncingCelse = false
                }
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(Color.pinkPrimary.opacity(0.14))
                            .frame(width: 44, height: 44)

                        if isSyncingCelse {
                            ProgressView()
                                .tint(.pinkPrimary)
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(.pinkPrimary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 3) {
                        Text("CELSE'den Duruşmaları Otomatik Çek")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.textPrimary)
                        Text(isSyncingCelse ? "Adliye sistemleriyle senkronize ediliyor..." : "Duruşma günleri ve celseleri anlık güncelleyin")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }

                    Spacer()

                    if isSyncingCelse {
                        Text("Çekiliyor...")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.pinkPrimary)
                    } else {
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.textSecondary)
                    }
                }
                .pinkCardStyle()
            }
            .buttonStyle(.plain)
            .disabled(isSyncingCelse)
        }
    }

    private var statsOverviewGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCardView(
                title: "Aktif Dava",
                value: "\(caseManager.cases.count)",
                icon: "folder.fill",
                color: .pinkPrimary
            )
            StatCardView(
                title: "Yaklaşan Celse",
                value: "\(caseManager.allUpcomingHearings.count)",
                icon: "calendar.badge.clock",
                color: .pinkPrimary
            )
            StatCardView(
                title: "Müvekkil Randevusu",
                value: "\(caseManager.allUpcomingAppointments.count)",
                icon: "person.crop.calendar.fill",
                color: .pinkPrimary
            ) {
                showingNewAppointmentSheet = true
            }
            StatCardView(
                title: "Süre Motoru",
                value: "HMK m. 104",
                icon: "hourglass",
                color: .pinkPrimary
            ) {
                showingCalculatorSheet = true
            }
        }
    }

    private var upcomingAppointmentsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Müvekkil Randevuları", systemImage: "person.crop.calendar.fill")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
                Button {
                    showingNewAppointmentSheet = true
                } label: {
                    Label("Ekle", systemImage: "plus")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.pinkPrimary)
                }
            }

            let appointments = caseManager.allUpcomingAppointments.prefix(2)
            if appointments.isEmpty {
                EmptyStateCard(
                    title: "Bugün Randevu Yok",
                    subtitle: "Müvekkillerinizle yeni randevu planlamak için dokunun.",
                    icon: "calendar.badge.plus"
                )
            } else {
                ForEach(appointments) { appt in
                    HStack(spacing: 12) {
                        VStack(alignment: .center, spacing: 2) {
                            Text(appt.formattedTime)
                                .font(.system(size: 16, weight: .heavy, design: .rounded))
                                .foregroundColor(.pinkPrimary)
                            Text("\(appt.durationMinutes) dk")
                                .font(.caption2.weight(.semibold))
                                .foregroundColor(.textSecondary)
                        }
                        .frame(width: 58)
                        .padding(.vertical, 8)
                        .background(Color.chipBackground)
                        .cornerRadius(10)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(appt.clientName)
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(.textPrimary)
                            Text(appt.topic)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                                .lineLimit(1)
                        }

                        Spacer()

                        Image(systemName: appt.location.iconName)
                            .font(.subheadline)
                            .foregroundColor(.pinkPrimary)
                    }
                    .pinkCardStyle()
                }
            }
        }
    }

    private var upcomingHearingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Yaklaşan Duruşmalar", systemImage: "calendar")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }

            let hearings = caseManager.allUpcomingHearings.prefix(3)
            if hearings.isEmpty {
                EmptyStateCard(
                    title: "Planlı Duruşma Bulunmuyor",
                    subtitle: "CELSE'den aktararak veya yeni duruşma ekleyerek ajandayı güncelleyin.",
                    icon: "checkmark.seal.fill"
                )
            } else {
                ForEach(hearings) { hearing in
                    HearingRowCard(hearing: hearing)
                }
            }
        }
    }

    private var urgentDeadlinesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Kritik Yasal Süreler", systemImage: "alarm.waves.left.and.right.fill")
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                Spacer()
            }

            let deadlines = caseManager.allUrgentDeadlines.prefix(3)
            if deadlines.isEmpty {
                EmptyStateCard(
                    title: "Bekleyen Yasal Süre Yok",
                    subtitle: "Takip edilen tüm yasal süreler tamamlandı.",
                    icon: "clock.badge.checkmark.fill"
                )
            } else {
                ForEach(deadlines) { deadline in
                    DeadlineRowCard(deadline: deadline)
                }
            }
        }
    }

    private var attributionFooter: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "heart.fill")
                    .foregroundColor(.pinkPrimary)
                    .font(.subheadline)
                Text("elifi seviyorum — Avukat Ajandası")
                    .font(.footnote.weight(.bold))
                    .foregroundColor(.pinkPrimary)
            }
            Text("Created by 11hopem • Avukatlık Kanunu m. 36 ile %100 Yerel Veri")
                .font(.caption2)
                .foregroundColor(.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
    }
}

// MARK: - Helper Components

struct StatCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            onTap?()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                    Spacer()
                }
                Text(value)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundColor(.textPrimary)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)
            }
            .pinkCardStyle()
        }
        .buttonStyle(.plain)
    }
}

struct EmptyStateCard: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.pinkPrimary)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            Spacer()
        }
        .pinkCardStyle()
    }
}

struct HearingRowCard: View {
    let hearing: Hearing

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(hearing.courtName)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text(hearing.formattedTime)
                    .font(.subheadline.weight(.heavy))
                    .foregroundColor(.pinkPrimary)
            }
            HStack {
                Text(hearing.fileNumber)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.textSecondary)
                Text("•")
                    .foregroundColor(.textSecondary)
                Text(hearing.clientName)
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text(hearing.status.rawValue)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.pinkPrimary.opacity(0.15))
                    .foregroundColor(.pinkPrimary)
                    .clipShape(Capsule())
            }
        }
        .pinkCardStyle()
    }
}

struct DeadlineRowCard: View {
    let deadline: LegalDeadline

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(deadline.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text(deadline.statusBadgeText)
                    .font(.caption.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(deadline.daysRemaining <= 2 ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                    .foregroundColor(deadline.daysRemaining <= 2 ? .red : .orange)
                    .clipShape(Capsule())
            }
            HStack {
                Text(deadline.deadlineType.rawValue)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
                Spacer()
                if deadline.isExtendedByJudicialRecess {
                    Text("Adli Tatil Uzaması")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.purple)
                }
            }
        }
        .pinkCardStyle()
    }
}
