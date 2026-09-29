/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Dedicated statutory deadline calculator view for Turkish procedural law.
/// Implements HMK m. 104 (Judicial Recess / Adli Tatil extension to September 7) and HMK m. 93 rollover.
/// Seamlessly harmonized with the app's signature pink card design system.
public struct DeadlineCalculatorView: View {
    @ObservedObject var caseManager: CaseManager
    @Environment(\.dismiss) var dismiss

    public let isModal: Bool

    @State private var serviceDate = Date()
    @State private var selectedType: DeadlineType = .civilAppeal
    @State private var customDaysString = "7"
    @State private var isSubjectToJudicialRecess = true
    @State private var selectedCaseId: UUID? = nil
    @State private var showingSavedToast = false

    private let calculator = DeadlineCalculator()

    public init(caseManager: CaseManager, isModal: Bool = false) {
        self.caseManager = caseManager
        self.isModal = isModal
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
            ScrollView {
                VStack(spacing: 16) {
                    // Card 1: Input Parameters
                    inputsCard

                    // Card 2: Calculation Results
                    resultsCard

                    // Card 3: Save to Case File (Optional)
                    if !caseManager.cases.isEmpty {
                        saveToCaseCard
                    }
                }
                .padding()
            }
            .background(Color.appBackground)
            .navigationTitle("Süre Motoru")
            .toolbar {
                if isModal {
                    ToolbarItem(placement: .adaptiveTrailing) {
                        Button("Kapat") {
                            dismiss()
                        }
                        .foregroundColor(.pinkPrimary)
                        .fontWeight(.semibold)
                    }
                }
            }
        }
    }

    // MARK: - Subcards

    private var inputsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Tebliğ ve Süre Seçimi", systemImage: "calendar.badge.clock")
                .font(.headline.weight(.bold))
                .foregroundColor(.textPrimary)

            Divider()
                .overlay(Color.cardBorder)

            // Date Picker Row
            DatePicker(
                "Tebliğ / Karar Tarihi",
                selection: $serviceDate,
                displayedComponents: .date
            )
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.textPrimary)
            .tint(.pinkPrimary)

            Divider()
                .overlay(Color.cardBorder)

            // Deadline Type Menu
            VStack(alignment: .leading, spacing: 6) {
                Text("Süre Türü")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textSecondary)

                Menu {
                    ForEach(DeadlineType.allCases) { type in
                        Button {
                            selectedType = type
                            isSubjectToJudicialRecess = type.isJudicialRecessApplicableByDefault
                        } label: {
                            HStack {
                                Text(type.rawValue)
                                if selectedType == type {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(selectedType.rawValue)
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.textPrimary)
                            .multilineTextAlignment(.leading)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.pinkPrimary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.chipBackground)
                    .cornerRadius(10)
                }
            }

            if selectedType == .custom {
                HStack {
                    Text("Özel Gün Sayısı:")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                    Spacer()
                    TextField("7", text: $customDaysString)
                        #if canImport(UIKit)
                        .keyboardType(.numberPad)
                        #endif
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.chipBackground)
                        .cornerRadius(8)
                }
            }

            Divider()
                .overlay(Color.cardBorder)

            // Adli Tatil Toggle
            Toggle(isOn: $isSubjectToJudicialRecess) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Adli Tatile Tabi (HMK m. 104)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.textPrimary)
                    Text("20 Temmuz – 31 Ağustos arasına denk gelirse 7 Eylül'e uzar")
                        .font(.caption2)
                        .foregroundColor(.textSecondary)
                }
            }
            .tint(.pinkPrimary)
        }
        .pinkCardStyle()
    }

    private var resultsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Hesaplama Sonucu", systemImage: "hourglass.badge.plus")
                    .font(.headline.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text("\(activeDays) Günlük Süre")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.pinkPrimary.opacity(0.15))
                    .foregroundColor(.pinkPrimary)
                    .clipShape(Capsule())
            }

            // Big Final Due Date Highlight
            VStack(alignment: .leading, spacing: 4) {
                Text("Son İşlem Günü:")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textSecondary)

                HStack(spacing: 8) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.title2)
                        .foregroundColor(.pinkPrimary)

                    Text(formatDate(calculationResult.finalDueDate))
                        .font(.title3.weight(.heavy))
                        .foregroundColor(.pinkPrimary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.pinkPrimary.opacity(0.08))
            .cornerRadius(12)

            // Judicial Recess Notice
            if calculationResult.isExtendedByJudicialRecess {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "sun.max.fill")
                        .font(.title3)
                        .foregroundColor(.purple)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Adli Tatil Uzaması (HMK m. 104)")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.purple)
                        Text("Son gün adli tatil dönemine rastladığından süre otomatik olarak 7 Eylül mesai bitimine uzatılmıştır.")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.purple.opacity(0.10))
                .cornerRadius(12)
            }

            // Weekend or Holiday Rollover Notice
            if calculationResult.isRolledOverWeekendOrHoliday {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "calendar.badge.checkmark")
                        .font(.title3)
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hafta Sonu / Resmi Tatil Devri")
                            .font(.subheadline.weight(.bold))
                            .foregroundColor(.orange)
                        Text("Son gün tatil gününe denk geldiğinden ilk mesai gününe aktarılmıştır.")
                            .font(.caption)
                            .foregroundColor(.textSecondary)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.orange.opacity(0.10))
                .cornerRadius(12)
            }

            Divider()
                .overlay(Color.cardBorder)

            // Legal explanation
            VStack(alignment: .leading, spacing: 4) {
                Text("Hukuki Gerekçe ve Mevzuat Özeti:")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textSecondary)
                Text(calculationResult.explanation)
                    .font(.caption)
                    .foregroundColor(.textPrimary)
                    .lineSpacing(3)
            }
        }
        .pinkCardStyle()
    }

    private var saveToCaseCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Dava Dosyasına Kaydet", systemImage: "folder.badge.plus")
                .font(.headline.weight(.bold))
                .foregroundColor(.textPrimary)

            Divider()
                .overlay(Color.cardBorder)

            VStack(alignment: .leading, spacing: 6) {
                Text("İlgili Dava Dosyası")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textSecondary)

                Menu {
                    Button("Seçiniz...") {
                        selectedCaseId = nil
                    }
                    ForEach(caseManager.cases) { caseFile in
                        Button("\(caseFile.fileNumber) - \(caseFile.clientName)") {
                            selectedCaseId = caseFile.id
                        }
                    }
                } label: {
                    HStack {
                        if let selectedId = selectedCaseId,
                           let c = caseManager.cases.first(where: { $0.id == selectedId }) {
                            Text("\(c.fileNumber) - \(c.clientName)")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.textPrimary)
                        } else {
                            Text("Dosya Seçiniz...")
                                .font(.subheadline)
                                .foregroundColor(.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.pinkPrimary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.chipBackground)
                    .cornerRadius(10)
                }
            }

            Button {
                saveDeadlineToSelectedCase()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: showingSavedToast ? "checkmark.circle.fill" : "plus.circle.fill")
                    Text(showingSavedToast ? "Dosyaya Başarıyla Eklendi ✓" : "Bu Yasal Süreyi Dosyaya Kaydet")
                        .fontWeight(.bold)
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(showingSavedToast ? Color.green : Color.pinkPrimary)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(selectedCaseId == nil || showingSavedToast)
            .opacity(selectedCaseId == nil ? 0.5 : 1.0)
        }
        .pinkCardStyle()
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
