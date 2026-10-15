# Avukat Ajandası (LexiLaw) — Development & Architectural Guidelines

Bu doküman, **Avukat Ajandası (LexiLaw)** iOS native mobil uygulama projesinin mimari standartlarını, kodlama kurallarını ve geliştirme süreçlerini belirler.

---

## 1. Proje Kimliği ve Amacı
- **Proje Adı**: Avukat Ajandası (LexiLaw)
- **Hedef Platform**: iOS 17.0+ (iPhone Native) & macOS 14.0+ (Designed for iPad / Mac Catalyst ready)
- **Geliştirici**: Umut Öçgüder <umutocgdr@gmail.com> / 11Hopem
- **Bundle ID**: `com.11hopem.avukatajandasi`
- **Amaç**: Türk Hukuku pratiğinde çalışan avukatlar için dava dosyası yönetimi, duruşma ajandası, yasal süre hesaplama motoru (HMK m. 104 Adli Tatil uzama kuralı dahil), Face ID ile korunan Avukatlık Sırrı kalkanı ve tek dokunuşla müvekkil WhatsApp duruşma bilgilendirme sistemi.

---

## 2. Mimari ve Teknoloji Yığını
- **Arayüz**: SwiftUI (iOS 17+)
- **Tasarım Deseni**: MVVM (Model-View-ViewModel) + Service-Oriented Architecture
- **Veri Güvenliği & Saklama**: %100 Local Data Custody (Cihaz üzerinde yerel kalıcı saklama). Avukatlık Kanunu m. 36 gereğince hiçbir müvekkil veya dava verisi harici sunuculara aktarılmaz.
- **Biyometrik Güvenlik**: `LocalAuthentication` framework (Face ID / Touch ID) + App Switcher Privacy Blur.
- **Yasal Süre Motoru**: HMK (Hukuk Muhakemeleri Kanunu), CMK (Ceza Muhakemesi Kanunu) ve İİK (İcra ve İflas Kanunu) süre algoritmaları, resmi tatil / hafta sonu devirleri ve Adli Tatil (20 Temmuz – 31 Ağustos -> 7 Eylül mesai bitimi) kuralı.
- **Telemetri & Hata Takibi**: Çift katmanlı (Dual-tier) güvenli telemetri (`SecureLogger`). Yerel JSON Lines loglama + hassas veriden arındırılmış non-blocking Firebase Logging (`hopem-software-cloud` / `umutocgdr@gmail.com`).

---

## 3. Kodlama ve Dil Standartları (Rule 3 & Rule 9)
1. **%100 İngilizce Kod Katmanı**:
   - Değişken isimleri, sınıflar, protokoller, enumlar, fonksiyonlar ve kod içi dokümantasyon (docstrings) HER ZAMAN İngilizce yazılır.
   - Arayüz metinleri (UI strings) temiz ve resmi Türkçe hukuk terminolojisine uygun yazılır.
2. **11hopem İmzası**:
   - Her Swift dosyasının başında zorunlu telif hakkı başlığı yer alır:
     ```swift
     /**
      * Created by 11Hopem
      * Copyright (c) 2026 11hopem. All rights reserved.
      * Licensed under 11Hopem Proprietary License.
      */
     ```
3. **Sıfır Test Edilmemiş Kod (Rule 8)**:
   - Tüm modeller, hesaplayıcılar ve servisler için XCTest tabanlı kapsamlı birim testleri zorunludur.

---

## 4. Dizin Yapısı
```
avukat-ajandasi/
├── AGENTS.md
├── CLAUDE.md
├── WORKLOG.md
├── README.md
├── .gitignore
├── Package.swift
├── Sources/
│   └── AvukatAjandasi/
│       ├── App/
│       │   └── AvukatAjandasiApp.swift
│       ├── Models/
│       │   ├── CaseFile.swift
│       │   ├── Hearing.swift
│       │   └── LegalDeadline.swift
│       ├── Services/
│       │   ├── CaseManager.swift
│       │   ├── DeadlineCalculator.swift
│       │   ├── BiometricAuthService.swift
│       │   └── WhatsAppConsultant.swift
│       ├── Telemetry/
│       │   ├── FirebaseEcosystemConfig.swift
│       │   └── SecureLogger.swift
│       └── Views/
│           ├── DashboardView.swift
│           ├── CaseListView.swift
│           ├── CaseDetailView.swift
│           ├── HearingCalendarView.swift
│           └── DeadlineCalculatorView.swift
└── Tests/
    └── AvukatAjandasiTests/
        ├── CaseManagerTests.swift
        ├── DeadlineCalculatorTests.swift
        ├── WhatsAppConsultantTests.swift
        └── TelemetryTests.swift
```

---

## 5. Test ve Derleme Komutları
- **Testleri Çalıştırma**: `swift test`
- **Xcode ile Açma**: `open Package.swift` veya `open AvukatAjandasi.xcodeproj`

---

## Git Branch Model — `master` = production, `dev` = UAT  (MANDATORY)

Set by Umut on 2026-10-15. **This overrides any earlier branch or tagging
instruction in this file**, including "auto-bump and tag on every push".

| Branch | Meaning | Rule |
|---|---|---|
| `master` | **Production** — what is live / shipped right now | Never commit directly. Only released code is merged in. |
| `dev` | **UAT** — where development happens; always ahead of or equal to `master` | All work lands here. |

The branch name `main` is not used.

**The agent manages branch switching, commits, merges and tags itself — it does
not ask Umut which branch to work on.**

1. A code change is requested → if on `master`, **switch to `dev` immediately**.
   The change and the commit go to `dev`.
2. Builds and packages are produced from `dev`.
3. The moment it goes live — App Store approval, Vercel production, delivery to
   the client — merge `dev` into `master`.
4. Tag on `master`: `v<version>` (e.g. `v1.0`, `v1.1`). **A tag is only ever
   created for a version that actually shipped.** Never tag on every push.
5. Development continues on `dev`. After the merge, `dev` and `master` are equal.

If a merge conflict appears, stop and tell Umut — do not resolve it alone.

Full rule: `/Users/umut/ai-context/kurallar/git-dal-modeli-master-dev.md`
