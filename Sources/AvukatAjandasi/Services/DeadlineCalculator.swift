/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import Foundation

/// Calculation result containing the final due date and procedural legal notes.
public struct DeadlineCalculationResult: Equatable, Sendable {
    public let originalDueDate: Date
    public let finalDueDate: Date
    public let isExtendedByJudicialRecess: Bool
    public let isRolledOverWeekendOrHoliday: Bool
    public let explanation: String

    public init(
        originalDueDate: Date,
        finalDueDate: Date,
        isExtendedByJudicialRecess: Bool,
        isRolledOverWeekendOrHoliday: Bool,
        explanation: String
    ) {
        self.originalDueDate = originalDueDate
        self.finalDueDate = finalDueDate
        self.isExtendedByJudicialRecess = isExtendedByJudicialRecess
        self.isRolledOverWeekendOrHoliday = isRolledOverWeekendOrHoliday
        self.explanation = explanation
    }
}

/// Statutory deadline calculation engine for Turkish Procedural Law (HMK, CMK, İİK).
public struct DeadlineCalculator: Sendable {

    public init() {}

    /// Calculates a statutory deadline given a service/start date, duration in days or weeks,
    /// and whether the subject matter is bound to Judicial Recess (Adli Tatil - HMK m. 104).
    ///
    /// - Parameters:
    ///   - serviceDate: The date of notification/service (Tebliğ Tarihi).
    ///   - durationDays: Number of days (e.g. 7, 14, 15).
    ///   - isSubjectToJudicialRecess: If true, HMK m. 104 rules apply.
    ///   - calendar: Calendar to use (defaults to Gregorian with Turkish locale).
    /// - Returns: `DeadlineCalculationResult` with final date and procedural rationale.
    public func calculateDeadline(
        serviceDate: Date,
        durationDays: Int,
        isSubjectToJudicialRecess: Bool,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> DeadlineCalculationResult {
        var cal = calendar
        cal.locale = Locale(identifier: "tr_TR")
        cal.timeZone = TimeZone(identifier: "Europe/Istanbul") ?? .current

        let startOfServiceDay = cal.startOfDay(for: serviceDate)

        // HMK m. 91: Time periods start the day after the service date.
        guard let nominalDueDate = cal.date(byAdding: .day, value: durationDays, to: startOfServiceDay) else {
            return DeadlineCalculationResult(
                originalDueDate: serviceDate,
                finalDueDate: serviceDate,
                isExtendedByJudicialRecess: false,
                isRolledOverWeekendOrHoliday: false,
                explanation: "Tarih hesaplama hatası oluştu."
            )
        }

        var currentDueDate = nominalDueDate
        var extendedByRecess = false
        var recessExplanation = ""

        // 1. Check Judicial Recess (Adli Tatil: 20 Temmuz - 31 Ağustos)
        if isSubjectToJudicialRecess && isDateInJudicialRecess(currentDueDate, calendar: cal) {
            let year = cal.component(.year, from: currentDueDate)
            if let sept7 = makeDate(year: year, month: 9, day: 7, calendar: cal) {
                currentDueDate = sept7
                extendedByRecess = true
                recessExplanation = "Süre sonu Adli Tatile (20 Temmuz - 31 Ağustos) denk geldiğinden HMK m. 104 uyarınca 7 Eylül mesai bitimine uzatılmıştır. "
            }
        }

        // 2. Weekend and Public Holiday Rollover (HMK m. 93)
        let beforeHolidayRoll = currentDueDate
        currentDueDate = rollOverIfWeekendOrHoliday(currentDueDate, calendar: cal)
        let rolledOver = (cal.startOfDay(for: beforeHolidayRoll) != cal.startOfDay(for: currentDueDate))

        var rollExplanation = ""
        if rolledOver {
            rollExplanation = "Son gün hafta sonuna veya resmi tatile denk geldiğinden ilk iş günü mesai bitimine devretmiştir. "
        }

        let fullExplanation = (recessExplanation + rollExplanation).trimmingCharacters(in: .whitespacesAndNewlines)
        let finalExplanation = fullExplanation.isEmpty ? "Normal yasal süresinde tamamlanmaktadır." : fullExplanation

        return DeadlineCalculationResult(
            originalDueDate: nominalDueDate,
            finalDueDate: currentDueDate,
            isExtendedByJudicialRecess: extendedByRecess,
            isRolledOverWeekendOrHoliday: rolledOver,
            explanation: finalExplanation
        )
    }

    /// Checks if a given date falls strictly within the Turkish Judicial Recess (20 July - 31 August).
    public func isDateInJudicialRecess(_ date: Date, calendar: Calendar) -> Bool {
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)

        if month == 7 && day >= 20 {
            return true
        }
        if month == 8 {
            return true
        }
        return false
    }

    /// Advances the date to the next working day if it falls on Saturday, Sunday, or a Turkish public holiday.
    public func rollOverIfWeekendOrHoliday(_ date: Date, calendar: Calendar) -> Date {
        var testDate = calendar.startOfDay(for: date)

        while isWeekend(testDate, calendar: calendar) || isTurkishFixedPublicHoliday(testDate, calendar: calendar) {
            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: testDate) else {
                break
            }
            testDate = nextDay
        }

        return testDate
    }

    /// Determines if a date falls on Saturday (7) or Sunday (1).
    public func isWeekend(_ date: Date, calendar: Calendar) -> Bool {
        let weekday = calendar.component(.weekday, from: date)
        // 1 = Sunday, 7 = Saturday in Gregorian calendar
        return weekday == 1 || weekday == 7
    }

    /// Fixed Turkish national holidays (Day, Month).
    public func isTurkishFixedPublicHoliday(_ date: Date, calendar: Calendar) -> Bool {
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)

        switch (month, day) {
        case (1, 1):   return true // Yılbaşı
        case (4, 23):  return true // 23 Nisan Ulusal Egemenlik ve Çocuk Bayramı
        case (5, 1):   return true // 1 Mayıs Emek ve Dayanışma Günü
        case (5, 19):  return true // 19 Mayıs Gençlik ve Spor Bayramı
        case (7, 15):  return true // 15 Temmuz Demokrasi ve Milli Birlik Günü
        case (8, 30):  return true // 30 Ağustos Zafer Bayramı
        case (10, 29): return true // 29 Ekim Cumhuriyet Bayramı
        default:       return false
        }
    }

    private func makeDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date? {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 17 // Standard court business close (17:00)
        components.minute = 0
        return calendar.date(from: components)
    }
}
