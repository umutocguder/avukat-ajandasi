/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import SwiftUI

/// Main application entry point for 'elifi seviyorum' (Avukat Ajandası).
public struct MainTabView: View {
    @StateObject private var caseManager = CaseManager()

    public init() {}

    public var body: some View {
        TabView {
            DashboardView(caseManager: caseManager)
                .tabItem {
                    Label("Özet", systemImage: "sparkles")
                }

            CaseListView(caseManager: caseManager)
                .tabItem {
                    Label("Davalar", systemImage: "folder.fill")
                }

            HearingCalendarView(caseManager: caseManager)
                .tabItem {
                    Label("Duruşmalar", systemImage: "calendar")
                }

            AppointmentsView(caseManager: caseManager)
                .tabItem {
                    Label("Randevular", systemImage: "person.crop.calendar.fill")
                }

            DeadlineCalculatorView(caseManager: caseManager)
                .tabItem {
                    Label("Süre Motoru", systemImage: "hourglass")
                }
        }
        .tint(Color.pinkPrimary)
    }
}

/// High-contrast romantic pink cover and biometric privacy screen.
struct BiometricLockScreenView: View {
    @ObservedObject var authService: BiometricAuthService

    var body: some View {
        ZStack {
            LinearGradient.pinkCoverGradient
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Cover Hero Icon
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 120, height: 120)

                    Image(systemName: "heart.circle.fill")
                        .font(.system(size: 84))
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
                }

                VStack(spacing: 10) {
                    Text("elifi seviyorum")
                        .font(.system(size: 38, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: Color.black.opacity(0.35), radius: 6, x: 0, y: 3)

                    Text("Avukatlık Sırrı & Biyometrik Koruma Kalkanı")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.95))
                        .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)

                    Text("Özel Hukuk & Ajanda Asistanı")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.white.opacity(0.2))
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                }

                if let error = authService.errorMessage {
                    Text(error)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Color.black.opacity(0.4))
                        .cornerRadius(12)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Spacer()

                // Unlock Button (Crisp White Card with Deep Rose Text)
                Button {
                    Task {
                        _ = await authService.authenticate()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: authService.biometricType.contains("Face") ? "faceid" : "touchid")
                            .font(.title2.weight(.bold))
                        Text("\(authService.biometricType) ile Giriş Yap")
                            .font(.headline.weight(.bold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.white)
                    .foregroundColor(Color.pinkPrimary)
                    .cornerRadius(18)
                    .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
                }
                .padding(.horizontal, 28)

                Text("Avukatlık Kanunu m. 36 ve KVKK uyarınca tüm veriler yalnızca bu cihazda korunur.")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.white.opacity(0.90))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 24)
                    .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
            }
        }
    }
}

#if APP_MAIN
@main
#endif
public struct AvukatAjandasiApp: App {
    public init() {}

    public var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
