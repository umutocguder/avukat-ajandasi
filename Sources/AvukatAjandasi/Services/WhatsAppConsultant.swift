/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

#if canImport(UIKit)
import UIKit
#endif

/// Generates professional legal updates and direct WhatsApp links for client communication.
public struct WhatsAppConsultant: Sendable {

    public init() {}

    /// Cleans phone numbers into international WhatsApp standard (e.g. "+905551112233" -> "905551112233").
    public func sanitizePhoneNumber(_ phone: String) -> String {
        let digitsOnly = phone.filter { "0123456789".contains($0) }
        if digitsOnly.hasPrefix("0") && digitsOnly.count == 11 {
            // e.g. 05321234567 -> 905321234567
            return "9" + digitsOnly
        }
        if digitsOnly.count == 10 {
            // e.g. 5321234567 -> 905321234567
            return "90" + digitsOnly
        }
        return digitsOnly
    }

    /// Composes a formal and clear hearing outcome notice for the client.
    public func generateHearingUpdateMessage(
        clientName: String,
        courtName: String,
        fileNumber: String,
        ordersSummary: String,
        nextHearingDate: Date? = nil,
        attorneyName: String = "Avukatınız"
    ) -> String {
        var message = """
        Sayın \(clientName),

        \(courtName) nezdinde görülmekte olan \(fileNumber) sayılı dosyanızın duruşması tamamlanmıştır.

        Celsede Verilen Ara Kararlar ve Gelişmeler:
        \(ordersSummary.isEmpty ? "Duruşma tutanağı tanzim edilmiş olup dosyadaki işlemler devam etmektedir." : ordersSummary)
        """

        if let nextDate = nextHearingDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .long
            formatter.timeStyle = .short
            formatter.locale = Locale(identifier: "tr_TR")
            message += "\n\nBir Sonraki Duruşma Günü: \(formatter.string(from: nextDate))"
        }

        message += "\n\nBilgilerinize sunar, iyi günler dileriz.\n\(attorneyName)"
        return message
    }

    /// Constructs the WhatsApp deep-link URL.
    public func createWhatsAppURL(phoneNumber: String, messageText: String) -> URL? {
        let cleanPhone = sanitizePhoneNumber(phoneNumber)
        guard let encodedText = messageText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            return nil
        }
        let urlString = "https://wa.me/\(cleanPhone)?text=\(encodedText)"
        return URL(string: urlString)
    }
}
