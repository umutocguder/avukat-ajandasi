/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Searchable and filterable case docket directory.
public struct CaseListView: View {
    @ObservedObject var caseManager: CaseManager
    @State private var showingAddCaseSheet = false

    public init(caseManager: CaseManager) {
        self.caseManager = caseManager
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Filter Pills
                categoryFilterScrollView

                // Cases List
                if caseManager.filteredCases.isEmpty {
                    VStack(spacing: 12) {
                        Spacer()
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("Aramanıza Uygun Dava Bulunamadı")
                            .font(.headline)
                        Text("Arama kriterlerinizi değiştirebilir veya yeni dava ekleyebilirsiniz.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(caseManager.filteredCases) { caseFile in
                            NavigationLink {
                                CaseDetailView(caseFile: caseFile, caseManager: caseManager)
                            } label: {
                                CaseRowCell(caseFile: caseFile)
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                        .onDelete(perform: deleteCases)
                    }
                    .adaptiveListStyle()
                }
            }
            .searchable(text: $caseManager.searchText, prompt: "Müvekkil, Mahkeme, Esas No veya Konu ara")
            .navigationTitle("Dava Dosyaları")
            .toolbar {
                ToolbarItem(placement: .adaptiveTrailing) {
                    Button {
                        showingAddCaseSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddCaseSheet) {
                NewCaseSheetView(caseManager: caseManager)
            }
        }
    }

    private var categoryFilterScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterPill(title: "Tümü", isSelected: caseManager.selectedTypeFilter == nil) {
                    caseManager.selectedTypeFilter = nil
                }
                ForEach(CaseType.allCases) { type in
                    FilterPill(title: type.rawValue, isSelected: caseManager.selectedTypeFilter == type) {
                        caseManager.selectedTypeFilter = type
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color.appBackground)
    }

    private func deleteCases(at offsets: IndexSet) {
        for index in offsets {
            let item = caseManager.filteredCases[index]
            caseManager.deleteCase(id: item.id)
        }
    }
}

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .bold : .semibold)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(isSelected ? Color.pinkPrimary : Color.chipBackground)
                .foregroundColor(isSelected ? .white : .textPrimary)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(isSelected ? Color.clear : Color.cardBorder, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

struct CaseRowCell: View {
    let caseFile: CaseFile

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(caseFile.fileNumber)
                    .font(.headline.weight(.bold))
                    .foregroundColor(.textPrimary)
                Spacer()
                Text(caseFile.caseType.rawValue)
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.pinkPrimary.opacity(0.15))
                    .foregroundColor(.pinkPrimary)
                    .clipShape(Capsule())
            }

            Text(caseFile.courtName)
                .font(.subheadline)
                .foregroundColor(.textSecondary)

            HStack {
                Label(caseFile.clientName, systemImage: "person.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.textPrimary)
                Text("(\(caseFile.clientRole.rawValue))")
                    .font(.caption2)
                    .foregroundColor(.textSecondary)
                Spacer()
                Text(caseFile.currentStage.rawValue)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(.textSecondary)
            }
        }
        .pinkCardStyle()
    }
}

struct NewCaseSheetView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var caseManager: CaseManager

    @State private var fileNumber = ""
    @State private var courtName = ""
    @State private var caseType: CaseType = .civil
    @State private var clientName = ""
    @State private var clientPhone = ""
    @State private var clientRole: ClientRole = .plaintiff
    @State private var opponentName = ""
    @State private var subject = ""
    @State private var attorneyFeeString = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Dava & Mahkeme Bilgileri") {
                    TextField("Esas No (Örn: 2024/142 E.)", text: $fileNumber)
                    TextField("Mahkeme (Örn: İstanbul 4. Asliye Hukuk)", text: $courtName)
                    Picker("Dava Türü", selection: $caseType) {
                        ForEach(CaseType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    TextField("Dava Konusu / Özeti", text: $subject)
                }

                Section("Müvekkil Bilgileri") {
                    TextField("Müvekkil Adı Soyadı", text: $clientName)
                    TextField("Telefon Numarası", text: $clientPhone)
                    Picker("Müvekkil Sıfatı", selection: $clientRole) {
                        ForEach(ClientRole.allCases) { role in
                            Text(role.rawValue).tag(role)
                        }
                    }
                }

                Section("Karşı Taraf & Ücret") {
                    TextField("Karşı Taraf Adı", text: $opponentName)
                    TextField("Vekalet Ücreti (TL)", text: $attorneyFeeString)
                }
            }
            .navigationTitle("Yeni Dava Kaydı")
            .inlineTitleMode()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        let fee = Double(attorneyFeeString.replacingOccurrences(of: ",", with: "."))
                        let newCase = CaseFile(
                            fileNumber: fileNumber.isEmpty ? "2026/Yeni E." : fileNumber,
                            courtName: courtName.isEmpty ? "Asliye Hukuk Mahkemesi" : courtName,
                            caseType: caseType,
                            clientName: clientName.isEmpty ? "Müvekkil" : clientName,
                            clientPhone: clientPhone,
                            clientRole: clientRole,
                            opponentName: opponentName,
                            subject: subject,
                            attorneyFee: fee
                        )
                        caseManager.addCase(newCase)
                        dismiss()
                    }
                    .disabled(fileNumber.isEmpty && clientName.isEmpty)
                }
            }
        }
    }
}
