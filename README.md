# Avukat Ajandası (LexiLaw) ⚖️📱

> **Created by 11hopem (11 Hopem Software Ltd. Şti.)**  
> *Avukatlar için tasarlanmış, HMK/CMK yasal süre hesaplayıcılı, Face ID korumalı yerel iOS mobil uygulaması.*

---

## 🎯 Projenin Amacı

**Avukat Ajandası**, Türk yargı pratiğinde aktif olarak duruşmalara giren, dava takip eden ve müvekkil yöneten avukatların iş akışını cebinden güvenle yönetmesi için geliştirilmiştir.

### ✨ Öne Çıkan Temel Özellikler

1. **Dava ve Dosya Yönetimi (`CaseFile`)**:
   - Mahkeme adı, esas ve karar numarası, dava türü (Hukuk, Ceza, İş, İcra, Aile, Ticaret).
   - Müvekkil ve karşı taraf bilgileri, vekalet ücreti ve masraf bakiyesi takibi.
   - Dava aşaması izleme (Dilekçeler Teatisi, Ön İnceleme, Tahkikat, Bilirkişi, Karar, İstinaf, Yargıtay).

2. **Duruşma Ajandası (`HearingCalendar`)**:
   - Duruşma saati, salon ve kat bilgisi, celse notları, mazeret bildirimleri ve ara kararlar.
   - Yaklaşan duruşmalar için geri sayım ve günlük duruşma özeti.

3. **Yasal Süre Hesaplama Motoru (`DeadlineCalculator`)**:
   - **Adli Tatil Kuralı (HMK m. 104)**: Sürelerin bitimi Adli Tatile (20 Temmuz – 31 Ağustos) denk gelirse otomatik olarak **7 Eylül mesai bitimine** uzatılır.
   - HMK 2 haftalık istinaf/temyiz, 7 günlük itiraz, bilirkişi raporuna 2 haftalık beyan süreleri.
   - Hafta sonu ve resmi tatil devir kontrolleri.

4. **Avukatlık Sırrı ve Biyometrik Kalkan (`BiometricAuthService`)**:
   - Avukatlık Kanunu m. 36 (Sır Saklama Yükümlülüğü) ve KVKK gereği Face ID / Touch ID kilit katmanı.
   - Telefon başkasının eline geçtiğinde veya uygulama arka plana alındığında ekranı koruyan gizlilik kalkanı.
   - **%100 Local Data Custody**: Müvekkil verileri kesinlikle cihaz dışına çıkarılmaz.

5. **Müvekkile Tek Dokunuşla WhatsApp Bilgilendirmesi (`WhatsAppConsultant`)**:
   - Duruşma sonrasında tek dokunuşla müvekkilin telefonuna resmi, anlaşılır ve şık bir duruşma özeti WhatsApp mesajı gönderir.

---

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler
- macOS 14.0+ (Sonoma veya Sequoia)
- Xcode 15.0+ veya 16.0+
- iOS 17.0+ (Hedef cihaz)
- Swift 6.0+

### Testleri Çalıştırma
```bash
cd /Users/umut/mycodespaces/avukat-ajandasi
swift test
```

### Xcode ile Açma ve iPhone'a Yükleme
1. Projeyi Xcode ile açın:
   ```bash
   open Package.swift
   ```
2. Hedef cihaz olarak bağlı iPhone'unuzu seçin.
3. `Signing & Capabilities` sekmesinde Apple ID / Developer ekibinizi seçin.
4. **Run** (⌘R) butonuna basarak uygulamayı iPhone'a kurun.

---

## 🛡️ Yasal ve Gizlilik Bildirimi
- **Mülkiyet**: Bu proje 11 Hopem Software Ltd. Şti. mülkiyetindedir.
- **Sır Saklama**: Tüm dava, müvekkil ve duruşma kayıtları şifrelenmiş olarak cihazın yerel depolama alanında saklanır.
