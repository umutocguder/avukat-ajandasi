/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// High-contrast view for managing and scheduling client consultation appointments.
public struct AppointmentsView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingAddSheet = false
    @State private var selectedFilter: AppointmentStatus? = nil

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    private var filteredAppointments: [ClientAppointment] {
        if let filter = selectedFilter {
            return caseManager.appointments.filter { $0.status == filter }
        }
        return caseManager.appointments
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter Capsule Row
                filterPickerBar
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(Color.appBackground)

                if filteredAppointments.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(filteredAppointments) { appointment in
                            AppointmentCardRow(
                                appointment: appointment,
                                caseManager: caseManager
                            )
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                        .onDelete(perform: deleteAppointments)
                    }
                    .adaptiveListStyle()
                }
            }
            .background(Color.appBackground)
            .navigationTitle("Müvekkil Randevuları")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.pinkPrimary)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                NewAppointmentSheet(caseManager: caseManager)
            }
        }
    }

    // MARK: - Subviews

    private var filterPickerBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                AppointmentFilterPill(title: "Tümü", isSelected: selectedFilter == nil) {
                    selectedFilter = nil
                }
                ForEach(AppointmentStatus.allCases) { status in
                    AppointmentFilterPill(title: status.rawValue, isSelected: selectedFilter == status) {
                        selectedFilter = status
                    }
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 56))
                .foregroundColor(.pinkPrimary)

            Text("Kayıtlı Randevu Bulunmuyor")
                .font(.headline.weight(.bold))
                .foregroundColor(.textPrimary)

            Text("Müvekkillerinizle yapacağınız görüşmeleri ekleyerek ajandanızı düzenli tutun.")
                .font(.subheadline)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Button {
                showingAddSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Yeni Randevu Ekle")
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

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }

    private func deleteAppointments(at offsets: IndexSet) {
        let itemsToDelete = offsets.map { filteredAppointments[$0] }
        for item in itemsToDelete {
            caseManager.deleteAppointment(id: item.id)
        }
    }
}

// MARK: - Filter Pill

private struct AppointmentFilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote.weight(isSelected ? .bold : .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.pinkPrimary : Color.chipBackground)
                .foregroundColor(isSelected ? .white : .textPrimary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color.cardBorder, lineWidth: 1)
                )
        }
    }
}

// MARK: - Appointment Row

private struct AppointmentCardRow: View {
    let appointment: ClientAppointment
    @ObservedObject var caseManager: CaseManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(appointment.clientName)
                        .font(.headline.weight(.bold))
                        .foregroundColor(.textPrimary)

                    Text(appointment.topic)
                        .font(.subheadline)
                        .foregroundColor(.textSecondary)
                        .lineLimit(2)
                }

                Spacer()

                StatusBadge(status: appointment.status)
            }

            Divider()
                .overlay(Color.cardBorder)

            HStack(spacing: 16) {
                Label(appointment.formattedDateTime, systemImage: "clock.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.pinkPrimary)

                Label(appointment.location.rawValue, systemImage: appointment.location.iconName)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }

            if !appointment.notes.isEmpty {
                Text(appointment.notes)
                    .font(.caption)
                    .foregroundColor(.textPrimary)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.chipBackground)
                    .cornerRadius(8)
            }

            // Quick actions (Call, WhatsApp, Status toggle)
            HStack(spacing: 12) {
                if !appointment.clientPhone.isEmpty {
                    Button {
                        if let url = URL(string: "tel://\(appointment.clientPhone.filter { $0.isNumber })") {
                            #if canImport(UIKit)
                            UIApplication.shared.open(url)
                            #endif
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "phone.fill")
                            Text("Ara")
                        }
                        .font(.caption.weight(.bold))
                        .foregroundColor(.pinkPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.pinkPrimary.opacity(0.12))
                        .cornerRadius(8)
                    }

                    Button {
                        let sanitized = appointment.clientPhone.filter { $0.isNumber }
                        if let url = URL(string: "https://wa.me/\(sanitized)") {
                            #if canImport(UIKit)
                            UIApplication.shared.open(url)
                            #endif
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "message.fill")
                            Text("WhatsApp")
                        }
                        .font(.caption.weight(.bold))
                        .foregroundColor(.green)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.green.opacity(0.12))
                        .cornerRadius(8)
                    }
                }

                Spacer()

                Menu {
                    ForEach(AppointmentStatus.allCases) { newStatus in
                        Button(newStatus.rawValue) {
                            var updated = appointment
                            updated.status = newStatus
                            caseManager.updateAppointment(updated)
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text("Durum Değiştir")
                        Image(systemName: "chevron.up.chevron.down")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.textSecondary)
                }
            }
        }
        .pinkCardStyle()
    }
}

private struct StatusBadge: View {
    let status: AppointmentStatus

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.iconName)
            Text(status.rawValue)
        }
        .font(.caption2.weight(.bold))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(badgeColor.opacity(0.15))
        .foregroundColor(badgeColor)
        .cornerRadius(8)
    }

    private var badgeColor: Color {
        switch status {
        case .scheduled: return .pinkPrimary
        case .completed: return .green
        case .postponed: return .orange
        case .cancelled: return .gray
        }
    }
}

// MARK: - New Appointment Sheet

struct NewAppointmentSheet: View {
    @ObservedObject var caseManager: CaseManager
    @Environment(\.dismiss) private var dismiss

    @State private var clientName = ""
    @State private var clientPhone = ""
    @State private var appointmentDate = Date().addingTimeInterval(3600)
    @State private var durationMinutes = 45
    @State private var topic = ""
    @State private var notes = ""
    @State private var location: AppointmentLocation = .office
    @State private var selectedCaseId: UUID? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section("Müvekkil Bilgileri") {
                    TextField("Müvekkil Adı Soyadı", text: $clientName)
                    TextField("Telefon Numarası (05xx)", text: $clientPhone)
                        #if canImport(UIKit)
                        .keyboardType(.phonePad)
                        #endif

                    Picker("İlgili Dava Dosyası", selection: $selectedCaseId) {
                        Text("Bağımsız Görüşme (Dava Yok)").tag(UUID?.none)
                        ForEach(caseManager.cases) { caseFile in
                            Text("\(caseFile.fileNumber) - \(caseFile.clientName)").tag(UUID?.some(caseFile.id))
                        }
                    }
                }

                Section("Randevu Detayları") {
                    DatePicker("Tarih & Saat", selection: $appointmentDate, in: Date()...)
                    Picker("Görüşme Yeri", selection: $location) {
                        ForEach(AppointmentLocation.allCases) { loc in
                            Label(loc.rawValue, systemImage: loc.iconName).tag(loc)
                        }
                    }
                    Stepper("Tahmini Süre: \(durationMinutes) dakika", value: $durationMinutes, in: 15...180, step: 15)
                }

                Section("Görüşme Konusu & Notlar") {
                    TextField("Konu (örn. İtiraz Dilekçesi İncelemesi)", text: $topic)
                    TextField("Görüşme Öncesi Notlar", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Yeni Randevu")
            .inlineTitleMode()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        saveAppointment()
                    }
                    .disabled(clientName.trimmingCharacters(in: .whitespaces).isEmpty || topic.trimmingCharacters(in: .whitespaces).isEmpty)
                    .foregroundColor(.pinkPrimary)
                    .fontWeight(.bold)
                }
            }
        }
    }

    private func saveAppointment() {
        let newAppointment = ClientAppointment(
            clientName: clientName.trimmingCharacters(in: .whitespaces),
            clientPhone: clientPhone.trimmingCharacters(in: .whitespaces),
            appointmentDate: appointmentDate,
            durationMinutes: durationMinutes,
            topic: topic.trimmingCharacters(in: .whitespaces),
            notes: notes.trimmingCharacters(in: .whitespaces),
            location: location,
            associatedCaseId: selectedCaseId
        )
        caseManager.addAppointment(newAppointment)
        dismiss()
    }
}
