# Worklog: Avukat Ajandası (LexiLaw)

Tüm geliştirme geçmişi, mimari kararlar ve test adımları bu dokümanda "AI Handoff Ready" formatında tutulmaktadır.

---

### [2026-09-22 15:15] - Proje Başlangıcı ve Çekirdek iOS Mimarisi Kurulumu

#### Görev ve Amaç
Kullanıcının avukat olan kız arkadaşı için; günlük dava takibi, duruşma ajandası, yasal süre hesaplayıcı (HMK m. 104 Adli Tatil uzama kuralı), Face ID biyometrik gizlilik kalkanı ve müvekkil WhatsApp bilgilendirme sistemi içeren native iOS (SwiftUI) mobil uygulama projesinin sıfırdan hayata geçirilmesi.

#### Teknik Kararlar ve Mimari
1. **SwiftUI + Service Pattern**:
   - Model-View-ViewModel (MVVM) ve servis odaklı yapı seçildi.
   - Tüm kodlama, modelleme ve yorumlar %100 İngilizce tutuldu; kullanıcı arayüzü ise avukatlar için temiz Türkçe hukuk diliyle tasarlandı.
2. **%100 Yerel Veri Güvenliği (Local Data Custody)**:
   - Avukatlık Kanunu m. 36 (Sır Saklama Yükümlülüğü) ve KVKK uyarınca hassas müvekkil/dava verileri cihazın kendi yerel diskinde tutulacak şekilde yapılandırıldı.
3. **HMK m. 104 Adli Tatil Algoritması**:
   - 20 Temmuz - 31 Ağustos tarihleri arasındaki adli tatil dönemine rastlayan sürelerin otomatik olarak 7 Eylül mesai bitimine uzatılmasını sağlayan matematiksel ve takvimsel kural seti `DeadlineCalculator` içine gömüldü.
4. **Çift Katmanlı Telemetri (`SecureLogger`)**:
   - Sistem kuralları (Madde 7) uyarınca yerel JSON Lines loglama ve hassas verilerden arındırılmış `hopem-software-cloud` Firebase Cloud Logging köprüsü eklendi.
5. **Created by 11hopem İmzası**:
   - Tüm dosyalara Madde 9 standardında telif başlığı eklendi.

#### Etkilenen Dosyalar ve Bileşenler
- [AGENTS.md](file:///Users/umut/mycodespaces/avukat-ajandasi/AGENTS.md): Mimari kurallar ve standartlar.
- [CLAUDE.md](file:///Users/umut/mycodespaces/avukat-ajandasi/CLAUDE.md): Claude Code yönlendiricisi.
- [README.md](file:///Users/umut/mycodespaces/avukat-ajandasi/README.md): Tanıtım ve kullanım kılavuzu.
- [WORKLOG.md](file:///Users/umut/mycodespaces/avukat-ajandasi/WORKLOG.md): Proje iş günlüğü.
- [.gitignore](file:///Users/umut/mycodespaces/avukat-ajandasi/.gitignore): Sürüm kontrolü temizleme kuralları.
- [Package.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Package.swift): SPM paket ve hedef tanımları.
- `Sources/AvukatAjandasi/Models/`: `CaseFile.swift`, `Hearing.swift`, `LegalDeadline.swift`.
- `Sources/AvukatAjandasi/Services/`: `CaseManager.swift`, `DeadlineCalculator.swift`, `BiometricAuthService.swift`, `WhatsAppConsultant.swift`.
- `Sources/AvukatAjandasi/Telemetry/`: `FirebaseEcosystemConfig.swift`, `SecureLogger.swift`.
- `Sources/AvukatAjandasi/Views/`: `DashboardView.swift`, `CaseListView.swift`, `CaseDetailView.swift`, `HearingCalendarView.swift`, `DeadlineCalculatorView.swift`.
- `Tests/AvukatAjandasiTests/`: Kapsamlı birim testleri.

#### Mevcut Durum ve Doğrulama
- 5 zorunlu dosya oluşturuldu.
- Kaynak kodları ve test suite yazılıyor.

#### Sıradaki Adımlar
1. SPM `Package.swift` ve Swift kaynak kodlarının tamamlanması.
2. `swift test` ile %100 birim testlerinin koşturulması ve doğrulanması.
3. Git reposunun ilklendirilmesi, commit atılması ve GitHub'a private repo olarak pushlanması.
4. `~/.gemini/config/projects/` altına projenin kaydedilmesi.
5. Firebase projesine iOS Bundle ID kaydı.
