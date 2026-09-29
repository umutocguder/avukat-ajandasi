/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

/// Comprehensive case detail view with hearings, deadlines, financials, and WhatsApp actions.
public struct CaseDetailView: View {
    public let caseFile: CaseFile
    @ObservedObject var caseManager: CaseManager

    @State private var showingAddHearingSheet = false
    @State private var showingAddDeadlineSheet = false
    @State private var showingWhatsAppAlert = false
    @State private var whatsAppPreviewMessage = ""

    private let whatsAppConsultant = WhatsAppConsultant()

    public init(caseFile: CaseFile, caseManager: CaseManager) {
        self.caseFile = caseFile
        self.caseManager = caseManager
    }

    private var currentCase: CaseFile {
        caseManager.cases.first(where: { $0.id == caseFile.id }) ?? caseFile
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Docket Card
                docketHeaderCard

                // Client & Parties Card
                partiesCard

                // Financials Overview Card
                financialsCard

                // Hearings Section
                hearingsSection

                // Deadlines Section
                deadlinesSection

                // Internal Notes Card
                if !currentCase.notes.isEmpty {
                    notesCard
                }
            }
            .padding()
        }
        .background(Color.appBackground)
        .navigationTitle(currentCase.fileNumber)
        .inlineTitleMode()
        .toolbar {
            ToolbarItem(placement: .adaptiveTrailing) {
                Menu {
                    Button {
                        showingAddHearingSheet = true
                    } label: {
                        Label("Duruşma Ekle", systemImage: "calendar.badge.plus")
                    }
                    Button {
                        showingAddDeadlineSheet = true
                    } label: {
                        Label("Yasal Süre Ekle", systemImage: "clock.badge.plus")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddHearingSheet) {
            AddHearingSheetView(caseFile: currentCase, caseManager: caseManager)
        }
        .sheet(isPresented: $showingAddDeadlineSheet) {
            AddDeadlineSheetView(caseFile: currentCase, caseManager: caseManager)
        }
        .alert("Müvekkile WhatsApp Mesajı Gönder", isPresented: $showingWhatsAppAlert) {
            Button("WhatsApp ile Gönder") {
                if let url = whatsAppConsultant.createWhatsAppURL(
                    phoneNumber: currentCase.clientPhone,
                    messageText: whatsAppPreviewMessage
                ) {
                    #if canImport(UIKit)
                    UIApplication.shared.open(url)
                    #endif
                }
            }
            Button("Vazgeç", role: .cancel) {}
        } message: {
            Text(whatsAppPreviewMessage)
        }
    }

    // MARK: - Subviews

    private var docketHeaderCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(currentCase.courtName)
                    .font(.headline)
                Spacer()
                Text(currentCase.caseType.rawValue)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.pinkPrimary.opacity(0.12))
                    .foregroundColor(.pinkPrimary)
                    .clipShape(Capsule())
            }

            Text("Aşama: \(currentCase.currentStage.rawValue)")
                .font(.subheadline)
                .foregroundColor(.secondary)

            if !currentCase.subject.isEmpty {
                Text(currentCase.subject)
                    .font(.body)
                    .padding(.top, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    private var partiesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Taraf Bilgileri")
                .font(.headline)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Müvekkil (\(currentCase.clientRole.rawValue))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(currentCase.clientName)
                        .font(.body)
                        .fontWeight(.semibold)
                    if !currentCase.clientPhone.isEmpty {
                        Text(currentCase.clientPhone)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                Spacer()
                if !currentCase.clientPhone.isEmpty {
                    Button {
                        sendClientWhatsAppUpdate()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "message.fill")
                            Text("WhatsApp")
                        }
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                    }
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 2) {
                Text("Karşı Taraf")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(currentCase.opponentName.isEmpty ? "Belirtilmedi" : currentCase.opponentName)
                    .font(.body)
                if let attorney = currentCase.opponentAttorney, !attorney.isEmpty {
                    Text("Vekili: \(attorney)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    private var financialsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Vekalet Ücreti & Masraf Takibi")
                .font(.headline)

            HStack {
                VStack(alignment: .leading) {
                    Text("Anlaşılan Ücret")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatCurrency(currentCase.attorneyFee ?? 0))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Kalan Bakiye")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(formatCurrency(currentCase.remainingFee))
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(currentCase.remainingFee > 0 ? .red : .green)
                }
            }
        }
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    private var hearingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Duruşmalar (Celseler)")
                    .font(.headline)
                Spacer()
                Button {
                    showingAddHearingSheet = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }

            if currentCase.hearings.isEmpty {
                Text("Henüz duruşma kaydı bulunmuyor.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(currentCase.hearings) { hearing in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(hearing.formattedDate)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Spacer()
                            Text(hearing.formattedTime)
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.pinkPrimary)
                        }
                        if !hearing.courtroom.isEmpty {
                            Text("Salon: \(hearing.courtroom)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        if !hearing.interlocutoryOrders.isEmpty {
                            Text("Ara Karar: \(hearing.interlocutoryOrders)")
                                .font(.caption)
                                .padding(.top, 2)
                        }
                    }
                    .padding()
                    .background(Color.cardBackground)
                    .cornerRadius(10)
                }
            }
        }
    }

    private var deadlinesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Yasal Süreler")
                    .font(.headline)
                Spacer()
                Button {
                    showingAddDeadlineSheet = true
                } label: {
                    Image(systemName: "plus.circle")
                }
            }

            if currentCase.deadlines.isEmpty {
                Text("Henüz yasal süre eklenmedi.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ForEach(currentCase.deadlines) { deadline in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(deadline.title)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text(deadline.deadlineType.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Button {
                            caseManager.toggleDeadline(caseId: currentCase.id, deadlineId: deadline.id)
                        } label: {
                            Image(systemName: deadline.isCompleted ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundColor(deadline.isCompleted ? .green : .secondary)
                        }
                    }
                    .padding()
                    .background(Color.cardBackground)
                    .cornerRadius(10)
                }
            }
        }
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Dosya Notları")
                .font(.headline)
            Text(currentCase.notes)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground)
        .cornerRadius(12)
    }

    private func sendClientWhatsAppUpdate() {
        let lastHearing = currentCase.hearings.last
        whatsAppPreviewMessage = whatsAppConsultant.generateHearingUpdateMessage(
            clientName: currentCase.clientName,
            courtName: currentCase.courtName,
            fileNumber: currentCase.fileNumber,
            ordersSummary: lastHearing?.interlocutoryOrders ?? "",
            nextHearingDate: lastHearing?.nextHearingDate
        )
        showingWhatsAppAlert = true
    }

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "₺"
        formatter.maximumFractionDigits = 0
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: NSNumber(value: amount)) ?? "\(amount) ₺"
    }
}

struct AddHearingSheetView: View {
    @Environment(\.dismiss) var dismiss
    let caseFile: CaseFile
    @ObservedObject var caseManager: CaseManager

    @State private var date = Date()
    @State private var courtroom = ""
    @State private var orders = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Duruşma Tarihi ve Saati", selection: $date)
                TextField("Duruşma Salonu / Kat", text: $courtroom)
                TextField("Verilen Ara Kararlar", text: $orders, axis: .vertical)
                TextField("Özel Celse Notları", text: $notes, axis: .vertical)
            }
            .navigationTitle("Yeni Duruşma Ekle")
            .inlineTitleMode()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        let hearing = Hearing(
                            caseId: caseFile.id,
                            courtName: caseFile.courtName,
                            fileNumber: caseFile.fileNumber,
                            clientName: caseFile.clientName,
                            date: date,
                            courtroom: courtroom,
                            interlocutoryOrders: orders,
                            notes: notes
                        )
                        caseManager.addHearing(to: caseFile.id, hearing: hearing)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct AddDeadlineSheetView: View {
    @Environment(\.dismiss) var dismiss
    let caseFile: CaseFile
    @ObservedObject var caseManager: CaseManager

    @State private var title = ""
    @State private var deadlineType: DeadlineType = .civilAppeal
    @State private var serviceDate = Date()
    @State private var isJudicialRecess = true

    private let calculator = DeadlineCalculator()

    var body: some View {
        NavigationStack {
            Form {
                TextField("Süre Başlığı (Örn: İstinaf Dilekçesi)", text: $title)
                Picker("Süre Türü", selection: $deadlineType) {
                    ForEach(DeadlineType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                DatePicker("Tebliğ Tarihi", selection: $serviceDate, displayedComponents: .date)
                Toggle("Adli Tatile Tabi (HMK m. 104)", isOn: $isJudicialRecess)
            }
            .navigationTitle("Yasal Süre Ekle")
            .inlineTitleMode()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        let result = calculator.calculateDeadline(
                            serviceDate: serviceDate,
                            durationDays: deadlineType.defaultDays,
                            isSubjectToJudicialRecess: isJudicialRecess
                        )
                        let deadline = LegalDeadline(
                            caseId: caseFile.id,
                            title: title.isEmpty ? deadlineType.rawValue : title,
                            deadlineType: deadlineType,
                            serviceDate: serviceDate,
                            statutoryDurationDays: deadlineType.defaultDays,
                            isSubjectToJudicialRecess: isJudicialRecess,
                            calculatedDueDate: result.finalDueDate,
                            isExtendedByJudicialRecess: result.isExtendedByJudicialRecess,
                            notes: result.explanation
                        )
                        caseManager.addDeadline(to: caseFile.id, deadline: deadline)
                        dismiss()
                    }
                }
            }
        }
    }
}
