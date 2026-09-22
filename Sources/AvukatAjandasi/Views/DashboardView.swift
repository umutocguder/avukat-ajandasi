/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Main attorney command center: upcoming hearings, critical deadlines, active docket stats.
public struct DashboardView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingNewCaseSheet = false
    @State private var showingCalculatorSheet = false

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header greeting & Quick Stats
                    statsOverviewGrid

                    // Upcoming Hearings Section
                    upcomingHearingsSection

                    // Critical Deadlines Section
                    urgentDeadlinesSection

                    // Legal Compliance Footer
                    attributionFooter
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Avukat Ajandası")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button {
                        showingNewCaseSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingCalculatorSheet) {
                DeadlineCalculatorView(caseManager: caseManager)
            }
        }
    }

    // MARK: - Subviews

    private var statsOverviewGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
            StatCardView(
                title: "Aktif Dava",
                value: "\(caseManager.cases.count)",
                icon: "folder.fill",
                color: .blue
            )
            StatCardView(
                title: "Yaklaşan Celse",
                value: "\(caseManager.allUpcomingHearings.count)",
                icon: "calendar.badge.clock",
                color: .orange
            )
            StatCardView(
                title: "Kritik Süreler",
                value: "\(caseManager.allUrgentDeadlines.count)",
                icon: "hourglass",
                color: .red
            )
            StatCardView(
                title: "Süre Motoru",
                value: "HMK m. 104",
                icon: "scale.3d",
                color: .indigo
            ) {
                showingCalculatorSheet = true
            }
        }
    }

    private var upcomingHearingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Yaklaşan Duruşmalar", systemImage: "calendar")
                    .font(.headline)
                Spacer()
            }

            let hearings = caseManager.allUpcomingHearings.prefix(3)
            if hearings.isEmpty {
                EmptyStateCard(
                    title: "Planlı Duruşma Bulunmuyor",
                    subtitle: "Tüm duruşmalarınız güncel veya henüz eklenmedi.",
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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Kritik Yasal Süreler", systemImage: "alarm.waves.left.and.right.fill")
                    .font(.headline)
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
        VStack(spacing: 4) {
            Text("Created by 11hopem (11 Hopem Software Ltd. Şti.)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Text("Avukatlık Kanunu m. 36 ve KVKK Güvencesiyle %100 Yerel Veri Saklama")
                .font(.caption2)
                .foregroundStyle(.tertiary)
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
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBackground)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct EmptyStateCard: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(.accentColor)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct HearingRowCard: View {
    let hearing: Hearing

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(hearing.courtName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text(hearing.formattedTime)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            HStack {
                Text(hearing.fileNumber)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("•")
                    .foregroundColor(.secondary)
                Text(hearing.clientName)
                    .font(.caption)
                    .fontWeight(.medium)
                Spacer()
                Text(hearing.status.rawValue)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.blue.opacity(0.12))
                    .foregroundColor(.blue)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}

struct DeadlineRowCard: View {
    let deadline: LegalDeadline

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(deadline.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text(deadline.statusBadgeText)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(deadline.daysRemaining <= 2 ? Color.red.opacity(0.15) : Color.orange.opacity(0.15))
                    .foregroundColor(deadline.daysRemaining <= 2 ? .red : .orange)
                    .clipShape(Capsule())
            }
            HStack {
                Text(deadline.deadlineType.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                Spacer()
                if deadline.isExtendedByJudicialRecess {
                    Text("Adli Tatil Uzaması")
                        .font(.caption2)
                        .foregroundColor(.purple)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }
}
