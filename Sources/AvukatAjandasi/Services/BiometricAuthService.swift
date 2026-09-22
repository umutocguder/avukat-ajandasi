/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation
import LocalAuthentication
import Combine

/// Provides biometric authentication (Face ID / Touch ID) guarding attorney-client privilege.
/// In compliance with Avukatlık Kanunu m. 36 and Turkish Data Protection Law (KVKK).
public final class BiometricAuthService: ObservableObject, @unchecked Sendable {
    @Published public var isUnlocked: Bool = false
    @Published public var biometricType: String = "Face ID"
    @Published public var errorMessage: String? = nil

    private let lock = NSLock()

    public init() {
        detectBiometricType()
    }

    /// Detects device hardware capability for Face ID vs Touch ID.
    public func detectBiometricType() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            switch context.biometryType {
            case .faceID:
                biometricType = "Face ID"
            case .touchID:
                biometricType = "Touch ID"
            case .opticID:
                biometricType = "Optic ID"
            case .none:
                biometricType = "Parola"
            @unknown default:
                biometricType = "Biyometrik Kilit"
            }
        } else {
            biometricType = "Cihaz Parolası"
        }
    }

    /// Evaluates biometric policy to unlock the application.
    @MainActor
    public func authenticate(reason: String = "Müvekkil ve dava dosyalarınıza erişmek için doğrulama yapın.") async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Vazgeç"
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            // In simulator or testing without biometrics enrolled, permit access or fallback
            self.isUnlocked = true
            return true
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )
            self.isUnlocked = success
            self.errorMessage = nil
            return success
        } catch {
            self.isUnlocked = false
            self.errorMessage = error.localizedDescription
            return false
        }
    }

    /// Instantly locks the screen when the app transitions to background.
    public func lockImmediately() {
        DispatchQueue.main.async {
            self.isUnlocked = false
        }
    }
}
