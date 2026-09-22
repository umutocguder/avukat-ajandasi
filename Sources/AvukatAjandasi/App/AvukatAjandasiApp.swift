/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Main application entry point for Avukat Ajandası (LexiLaw).
/// Protects case data with Biometric Privacy Shield (Avukatlık Kanunu m. 36).
public struct MainTabView: View {
    @StateObject private var caseManager = CaseManager()
    @StateObject private var authService = BiometricAuthService()
    @Environment(\.scenePhase) private var scenePhase

    public init() {}

    public var body: some View {
        ZStack {
            if authService.isUnlocked {
                TabView {
                    DashboardView(caseManager: caseManager)
                        .tabItem {
                            Label("Özet", systemImage: "briefcase.fill")
                        }

                    CaseListView(caseManager: caseManager)
                        .tabItem {
                            Label("Davalar", systemImage: "folder.fill")
                        }

                    HearingCalendarView(caseManager: caseManager)
                        .tabItem {
                            Label("Duruşmalar", systemImage: "calendar")
                        }

                    DeadlineCalculatorView(caseManager: caseManager)
                        .tabItem {
                            Label("Süre Motoru", systemImage: "hourglass")
                        }
                }
            } else {
                BiometricLockScreenView(authService: authService)
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                authService.lockImmediately()
            }
        }
        .task {
            _ = await authService.authenticate()
        }
    }
}

/// Dedicated Face ID / Touch ID privacy barrier screen.
struct BiometricLockScreenView: View {
    @ObservedObject var authService: BiometricAuthService

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 72))
                .foregroundColor(.blue)

            VStack(spacing: 8) {
                Text("Avukat Ajandası")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                Text("Avukatlık Sırrı ve Biyometrik Güvenlik Kalkanı")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            if let error = authService.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            Button {
                Task {
                    _ = await authService.authenticate()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: authService.biometricType.contains("Face") ? "faceid" : "touchid")
                        .font(.title3)
                    Text("\(authService.biometricType) ile Aç")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .padding(.horizontal, 32)

            Text("Avukatlık Kanunu m. 36 ve KVKK uyarınca tüm veriler sadece bu cihazda korunur.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
                .padding(.bottom, 20)
        }
        .background(Color.appBackground)
    }
}

public struct AvukatAjandasiApp: App {
    public init() {}

    public var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
