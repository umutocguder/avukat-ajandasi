/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Dedicated statutory deadline calculator view for Turkish procedural law.
/// Implements HMK m. 104 (Judicial Recess / Adli Tatil extension to September 7) and HMK m. 93 rollover.
public struct DeadlineCalculatorView: View {
    @ObservedObject var caseManager: CaseManager
    @Environment(\.dismiss) var dismiss

    @State private var serviceDate = Date()
    @State private var selectedType: DeadlineType = .civilAppeal
    @State private var customDaysString = "7"
    @State private var isSubjectToJudicialRecess = true
    @State private var selectedCaseId: UUID? = nil
    @State private var showingSavedToast = false

    private let calculator = DeadlineCalculator()

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    private var activeDays: Int {
        if selectedType == .custom {
            return Int(customDaysString) ?? 7
        }
        return selectedType.defaultDays
    }

    private var calculationResult: DeadlineCalculationResult {
        calculator.calculateDeadline(
            serviceDate: serviceDate,
            durationDays: activeDays,
            isSubjectToJudicialRecess: isSubjectToJudicialRecess
        )
    }

    public var body: some View {
        NavigationStack {
            Form {
                // Section 1: Inputs
                Section("Tebliğ ve Süre Seçimi") {
                    DatePicker("Tebliğ / Karar Tarihi", selection: $serviceDate, displayedComponents: .date)

                    Picker("Süre Türü", selection: $selectedType) {
                        ForEach(DeadlineType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .onChange(of: selectedType) { _, newValue in
                        isSubjectToJudicialRecess = newValue.isJudicialRecessApplicableByDefault
                    }

                    if selectedType == .custom {
                        HStack {
                            Text("Gün Sayısı")
                            Spacer()
                            TextField("7", text: $customDaysString)
                                #if canImport(UIKit)
                                .keyboardType(.numberPad)
                                #endif
                                .multilineTextAlignment(.trailing)
                                .frame(width: 80)
                        }
                    }

                    Toggle("Adli Tatile Tabi (HMK m. 104)", isOn: $isSubjectToJudicialRecess)
                }

                // Section 2: Calculation Results
                Section("Hesaplama Sonucu") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Son İşlem Günü:")
                                .font(.headline)
                            Spacer()
                            Text(formatDate(calculationResult.finalDueDate))
                                .font(.headline)
                                .foregroundColor(.red)
                        }

                        if calculationResult.isExtendedByJudicialRecess {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "sun.max.fill")
                                    .foregroundColor(.purple)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Adli Tatil Uzaması (HMK m. 104)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.purple)
                                    Text("Süre adli tatile rastladığından otomatik olarak 7 Eylül mesai bitimine uzatılmıştır.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(8)
                            .background(Color.purple.opacity(0.1))
                            .cornerRadius(8)
                        }

                        if calculationResult.isRolledOverWeekendOrHoliday {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "calendar.badge.exclamationmark")
                                    .foregroundColor(.orange)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Hafta Sonu / Resmi Tatil Devri")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.orange)
                                    Text("Son gün tatile denk geldiğinden ilk iş gününe aktarılmıştır.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(8)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(8)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Hukuki Gerekçe ve Açıklama:")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                            Text(calculationResult.explanation)
                                .font(.caption)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Section 3: Save to Case File
                if !caseManager.cases.isEmpty {
                    Section("Dava Dosyasına Kaydet") {
                        Picker("İlgili Dava Dosyası", selection: $selectedCaseId) {
                            Text("Seçiniz...").tag(UUID?.none)
                            ForEach(caseManager.cases) { caseFile in
                                Text("\(caseFile.fileNumber) - \(caseFile.clientName)").tag(UUID?.some(caseFile.id))
                            }
                        }

                        Button {
                            saveDeadlineToSelectedCase()
                        } label: {
                            HStack {
                                Spacer()
                                Text(showingSavedToast ? "Dosyaya Eklendi ✓" : "Bu Süreyi Dosyaya Kaydet")
                                    .fontWeight(.semibold)
                                    .foregroundColor(showingSavedToast ? .green : .blue)
                                Spacer()
                            }
                        }
                        .disabled(selectedCaseId == nil || showingSavedToast)
                    }
                }
            }
            .navigationTitle("Yasal Süre Hesaplayıcı")
            .inlineTitleMode()
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveDeadlineToSelectedCase() {
        guard let caseId = selectedCaseId else { return }
        let deadline = LegalDeadline(
            caseId: caseId,
            title: selectedType.rawValue,
            deadlineType: selectedType,
            serviceDate: serviceDate,
            statutoryDurationDays: activeDays,
            isSubjectToJudicialRecess: isSubjectToJudicialRecess,
            calculatedDueDate: calculationResult.finalDueDate,
            isExtendedByJudicialRecess: calculationResult.isExtendedByJudicialRecess,
            notes: calculationResult.explanation
        )
        caseManager.addDeadline(to: caseId, deadline: deadline)
        showingSavedToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showingSavedToast = false
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
}
