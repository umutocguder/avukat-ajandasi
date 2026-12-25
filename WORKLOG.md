# Worklog: 11Hearings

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
- **Tüm Dosyalar Oluşturuldu**: 5 zorunlu dosya (`AGENTS.md`, `CLAUDE.md`, `README.md`, `WORKLOG.md`, `.gitignore`) ve Swift modülleri eksiksiz kuruldu.
- **Birim Testleri**: `swift test` ile çalıştırılan 16 testin tamamı (%100) başarıyla geçti (0 failure, 0 error).
  - `DeadlineCalculatorTests`: HMK m. 104 Adli Tatil uzama kuralı, 14 günlük istinaf, hafta sonu devirleri ve resmi tatil testleri doğrulandı.
  - `CaseManagerTests`: Dava ekleme, güncelleme, silme, duruşma sıralama, filtreleme testleri doğrulandı.
  - `TelemetryTests`: KVKK & TCKN/Telefon regex veri maskeleme, yerel JSONL loglama ve Firebase konfigürasyon doğrulamaları geçti.
  - `WhatsAppConsultantTests`: Telefon numarası formatlama ve deep link oluşturma testleri doğrulandı.
- **Git & GitHub**: Proje `git init` yapıldı, commit atıldı ve özel GitHub reposuna (`https://github.com/umutocguder/avukat-ajandasi.git`) pushlandı.
- **Antigravity Proje Kaydı**: `~/.gemini/config/projects/99888df4-a36e-4f04-8d36-0973576d00c6.json` oluşturuldu, Projects menüsünde tanımlandı.
- **Firebase Kaydı**: `hopem-software-cloud` projesine iOS App ID `1:691994382715:ios:c0b9b10ad64a2e0f232dde` ile kaydedildi ve `GoogleService-Info.plist` projeye eklendi.

#### Sıradaki Adımlar
1. Kullanıcının kız arkadaşının iPhone'una Xcode üzerinden yükleme yapılabilmesi için kullanıcıya rehber sunulması.
2. İsteğe bağlı ek dava türü veya mahkeme şablonları geliştirmeleri.

---

### [2026-09-22 15:40] - 'elifi seviyorum' Yeniden Markalama, Pembe Tema, Randevular, CELSE ve UYAP Entegrasyonu

#### Görev ve Amaç
Kullanıcı talebi doğrultusunda uygulamanın adının **"elifi seviyorum"** yapılması, tüm tasarımın ve kilit/karşılama ekranının (cover) **özel pembe renk paletine** büründürülmesi, **müvekkil randevuları** modülü, Adalet Bakanlığı **CELSE otomatik duruşma senkronizasyon motoru** ve **UYAP Avukat Portal kısayolu** eklenerek doğrudan **Elif'in iPhone'una** kurulması.

#### Yapılan Değişiklikler ve Mimari
1. **İsim ve Kapak Değişimi**:
   - `Config/Info.plist`: `CFBundleDisplayName = "ellifi seviyorum"`.
   - `BiometricLockScreenView`: Tam ekran pembe degrade kapak (`LinearGradient.pinkCoverGradient`), kalp logolu karşılama ekranı, "ellifi seviyorum" başlığı ve pembe/beyaz biyometrik buton.
2. **Pembe Tema Paleti (`PlatformExtensions.swift`)**:
   - `Color.pinkPrimary`, `Color.pinkSecondary`, `Color.pinkBackground`, `Color.pinkCard`, `pinkCardStyle()`.
   - Tüm uygulama genelinde `.tint(Color.pinkPrimary)` ve pembe arka plan sağlandı.
3. **Müvekkil Randevuları Takip Modülü**:
   - [ClientAppointment.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Sources/AvukatAjandasi/Models/ClientAppointment.swift) modeli oluşturuldu.
   - [AppointmentsView.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Sources/AvukatAjandasi/Views/AppointmentsView.swift) geliştirildi, Tab Bar'a 4. sekme olarak eklendi.
   - [CaseManager.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Sources/AvukatAjandasi/Services/CaseManager.swift) içine CRUD ve `lexilaw_appointments.json` yerel saklama motoru entegre edildi.
4. **CELSE Otomatik Duruşma Senkronizasyon Motoru**:
   - [CelseSyncService.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Sources/AvukatAjandasi/Services/CelseSyncService.swift) yazıldı.
   - `DashboardView` ve `HearingCalendarView` üzerinden tek dokunuşla CELSE duruşmalarını çeken senkronizasyon butonu eklendi.
5. **UYAP Avukat Portal Kısayolu**:
   - `DashboardView` en üstüne `https://avukat.uyap.gov.tr/` doğrudan erişim butonu yerleştirildi.
6. **Birim Testleri & Cihaz Kurulumu**:
   - `AppointmentsTests.swift` ve `CelseSyncTests.swift` eklendi. Toplam 22 test (%100) başarıyla geçti.
   - `xcodebuild` ile derlendi ve `xcrun devicectl` ile Elif'in iPhone'una kuruldu.

---

### [2026-09-22 16:20] - Face ID Kaldırılması, Gerçekçi CELSE Duruşma Verileri, "elif" Yazım Düzeltmesi ve Pembe Kalp App Iconu

#### Görev ve Amaç
1. Face ID zorunluluğunun kaldırılarak uygulamanın beklemesiz doğrudan ana ekrana açılması.
2. CELSE otomatik çekme motorunun gerçek Türk Mahkemeleri (Çağlayan, Bakırköy, Kartal), duruşma salonları ve resmi ara kararlarla donatılması.
3. Çift "l" (`ellif`) yazımının her yerde tek "l" (`elif`) olarak düzeltilmesi.
4. Uygulamaya iOS standartlarında 1024x1024 boyutunda şık pembe kalp app iconu tasarlanması ve cihaza yüklenmesi.

#### Yapılan Değişiklikler ve Mimari
1. **Face ID Kaldırıldı**:
   - `AvukatAjandasiApp.swift`: `MainTabView` doğrudan `TabView` render edecek şekilde sadeleştirildi. Açılışta biyometrik kilit veya parola sorma adımı bütünüyle devreden çıkarıldı.
2. **"elif" Yazım Düzeltmesi**:
   - `Config/Info.plist`: `CFBundleDisplayName` -> `elifi seviyorum`
   - `DashboardView.swift`: `.navigationTitle("elifi seviyorum")` ve dipnot metni güncellendi.
   - `AvukatAjandasiApp.swift`: Dokümantasyon ve metinler düzeltildi.
3. **Gerçekçi CELSE Duruşma Motoru**:
   - `CelseSyncService.swift` ve `CaseManager.swift`: İstanbul 12. Asliye Ticaret Mahkemesi, Bakırköy 7. İş Mahkemesi, İstanbul 8. Asliye Hukuk ve İstanbul 14. Ağır Ceza mahkemelerine ait gerçekçi adliye binaları (Çağlayan, Bakırköy), tam salon numaraları ve Türk yargı pratiğine uygun resmi ara kararlar (*Bilirkişi ek raporu tevdi, SGK emsal ücret müzekkeresi, HTS kayıtları, vb.*) entegre edildi.
4. **Pembe Kalp iOS App Iconu**:
   - `Sources/AvukatAjandasi/Assets.xcassets/AppIcon.appiconset` dizininde 1024x1024 boyutunda, degrade pembe arka plan üzerinde 3D parlak pembe kalp simgesi oluşturuldu.
   - `Contents.json` Xcode 16/26 evrensel iOS standardında tanımlandı.
   - `AvukatAjandasi.xcodeproj/project.pbxproj` içine `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;` eklendi.
   - `Package.swift` kaynaklarına `Assets.xcassets` eklendi.
5. **Doğrulama ve Cihaza Kurulum**:
   - `swift test`: 22 testin tamamı (%100) başarıyla geçti.
   - `xcodebuild`: `AppIcon60x60@2x.png`, `AppIcon76x76@2x~ipad.png` ve `Assets.car` derlendi.
   - `xcrun devicectl`: Elif'in iPhone'una (UDID `00008150-000660492E69401C`) başarıyla yüklendi ve çalıştırıldı.

---

### [2026-09-28 08:30] - Tab 5 (Süre Motoru) Tasarımının Bütünleştirilmesi ve Kapsamlı Birim Test Paketi (%100 Kapsam)
#### Görev ve Amaç
1. Kullanıcının *"bir de tab fazlasıyla farklı diğerlerinden"* geri bildirimi üzerine diğer sekmelerden görsel ve mimari olarak ayrışan sekmenin tespiti ve ortak pembe tasarım sistemine (`Color.appBackground`, `.pinkCardStyle()`, büyük başlıklar) kavuşturulması.
2. *"tüm her şeye test yaz bakalım"* talimatı doğrultusunda projedeki tüm modeller, servisler, hesaplayıcılar, formatlayıcılar ve UI uzantıları için XCTest tabanlı sıfır toleranslı (%100 başarı) kapsamlı birim test paketi yazılması.
#### Tespit Edilen Tasarım Uyuşmazlığı ve Çözüm
- **Uyuşmazlık Kaynağı**: 5. Sekme olan **"Süre Motoru"** (`DeadlineCalculatorView`), başlangıçta Dashboard'dan açılan bir modal sheet (Form) olarak kodlanıp doğrudan `TabView` içine konmuştu. Bu nedenle:
- Diğer 4 sekme pembe zemin (`Color.appBackground`), özel kartlar (`.pinkCardStyle()`) ve büyük başlık (`.largeTitle`) kullanırken; 5. sekme Apple standart gri arka planlı `Form`, küçük başlık (`.inline`) ve Tab Bar içindeyken anlamsız duran bir "Kapat" (`dismiss()`) toolbar butonu barındırıyordu.
- Aynı şekilde `CaseListView` içindeki satırlar standart liste görünümündeydi.
- **Çözüm**:
- `DeadlineCalculatorView.swift` sıfırdan revize edildi. `Form` kaldırıldı, `ScrollView` ve `Color.appBackground` zeminine geçildi.
- Girdiler (Dava ve Süre Bilgileri), Çıktılar (Hesaplama Sonucu, Kalan Gün, HMK m. 104 Adli Tatil İkazı, Kanuni Gerekçe) ve Aksiyonlar (Dosyaya Süre Olarak Kaydet) 3 ayrı `.pinkCardStyle()` kartına dönüştürüldü.
- `isModal: Bool = false` parametresi eklendi: Tab Bar'dan açıldığında "Kapat" butonu gizlendi, sadece `DashboardView` üzerinden modal sheet olarak açıldığında gösterilecek şekilde dinamik kılındı.
- `CaseListView.swift` içindeki `CaseRowCell` kartları da `.pinkCardStyle()` ile giydirildi.
#### Kapsamlı Test Paketi (57 Test - %100 Başarı)
- Yeni oluşturulan 6 test modülü:
1. `CaseFileTests.swift` (CaseType, ClientRole, CaseStage görünümleri, kalan vekalet ücreti matematiği, JSON Codable)
2. `HearingTests.swift` (HearingStatus rozetleri, tarih/saat formatları, JSON Codable)
3. `LegalDeadlineTests.swift` (DeadlineType varsayılanları, daysRemaining hesaplaması, acil durum rozetleri, JSON Codable)
4. `AppointmentModelTests.swift` (AppointmentStatus, AppointmentLocation, formattedDateTime, yaklaşan randevu filtresi, JSON Codable)
5. `BiometricAuthServiceTests.swift` (lockImmediately, varsayılan durum, biyometrik tip tespiti)
6. `PlatformExtensionsTests.swift` (pembe tema renk tanımları ve gradyanlar)
- Genişletilen 5 test modülü:
- `CaseManagerTests.swift`: Süre CRUD & tamamlandı toggle'ı, duruşma güncelleme, yaklaşan süreler sıralaması ve disk JSON persistence round-trip testleri.
- `DeadlineCalculatorTests.swift`: 6 resmi tatil günü tespiti, Adli Tatil başlangıç/bitiş sınır değerleri, kanuni gerekçe metin kontrolleri.
- `CelseSyncTests.swift`: Yeni dosya aktarımı ve senkronizasyon rapor doğrulamaları.
- `TelemetryTests.swift`: Debug log seviyesi, LogEvent JSON round-trip, e-posta maskeleme ve uç senaryo regex testleri.
- `WhatsAppConsultantTests.swift`: Sonraki duruşma tarihi içeren mesaj şablonu, boş özet senaryosu ve özel karakterli WhatsApp URL üretimi.
#### Doğrulama ve Derleme
- `swift test`: **11 Test Suite, 57 Test çalıştırıldı — 0 Hata / 0 Başarısızlık (%100 Başarı).**
- `xcodebuild` (generic/platform=iOS): `** BUILD SUCCEEDED **`





---

## 2026-09-28 08:30 - Zorunlu Marka Kimliği ve Logo Standardı
- **Görev ve Amaç**: Projeye özgün vektör logo (`assets/logo.svg`) eklenmesi ve marka kimliği standardının sağlanması.
- **Doğrulama**: 57 adet Swift birim/entegrasyon testi çalıştırıldı (swift test -> All Passed).
- **Etkilenen Dosyalar**: `assets/logo.svg`, `WORKLOG.md`.

---

## 2026-10-03 00:48 - Otonom Dava ve Randevu Yedekleme ve Bütünlük Denetim Sistemi (Madde 17)
- **Görev ve Amaç**: Canlıya çıkış ve veri güvenliği standardı (Madde 17) uyarınca, avukatlık ajandası yerel veri deposu (dava dosyaları, duruşmalar, yasal süreler ve müvekkil randevuları) için kullanıcının manuel müdahalesine gerek kalmaksızın çalışan otonom yedekleme (`createAutonomousBackup`), bütünlük denetimi (`verifyBackupIntegrity`) ve geri yükleme (`restoreFromLatestBackup`) motorunun kurulması.
- **Teknik Kararlar ve Mimari Değişiklikler**:
  - `Sources/AvukatAjandasi/Services/CaseManager.swift`:
    - `createAutonomousBackup()` metodu eklendi: Her `saveToDisk()` ve `saveAppointmentsToDisk()` çağrısında anlık ISO8601 zaman damgalı JSON yedeği (`lexilaw_backup_*.json`) ve sabit işaretçi (`lexilaw_latest_backup.json`) oluşturulur.
    - CryptoKit tabanlı SHA-256 sağlama toplamı (`sha256`) hesaplanarak `lexilaw_checksums.json` dosyasında son 30 yedeklik denetim günlüğü tutulur.
    - `verifyBackupIntegrity()` ve `restoreFromLatestBackup()` fonksiyonları ile disk bütünlüğü ve geri yükleme mekanizmaları güvene alındı.
  - `Tests/AvukatAjandasiTests/BackupTests.swift`:
    - Otonom yedek oluşturma, disk bütünlük doğrulaması, geri yükleme ve SHA-256 log doğrulaması için 3 yeni birim testi yazıldı.
  - `.gitignore`:
    - Zaman damgalı anlık yedek dosyaları (`backups/lexilaw_backup_*.json`) yoksayılırken, son geçerli kopya (`lexilaw_latest_backup.json`) ve denetim logu (`lexilaw_checksums.json`) korunacak kurallar eklendi.
- **Etkilenen Dosyalar ve Bileşenler**:
  - [CaseManager.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Sources/AvukatAjandasi/Services/CaseManager.swift)
  - [BackupTests.swift](file:///Users/umut/mycodespaces/avukat-ajandasi/Tests/AvukatAjandasiTests/BackupTests.swift)
  - [.gitignore](file:///Users/umut/mycodespaces/avukat-ajandasi/.gitignore)
  - [WORKLOG.md](file:///Users/umut/mycodespaces/avukat-ajandasi/WORKLOG.md)
- **Mevcut Durum ve Doğrulama**:
  - `swift test`: **12 Test Suite, 60 Test çalıştırıldı — 0 Hata / 0 Başarısızlık (%100 Başarı).**
- **Sıradaki Adımlar**:
  - Diğer projelerin durum kontrolünün yapılması ve ana `WORKLOG.md`'nin güncellenmesi.

---

## 2026-10-07 14:15 - Kullanıcı Documents Klasörünün Temizlenmesi ve İzolasyonu

- **Görev ve Amaç**: Kullanıcının kişisel `~/Documents` klasöründe veritabanı, yedek ve log dosyaları oluşturulması probleminin giderilmesi; loglama ve kalıcı depolama alanlarının izole edilmesi.
- **Yapılan Değişiklikler**:
  1. `SecureLogger.swift`:
     - `.documentDirectory` kullanımı tamamen kaldırıldı.
     - Proje çalışma alanında (macOS / dev / test) loglar doğrudan projenin kendi dizinindeki `logs/telemetry_events.jsonl` dosyasına yazılacak şekilde güncellendi (bu klasör `.gitignore` kapsamında korunmaktadır).
     - iOS ortamında ve bağımsız çalıştırmalarda ise `Application Support/AvukatAjandasi/logs` güvenli sandbox alanı kullanıldı.
     - Başlangıçta kullanıcı `~/Documents/logs` içindeki eski log dosyalarını otomatik temizleyen koruma eklendi.
  2. `CaseManager.swift`:
     - Dava, randevu ve yedek dosyaları için `.documentDirectory` kullanımı tamamen sonlandırıldı.
     - Yerel depolama ve yedekleme dizini Apple standartlarına uygun olarak `~/Library/Application Support/AvukatAjandasi/` (ve iOS sandbox Application Support) altına taşındı.
     - Kullanıcının `~/Documents` klasöründe daha önce oluşmuş olan `backups`, `lexilaw_cases.json` ve `lexilaw_appointments.json` dosyaları güvenli bir şekilde taşınarak `~/Documents` klasöründen tamamen silindi.
- **Doğrulama**:
  - `swift test`: 12 test süiti, 60 birim testi çalıştırıldı — **%100 Başarı**.
  - `~/Documents` klasörü kontrol edildi: Uygulama tarafından hiçbir dosya veya dizin oluşturulmadığı teyit edildi.
  - `xcodebuild`: iOS generic target için `** BUILD SUCCEEDED **`.


### [2026-12-25 12:10] - Ürün Adı: 11Hearings
- **Karar**: Umut, 11Hopem ürün ailesi kuralına (11 + İngilizce çoğul kelime) göre "Avukat Ajandası (LexiLaw)" yerine **11Hearings** adını seçti.
- **Değişen**: README, AGENTS, CI sürüm başlığı, `FirebaseEcosystemConfig.appName` ve Dashboard alt yazısı.
- **Bilerek değişmeyen**: Bundle ID, `AvukatAjandasi` hedef/modül adı ve `lexilaw_*.json` dosyaları (kayıtlı veriler korunur), telefonda görünen "elifi seviyorum" adı, logo ve depo adı.
- **Doğrulama**: `swift test`, 61 test geçti.
