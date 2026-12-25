<div align="center">

<img src="ViFi/Resources/Assets.xcassets/Logo.imageset/Logo@3x.png" width="96" height="96" alt="ViFi logosu">

# ViFi — Sınav Arşivi

Üniversitelerin geçmiş sınavlarına hızlıca ulaşmanı sağlayan iOS uygulaması.

![Platform](https://img.shields.io/badge/platform-iOS%2017%2B%20%7C%20iPadOS-lightgrey)
![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![UI](https://img.shields.io/badge/UI-SwiftUI-0A84FF)
![Xcode](https://img.shields.io/badge/Xcode-26-147EFB?logo=xcode&logoColor=white)
![Version](https://img.shields.io/badge/s%C3%BCr%C3%BCm-3.0.0-FB910D)

</div>

---

## İçindekiler

- [Hakkında](#hakkında)
- [Özellikler](#özellikler)
- [Ekran Görüntüleri](#ekran-görüntüleri)
- [Mimari](#mimari)
- [Bildirimler](#bildirimler)
- [Soru soru sınavlar (4.2.0)](#soru-soru-sınavlar-420)
- [Klasör Yapısı](#klasör-yapısı)
- [Gereksinimler](#gereksinimler)
- [Kurulum](#kurulum)
- [Örnek Veriyle Çalıştırma](#örnek-veriyle-çalıştırma)
- [Testler ve Kod Kalitesi](#testler-ve-kod-kalitesi)
- [Firebase Güvenlik Kuralları](#firebase-güvenlik-kuralları)
- [Geliştirici Rehberi](#geliştirici-rehberi)
- [Sürüm Notları](#sürüm-notları)
- [Bilinen Durumlar](#bilinen-durumlar)

## Hakkında

**ViFi**, öğrencilerin üniversitelerine ait geçmiş dönem sınavlarını tek bir yerden bulup incelemesi için
geliştirilmiş bir sınav arşividir. Arşiv beş seviyeden oluşur:

```
Üniversite › Fakülte › Bölüm › Ders › Sınav
```

Her sınav ya sayfa sayfa görsellerden (JPG) ya da bir PDF belgesinden oluşur. Arşiv Cloud Firestore'da,
sınav dosyaları ise Firebase Storage'da tutulur. (Kullanıcı profili ve güncelleme politikası Realtime Database'de kalır.)
4.2.0 ile bir sınav, sayfaların yanında **soru soru** da açılabilir (aşağıda *Soru soru sınav*).

## Özellikler

| Özellik | Açıklama |
|---|---|
| **Hiyerarşik gezinme** | Üniversiteden sınava kadar tek bir gezinme yığını; üstteki içerik yolu (breadcrumb) ile herhangi bir üst seviyeye tek dokunuşla dön. |
| **Arama** | Her listede Türkçe karakter ve büyük/küçük harf duyarsız arama (`ı/i`, `ş/s`, `ğ/g`…). |
| **Son görüntülenenler** | Ana sayfada son açılan sınavlar; tek dokunuşla tekrar aç, listeden kaldır ya da tümünü temizle. |
| **Görsel sınav görüntüleyici** | Sayfa kartları, tam ekran sayfalayıcı, 1–5x yakınlaştırma, çift dokunarak yakınlaştır/sıfırla. |
| **Uygulama içi PDF** | PDFKit ile sürekli kaydırma, sayfa göstergesi ve birden fazla dosya arasında geçiş. |
| **Çevrimdışı önbellek** | Açılan sınav dosyaları cihazda saklanır; daha önce açılan sınavlar tekrar indirilmeden açılır. |
| **Karanlık mod** | Tüm ekranlar sistem renkleriyle açık ve koyu temaya uyum sağlar. |
| **Erişilebilirlik** | Dynamic Type, VoiceOver etiketleri ve iPad'de okunabilir satır genişlikleri. |
| **Telefonla giriş** | Uygulamanın tamamı telefon numarasıyla (SMS kodu, yalnızca +90) girişi gerektirir; kod son hane girilince otomatik gönderilir, tekrar gönderme 60 sn bekletilir. |
| **Profil** | Girişten sonra zorunlu "Profilini Tamamla" kapısı: ad, soyad, üniversite, fakülte, bölüm, cinsiyet. Üniversite/fakülte/bölüm uygulamaya gömülü listeden aranıp seçilir, listede yoksa serbest yazılır; telefon numarası doğrulanmış hâliyle salt-okunur gösterilir. Profil `users/<uid>/profile` altında saklanır ve Hesap'tan düzenlenebilir. |
| **Hesap** | Ana sayfadaki kişi simgesinden profilini düzenle, numaranı gör, çıkış yap ya da hesabını kalıcı olarak sil. |
| **Güncelleme kapısı** | Sürüm politikası uzaktan (Realtime Database) yönetilir: yeni bir sürüm için kapatılabilir öneri (bu sürümü atlama seçeneğiyle), minimum sürümün altındakiler için kapatılamayan zorunlu güncelleme ekranı. |
| **Bildirimler** | Zil simgesindeki tek bildirim sayfası: genel duyurular, sana özel bildirimler (sınavın onaylandı / reddedildi, bölümüne yeni sınav eklendi) ve kampanyalar. Okunmamışlar cihazlar arasında senkron; push'a dokunmak (uygulama açık, arka planda ya da kapalıyken) sayfayı açar ve o bildirimi vurgular. Kartlarda tek aksiyon: Sınava Git (arşivin kilit kuralıyla), Premium'a Göz At, Sınav Ekle, Bağlantıyı Aç, Konuma Git (Google / Apple Haritalar). Görselli push ve ikon rozeti. Ayrıntı: [Bildirimler](#bildirimler). |
| **Bildirim ayarları** | Hesap › Bildirim Ayarları: sistem izni durumu ve ayrı **Kampanya ve fırsat bildirimleri** anahtarı. Varsayılan kapalıdır; kapalıyken kampanya ne push ne sayfa olarak gelir. Gece 22:00–09:00 arası kampanya gönderilmez. |
| **Bildirim yönetimi (admin)** | Yönetici hesaplar Hesap › Bildirim Gönder ile duyuru ya da kampanya yollar: kitle (herkes ya da üniversite › fakülte › bölüm + cinsiyet), görsel, aksiyon (sınav / konum / Premium / Sınav Ekle / bağlantı), ileri tarih + geçerlilik süresi, kesin kitle sayısıyla onay, "bana test gönder"; geçmişte durum, sayılar (gönderilen / açılan / dokunulan) ve zamanlanmışı iptal. |
| **Sınav içeriği koruması** | Sınav sayfaları (liste, tam ekran sayfalayıcı, PDF, moderasyon önizlemesi) ekran görüntüsü ve ekran kaydında sayfa yerine "Sınav içeriği korumalıdır" kartı olarak çıkacak şekilde işaretlenir; kayıt ya da yansıtma algılanınca gerekirse içerik örtülür, uygulama değiştiricide uygulama logosu görünür, PDF'te metin seçimi ve kopyalama kapalıdır. En iyi çaba (best-effort) korumadır: iPhone Yansıtma ve başka bir cihazla fotoğraf çekmek engellenemez. |
| **Soru soru sınav (4.2.0)** | Yapılandırılmış bir sınav sayfa görseli yerine sorular tek tek açılır: soru metni (formüller matematik gösterimiyle), şıklar, orijinal sayfadan kırpılmış şekil, her sorunun altında **Cevabı Göster** (cevap + adım adım çözüm, altında "Bu çözüm yapay zekâ ile hazırlanmış ve incelenmiştir." notu). Dynamic Type ve VoiceOver (formüller sesli okunacak düz metinle) desteklenir; sınavın kilit kuralı (coin / Premium) aynen geçerlidir. Sorular da sınav içeriği koruması içinde çizilir. Henüz dönüştürülmemiş sınavlar bugünkü sayfa görünümüyle açılmaya devam eder. Ayrıntı: [Soru soru sınavlar](#soru-soru-sınavlar-420). |
| **Sınav dönüştürme (admin)** | Yönetici hesaplar yapay zekâ dönüştürmesini yönetir (Hesap › Moderasyon): gönderimde iki düğmeli 1. onay ("Onayla · Claude ile ilerle" / "Onayla · Gemini ile ilerle"), hazır taslakları orijinal sayfayla yan yana inceleme (düzenle, tek soruyu yeniden üret, yayınla ya da iptal et), arşivdeki eski bir sınav için "Yeni yapıya geçir", ders/bölüm için toplu kuyruk (önce tahmini maliyet), başarısız işler, bu ayın yapay zekâ harcaması (aylık 50 $ sınır) ve yayındaki bir soruyu doğrudan düzeltme. |
| **Gizlilik** | Reklam yok, reklam kimliği (IDFA) yok, takip izni istenmez. Kampanya bildirimleri yalnızca açık onayınla gönderilir. |

## Ekran Görüntüleri

<!--
Ekran görüntülerini örnek veriyle (-ViFiMockData) alıp docs/screenshots/ altına ekleyin ve aşağıdaki
tabloyu <img src="docs/screenshots/home.png" width="220"> biçimindeki etiketlerle güncelleyin.
Açık ve koyu tema için ayrı görüntüler önerilir.
-->

| Ana Sayfa | Gezinme | Görsel Sınav | PDF |
|:---:|:---:|:---:|:---:|
| _yakında_ | _yakında_ | _yakında_ | _yakında_ |

## Mimari

ViFi; **SwiftUI**, **MVVM** ve **Observation** çatısı üzerine kurulu, Swift 6 katı eşzamanlılık
(strict concurrency) modunda derlenen bir uygulamadır.

```mermaid
flowchart LR
    subgraph UI["Sunum katmanı"]
        V["SwiftUI View"] --> VM["@Observable ViewModel"]
    end
    subgraph DI["AppEnvironment"]
        R["ArchiveRepository"]
        F["RemoteFileLoading"]
        U["AppUpdateChecking"]
        A["AnalyticsTracking"]
        S["RecentExamsStore"]
    end
    V --> F & U & A
    VM --> R & S & A
    R -->|"ham değer"| P["FirestoreArchiveParser"] -->|"ArchiveItem / ExamDocument"| VM
    R -.-> DB[("Cloud Firestore<br/>(vifi)")]
    F -.-> ST[("Firebase Storage<br/>downloadURL")]
    F -.-> C[("Disk önbelleği")]
    U -.-> CFG[("Realtime Database<br/>config/appUpdate/ios")]
```

### Temel kararlar

- **SwiftUI + MVVM + Observation.** Ekran durumları `@Observable` view model'lerde tutulur ve view tarafından
  `@State` ile sahiplenilir. Combine ve `ObservableObject` kullanılmaz; asenkron işler `async/await` ile yürür.
- **Swift 6 ve MainActor varsayılanı.** Proje `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` ile derlenir; görsel
  çözme, dosya ve JSON işlemleri gibi ağır işler `nonisolated` fonksiyonlarla ana iş parçacığının dışında yapılır.
- **Protokol arkasındaki servisler.** Veri katmanı `ArchiveRepository`, `RemoteFileLoading`, `AppUpdateChecking`,
  `AnalyticsTracking`, `AuthServicing` ve `RequestAuthorizing` (yapılandırılmış sınavda `ExamQuestionReading`, `ExamConversionServicing`; bildirim tarafında `InboxReading`, `DeviceRegistering`,
  `NotificationSettingsServicing`, `NotificationAdminServicing`, `NotificationEventReporting`, `LocationPicking`) protokolleri
  üzerinden kullanılır. Böylece Firebase, App Store ve ağ erişimi testlerde ve
  önizlemelerde örnek implementasyonlarla değiştirilebilir.

  | Protokol | Canlı implementasyon | Örnek (DEBUG) implementasyon |
  |---|---|---|
  | `ArchiveRepository` | `FirestoreArchiveRepository` | `MockArchiveRepository` |
  | `RemoteFileLoading` | `RemoteFileLoader` | `RemoteFileLoader` (paket içi örnek dosyalar) |
  | `AppUpdateChecking` | `RemoteAppUpdateChecker` (kaynak: `FirebaseRemoteConfigReader`) | `StubUpdateChecker` |
  | `AppConfigReading` | `FirebaseRemoteConfigReader` | — (test double) |
  | `AnalyticsTracking` | `FirebaseAnalyticsTracker` | `NoOpAnalyticsTracker` |
  | `AuthServicing` | `FirebaseAuthService` | `MockAuthService` (kod: `111111`) |
  | `RequestAuthorizing` | `FirebaseRequestAuthorizer` | — (örnek dosyalar `file://`, yetki gerekmez) |
  | `NotificationServicing` | `SystemNotificationService` | `MockNotificationService` |
  | `InboxReading` | `FirebaseInboxReader` | `StubInboxReader` |
  | `DeviceRegistering` | `FirebaseDeviceRegistrar` | `MockDeviceRegistrar` |
  | `NotificationSettingsServicing` | `FirebaseNotificationSettingsService` | `StubNotificationSettingsService` |
  | `NotificationAdminServicing` | `FirebaseNotificationAdminService` | `MockNotificationAdminService` |
  | `NotificationEventReporting` | `FirebaseNotificationEventReporter` | `MockNotificationEventReporter` |
  | `LocationPicking` | `GoogleLocationPicker` (Google Maps + Places) | `MockLocationPicker` |
  | `ExamQuestionReading` | `FirebaseExamQuestionReader` | `MockExamQuestionReader` (örnek soru JSON'u) |
  | `ExamConversionServicing` | `FirebaseExamConversionService` (callable'lar + Firestore okuma) | `MockExamConversionService` |

- **Giriş zorunlu.** Uygulamanın tamamı telefon numarasıyla (SMS kodu, yalnızca +90) giriş gerektirir. `SessionStore`
  oturum durumunu (`unknown` / `signedOut` / `signedIn`) tutar; `RootView` buna göre `LoginView` ya da arşivi
  gösterir. Hesap ekranı (`AccountView`) çıkış ve kalıcı hesap silme sunar. `AppDelegate`, APNs belirtecini ve
  sessiz bildirimleri Firebase Auth'a iletir (swizzling kapalı); reCAPTCHA dönüşü `onOpenURL` ile iletilir. FCM token'ı
  `DeviceRegistrationStore`'a, bir push'a dokunuş `NotificationRouter`'a verilir (bkz. [Bildirimler](#bildirimler)).
- **App Check.** `live()` Firebase'i yapılandırmadan önce App Check sağlayıcısını kurar: Release'te App Attest
  (desteklenmeyen cihazda DeviceCheck), Debug ve simülatörde debug sağlayıcısı.
- **Yetkili dosya indirme.** Storage dosyaları Firestore'da `storagePath` olarak saklanır; indirme URL'i
  `StorageURL.canonical` ile kurulur. İndirme `downloadURL` içindeki `token=` parametresiyle değil, kullanıcının
  ID belirteci (`Authorization: Firebase …`) ve App Check belirteci (`X-Firebase-AppCheck`) ile yapılır. Önbellek
  anahtarı `token` parametresi çıkarılmış kanonik URL'dir.

- **AppEnvironment ile bağımlılık enjeksiyonu.** Tüm servisler tek bir `AppEnvironment` nesnesinde toplanır ve
  `.environment(_:)` ile view hiyerarşisine verilir. `live()` üretim servislerini, `mock()` örnek veriyi kurar;
  `makeDefault()` başlatma argümanına göre ikisinden birini seçer. Ortam `AppDelegate` tarafından ilk erişimde (`didFinishLaunching` içinde) kurulur; Firebase Auth'un APNs yöneticileri `UIApplication` varken oluşsun diye bu sıra önemlidir.
- **Router.** Gezinme durumu `NavigationStack` yolunu tutan `@Observable Router` nesnesindedir. `Route` enum'u
  (`browse`, `exam`) tüm hedefleri tanımlar; breadcrumb'a dokunmak `popTo(_:)`, son görüntülenen bir sınavı açmak
  ise `openExam(at:kind:)` ile tüm üst seviyeleri yığına yerleştirir, böylece Geri tuşu arşivde yukarı yürür.
- **Arşiv ayrıştırıcıları.** Canlı yolda `FirestoreArchiveParser`, Firestore dokümanı sözlüklerini
  (`DocumentSnapshot.data()`) modellere çevirir; dosya URL'leri `storagePath`→`StorageURL`. Örnek veri modunda
  `ArchiveParser` paket içi ham ağacı çevirir (isim yer tutucularını `uniname`/`fakname`… atlar, dizileri normalize eder).
  İkisi de Firebase'e bağımlı olmayan saf katmanlardır; listeler Türkçe harf sıralaması ile sayı farkındalıklı
  sıralanır (sınavlar en yeniden eskiye).
- **Çevrimdışı önbellek.** `RemoteFileLoader` dosyaları geniş bir `URLCache` ve `Caches/ExamFiles` altındaki disk
  önbelleği ile indirir; görseller ekran boyutuna göre küçültülerek çözülür. Firestore'un `keepSynced`'i
  olmadığından, arşiv listeleri için `ArchivePrefetcher` giriş sonrası (çevrimiçiyken, throttle'lı) tüm arşivi
  Firestore kalıcı önbelleğine ısıtır; böylece ziyaret edilmemiş dallar da çevrimdışı açılır.
- **Durum ve günlük.** Ekran içerikleri `Loadable` (`loading` / `loaded` / `failed`) ile modellenir; hatalar
  `ArchiveError` üzerinden kullanıcıya Türkçe mesajlarla gösterilir. Günlükler `print` yerine OSLog
  (`Logger.archive`, `Logger.files`, `Logger.app`) ile yazılır.

### Veritabanı yapısı

```
Cloud Firestore (isimli `vifi` veritabanı) — arşiv ve bildirimler:
  catalogNodes/<id>  { level: university|faculty|department|course, name, parentId, status: published, childCount, slug }
  exams/<id>         { title, courseId, kind: JPG|PDF, status: published, files: [{ storagePath, order }], <denormalize adlar> }

  notifications/<id>                { kind, title, body, image?, action?, audience, audienceLabel, delivery, status,
                                      scheduledAt?, expiresAt?, source, stats{…}, … }   # admin geçmişi; yalnız Function yazar
  announcements/<id>                { kind, title, body, image?, action?, createdAt, expiresAt? }   # genel duyuru kopyası
  users/<uid>/inbox/<id>            { kind, title, body, image?, action?, createdAt, expiresAt? }   # kişiye teslim kopyası
  users/<uid>/devices/<kurulumId>   { token, platform, appVersion, updatedAt }
  users/<uid>/settings/notifications { marketing, source: prompt|settings, version, updatedAt }     # kampanya onayı
  users/<uid>/settings/inbox        { readAt }                                                      # okunmamış = createdAt > readAt
  notificationThrottle/<üniv>__<fak>__<böl>  { lastSentAt, notificationId }   # yalnız sunucu ("yeni sınav" günlük sınırı)

  # 4.2.0 yapılandırılmış sınavlar (sözleşme: firebase/functions/conversions/schema.js):
  exams/<id>  + { format: structured, questionCount, structuredAt, conversionJobId }          # `files` korunur
  questions/<examId>-<nnn>   { schemaVersion, examId, order, label, text, speech, choices[], figures[{storagePath,width,height}],
                               answer{text,choice?,speech?}, solution[], topics[], difficulty, hasFigure, subjectId, courseId,
                               universityId, facultyId, departmentId, examType, year, updatedAt }   # yayınlanmış, yalnız sunucu yazar
  questionPools/<subjectId>__<examType>__<tr|u-<üniv>|c-<ders>>[__pN]  { ids[], count, updatedAt }  # "Sınava gir" havuzu
  questionPoolIndex/<subjectId>  { subjectId, name, types{<tür>:{tr|u-<üniv>|c-<ders>: n}}, updatedAt } # havuz özeti, +90 okur
  users/<uid>/practice/daily     { day, count, seenToday[], updatedAt }                             # ücretsiz günlük hak, yalnız sunucu
  subscriptionOwners/<platform>-<originalTransactionId>  { uid, platform, originalTransactionId, boundAt }  # bir abonelik = bir hesap
  subjects/<subjectId>       { name, aliases[] }                                                    # ülke geneli ders kimliği
  examConversions/<jobId>    { source, placement, files, kind, status, attempts, model{provider,id}, usage, … }  # yalnız admin okur
    └ questions/<nnn>        taslak soru (+ confidence, needsReview, editedBy/At, regenerationLeaseUntil/Error)
  aiUsage/<YYYY-MM>          { costUsd, inputTokens, outputTokens, runs, oneTime{…}, byProvider{…} }  # aylık harcama, yalnız sunucu
  Storage: questionFigures/<jobId>/<nnn>-<k>[-r<rev>].jpg                                           # şekil kırpıntıları

Realtime Database — profil + güncelleme politikası (Firestore'a taşınmadı):
  users/<uid>/profile/{ name, surname,
                        university, universityId, universityIsCustom,
                        faculty,    facultyId,    facultyIsCustom,
                        department, departmentId, departmentIsCustom,
                        gender, phoneNumber, updatedAt }
  config/appUpdate/ios/{ minimumVersion, latestVersion, storeURL, message }
```

Bir seviye `catalogNodes` içinde `where(parentId == <üst id>, status == published)`, bir dersin sınavları `exams`
içinde `where(courseId == <ders id>, status == published)` ile listelenir; her ikisi de istemcide Türkçe sıralanır.
Kanonik id'ler slug'dır (profil `*Id`'leri ve FCM topic'leriyle aynı üretilir). Eski RTDB arşivi
(`Universitiess/<üniv>/…/<JPG|PDF>/<pushId>/downloadURL`, her düğüm adını `uniname`/`fakname`… yaprağında tutar)
20 Kasım 2026'da silindi. Ayrıntı: [FIRESTORE-MIGRATION.md](FIRESTORE-MIGRATION.md).

Kullanıcı profili `users/<uid>/profile` altında tutulur: `gender` yalnızca `female`/`male`, `phoneNumber` auth
token'ındaki doğrulanmış numarayla aynı olmak zorunda, `updatedAt` her yazımda sunucu zaman damgası. Sahibi (+90)
yalnızca kendi profilini okur/yazar; admin tüm profilleri okur. Giriş sonrası `ProfileStore` profili yükler ve
`RootView` profil tamamlanana kadar arşivi açmaz.

Üniversite/fakülte/bölüm hem **görünen ad** hem **kanonik id** (slug) olarak saklanır. Kanonik id'ler **bildirim
segmentleri** (üniversite › fakülte › bölüm + cinsiyet) için kullanılır: Cloud Function kitleyi `users` düğümünde
`profile/universityId` ile (indeksli) sorgular, fakülte/bölüm/cinsiyeti bellekte süzer. Listeden seçilince id kanonik
olur, serbest yazılınca `*IsCustom=true` ve `Slug` ile best-effort bir id üretilir. `users` düğümü
`profile/universityId`, `facultyId`, `departmentId`, `gender` üzerinde indekslidir.

## Bildirimler

Hedefli bildirim sistemi **sunucu tarafında** çalışır: admin uygulamadaki ekrandan bir Cloud Function'ı çağırır,
Function kaydı yazar ve alıcılara teslim eder. İstemci yalnızca okur, cihazını kaydeder ve izin/onay tercihini yazar.
Backend ve payload platform-bağımsızdır (Android istemci ayrı depoda yazılacak).

> [!IMPORTANT]
> **Backend 30 Ekim 2026'dan beri canlıda** (Firestore/Storage kuralları, Cloud Functions, IAM rolü, Cloud Scheduler işi,
> Apple App Group). Yeni istemci 4.1.0 ile yayına çıkıyor; yayın sırası ve önkoşulları için bkz.
> [Yayın önkoşulları](#yayın-önkoşulları). 4.0.0 istemcisi `all` topic'ine abone olur ve `announcements`'ı okur; genel
> duyurular ona da ulaşmaya devam eder.

```mermaid
flowchart LR
    ADM["Admin (iOS)<br/>Hesap › Bildirim Gönder"] -->|"callable"| SEND["sendNotification"]
    SEND --> N[("notifications/‹id›")]
    SEND --> DEL["deliverNotification"]
    SCH["dispatchScheduledNotifications<br/>(5 dk)"] --> DEL
    AUTO["onSubmissionModerated /<br/>onSubmissionCreated"] --> DEL
    DEL -->|"broadcast"| ANN[("announcements/‹id›")] & TOP["FCM topic all"]
    DEL -->|"fanout"| INB[("users/‹uid›/inbox/‹id›")] & TOK["FCM token'ları<br/>(users/‹uid›/devices)"]
    ANN & INB --> APP["Bildirim sayfası<br/>(InboxStore)"]
    TOP & TOK -->|"push"| NSE["ViFiNotificationService<br/>(rozet + görsel)"] --> APP
```

### Kullanıcı tarafı

- **Bildirim sayfası** (ana sayfadaki zil, `InboxView`): `announcements` (son 50) ile `users/<uid>/inbox` (son 100) tek
  listede, yeniden eskiye. Süresi dolanlar düşer. **Okunmamış** = `createdAt > users/<uid>/settings/inbox.readAt`; sayfa
  açılınca tek bir `readAt` yazılır, böylece rozet cihazlar arasında senkron kalır. Bir kaynak okunamazsa liste boş gibi
  gösterilmez (hata + "Tekrar Dene").
- **Push'a dokunmak** (uygulama açık, arka planda ya da kapalı): `AppDelegate` yalnızca `NotificationRouter`'a bir istek
  bırakır; güncelleme / giriş / profil kapıları geçilince ve engelleyen bir modal kalmayınca bildirim sayfası açılır ve
  ilgili öğe vurgulanır (`notificationId` yoksa yalnız sayfa açılır).
- **Kart aksiyonları** (tek aksiyon; karta ya da düğmeye dokunmak aynı şeyi yapar): `exam` "Sınava Git" — **arşivin kilit
  kuralından geçer** (kilitliyse kilit sayfası; aboneler ve daha önce açanlar doğrudan girer); `location` "Konuma Git" —
  Google Haritalar uygulaması, yoksa web, ya da Apple Haritalar; `paywall` "Premium'a Göz At" (aboneye gösterilmez);
  `addExam` "Sınav Ekle"; `url` "Bağlantıyı Aç" (yalnız `https`). Görsel `image.storagePath` ile kimlikli indirilir.
- **İzin akışı** (`NotificationPromptCoordinator`): giriş sonrası ilk açılışta soru sormadan **provisional** izin
  (bildirimler sessizce Bildirim Merkezi'ne düşer) → tanıtım turundan sonra **1/2 "Hiçbir şeyi kaçırma"** (tam izin) →
  yalnız tam izin varsa **2/2 "Öğrenci fırsatları"** (kampanya onayı; hiçbiri önceden seçili değil). 1/2'de "Şimdi Değil"
  ya da sistem penceresinde ret → en erken 30 gün sonra, ilk sınav gönderiminden sonra **bir kez** tekrar; 2/2'de "Hayır"
  → en erken 30 gün sonra bildirim sayfası açılınca **bir kez** tekrar. Sonrası yalnız **Hesap › Bildirim Ayarları**'ndan
  (sistem izni durumu + "Kampanya ve fırsat bildirimleri" anahtarı). Onay `users/<uid>/settings/notifications`'a
  `{marketing, source, version, updatedAt}` olarak yazılır; izin karşılığında coin vb. ödül **yoktur**.
- **Rozet ve görsel:** uygulama arka plana geçerken ikon rozeti = okunmamış sayısı, açılınca 0. `ViFiNotificationService`
  (Notification Service Extension) her push'ta rozeti App Group (`group.com.BuyukerYazilim.ViFi2`) sayacına göre +1 yapar
  ve push görselini ekler; görsel inmezse bildirim görselsiz ama rozetli gösterilir.
- **Cihaz kaydı:** FCM token'ı + oturum birlikte olunca `users/<uid>/devices/<kurulum-UUID'si>` yazılır; çıkış ve hesap
  silmeden önce silinir (en çok 3 sn beklenir, başarısızlık çıkışı engellemez). Aynı token başka hesapta görülürse
  sunucu eski kaydı siler (`onDeviceWritten`).

### Admin tarafı (Hesap › Bildirim Gönder, `admin: true` claim'i gerekir)

Tür (Duyuru / Kampanya), başlık (≤80) ve mesaj (≤500), kitle (**Hepsi** ya da **segment**: üniversite zorunlu → fakülte →
bölüm + cinsiyet; seçiciler yalnızca kayıtlı kullanıcısı olan değerleri kişi sayılarıyla listeler), görsel (JPEG ≤ 1 MiB),
aksiyon (yok / Premium / Sınav Ekle / bağlantı / arşivden sınav / haritadan konum), ileri tarih ve geçerlilik süresi.
**Gönder** önce sunucudan kesin kitle sayısını alır ve onay ister; **Bana test gönder** yalnızca göndericiye gider ve
ertelenmez. **Konum** seçilince Tür görünür şekilde Kampanya'ya kilitlenir (sunucu da zorlar). Geçmiş ekranı durumu
(zamanlandı / gönderiliyor / gönderildi / başarısız / iptal), kitle etiketini, sayıları (alıcı, push, açılma, aksiyon) ve
zamanlanmış bildirim için iptali gösterir.

Konum seçici Google Maps SDK + Places arama kullanır; açılınca (yalnızca admin, yalnızca bu ekranda) "uygulamayı
kullanırken" konum iznini bir kez ister ve haritayı cihazın konumuna odaklar (düzenlenen konum ya da admin'in daha önce
taşıdığı/seçtiği yer öncelikli; konum kaydedilmez, gönderilmez). Haritada bir mekân etiketine dokunmak onu seçer (ad +
koordinat + place id, adres ardından gelir). Anahtar yoksa seçici
"yapılandırılmamış" der; örnek veri modunda Google SDK'sı hiç başlatılmaz (`MockLocationPicker`).

### Sunucu kuralları

| Konu | Davranış |
|---|---|
| Teslim biçimi | `broadcast`: (`general`\|`system`) + tüm kullanıcılar → `announcements/<id>` + FCM topic `all`. `fanout`: geri kalan her şey (segment, **tüm kampanyalar**, kişisel, admin, test) → alıcı başına `users/<uid>/inbox/<id>` + kayıtlı token'lar (500'lük paketler, ölü token'lar silinir). Tüm yollar tek `deliverNotification`'dan geçer. |
| Kampanya onayı (Apple 4.5.4) | `promo` yalnızca `settings/notifications.marketing == true` olanlara gider; sunucu `fanout` öncesi süzer. Onay ayrıdır, varsayılan kapalıdır, atlanamaz. Konumlu bildirim her zaman kampanyadır. |
| Sessiz saatler | 22:00–09:00 (Europe/Istanbul) arası kampanya ve otomatik "yeni sınav" 09:00'a ertelenir. Kişisel sistem bildirimleri, admin'e giden bildirimler ve test anında gider. |
| Zamanlama | Gelecekteki `scheduledAt` (ya da ertelenen) kayıt `scheduled` olur; `dispatchScheduledNotifications` 5 dakikada bir teslim eder, süresi dolanı iptal eder, 15 dk'dan uzun `sending`'de takılanı bir kez yeniden dener. `cancelNotification` yalnız `scheduled`'ı iptal eder. |
| Otomatik bildirimler | Sınav gönderimi **onaylanınca** sahibine "Sınavın onaylandı (+coin)" ve (yeni sınav yayınlandıysa) bölümüne "yeni sınav" (bölüm başına günde en fazla 1, yükleyen hariç); **reddedilince** sahibine sebepli bildirim; yeni gönderim gelince tüm admin'lere bildirim. `exams` yazımı değil, moderasyon sonucu tetikler. **4.2.0:** 1. onayda sınav henüz yayınlanmaz (sahibe yalnız coin bildirimi), bölüm bildirimi 2. onayda (`publishExamConversion`) gider; adminlere ayrıca "Sınav taslağı hazır" (`conversionReady`), "Sınav dönüştürülemedi" (`conversionFailed`) ve ayda bir "Yapay zekâ bütçesi doldu" (`conversionBudgetExceeded`) bildirimi gider. |
| İstatistik | İstemci `opened` / `actionTapped` olaylarını `trackNotificationEvent` ile bildirir; kullanıcı başı tek sayılır, yalnız teslim kopyası olan alıcı sayılır. |
| Push görseli | Firestore'a yalnız `image.storagePath` yazılır (`notificationImages/<id>.jpg`, bir kez yüklenir, değiştirilemez). Push için sunucu gönderim anında 7 günlük V4 imzalı URL üretir ve yalnızca FCM payload'ına koyar. |
| Hesap silme | `onAccountDeleted` silinen hesabın Firestore `users/<uid>` altını (kilitler, inbox, cihazlar, ayarlar), cüzdan + ledger'ı, aboneliği, onay bekleyen gönderimleri + `pending/<uid>/` dosyalarını, RTDB profilini ve bildirim istatistiğindeki kişi başı işaretleri (`notifications/<id>/events/<uid>_*`) siler. Arşive eklenmiş sınavlar, incelenmiş gönderim kayıtları ve bildirimlerin anonim sayaçları kalır; `purchasedTransactions` kaydı kalır ama hesaptan koparılır. |

**Cloud Functions** (`firebase/functions/`, europe-west1; mantık `notifications/` altında, 4.2.0 dönüştürme işleri `conversions/` altında, `index.js` yalnızca bağlar):

| Function | Tür |
|---|---|
| `getNotificationAudience`, `previewNotification`, `sendNotification`, `cancelNotification` | callable, yalnız admin |
| `trackNotificationEvent` | callable, +90 kullanıcı |
| `dispatchScheduledNotifications` | `onSchedule`, 5 dk, Europe/Istanbul |
| `onDeviceWritten`, `onSubmissionModerated`, `onSubmissionCreated`, `onExamDeleted` | Firestore tetikleyicisi (isimli `vifi` DB) |
| `requestExamConversion`, `requestBulkConversion`, `regenerateExamConversion`, `regenerateDraftQuestion`, `publishExamConversion`, `discardExamConversion`, `updatePublishedQuestion`, `regeneratePublishedQuestion` | callable, admin *(4.2.0, canlıda 20 Kasım 2026; bkz. [Soru soru sınavlar](#soru-soru-sınavlar-420))* |
| `processExamConversion` | Cloud Tasks kuyruk Function'ı (`onTaskDispatched`) *(4.2.0, canlıda 20 Kasım 2026)* |
| `onAccountDeleted` | v1 Auth silme tetikleyicisi |

Sözleşmenin (türler, aksiyon tipleri, limitler, alan adları) tek yetkili kaynağı `notifications/schema.js`'tir; iOS
modelleri (`AppNotification.swift`, `NotificationAdmin.swift`) ve `NotificationPayloadParser` onunla aynı tutulur.

### Yayın önkoşulları

Hepsi proje sahibinin onayı/eylemiyle yapılır. **Durum (30 Ekim 2026):** 1–4 tamam (kurallar, 13 Function, IAM, App Group,
Google Cloud anahtarı), gerçek cihaz testi geçti, gizlilik manifestleri ve App Store Connect gizlilik etiketi güncellendi; 4.1.0 (10) App Store
incelemesine gönderildi. Aşağıdaki liste yayın sırasının kaydıdır:

1. **Yeni istemciden önce** (4.0.0 ile geriye uyumlu; gerçek cihaz/TestFlight testi buna bağlı) Firestore kuralları +
   indeksleri ve Storage kuralları
   (`firebase deploy --only firestore,storage`).
2. Cloud Functions (`firebase deploy --only functions`). Öncesinde: Functions servis hesabına kendi üzerinde *Service
   Account Token Creator* rolü ve IAM Service Account Credentials API (imzalı push görsel URL'i; yoksa push görselsiz
   gider), Cloud Scheduler işi, `listUsers` için Auth admin yetkisi, 1. nesil auth fonksiyonu için nodejs22 + servis hesabı
   izinleri. Firestore tetikleyicileri isimli `vifi` DB'yi (eur3) dinler ve projenin ilk Firestore tetikleyicileridir:
   Eventarc tetikleyici konumu doğrulanmalıdır.
3. Apple Developer: App Group `group.com.BuyukerYazilim.ViFi2` oluşturulup `com.BuyukerYazilim.ViFi2` ve
   `com.BuyukerYazilim.ViFi2.NotificationService` App ID'lerinde etkinleştirilir, provisioning profilleri yenilenir.
4. Google Cloud: *Maps SDK for iOS* ve *Places API (New)* açık, uygulama kimliğine kısıtlı API anahtarı, günlük kota ve
   bütçe uyarısı; sürüm derlemesi `Config/Secrets.xcconfig` ile alınır.
5. Gerçek cihazda provisional → tam izin, görselli push ve rozet testi; App Store gizlilik etiketi (Google Maps SDK için
   Crash Data + Performance Data, kampanya hedeflemesi için User ID / Device ID / Other Data Types'a "Developer's
   Advertising or Marketing" amacı, Product Interaction'a "App Functionality" amacı). Konum etikete girmez: cihaz konumu
   yalnızca admin harita seçicisini odaklar, saklanmaz ve gönderilmez (App Review notunda belirtilir).

## Soru soru sınavlar (4.2.0)

Bir sınavın sayfa görselleri (JPG) ya da PDF'i yapay zekâyla **sorulara** çevrilir; uygulama bu sorulara ayrı bir ekranda,
tek tek ve "Cevabı Göster" ile açar. Orijinal dosyalar silinmez: yapılandırılmış sınavda `exams/<id>.files` korunur, böylece
4.1.0 ve Android sayfa görünümünü göstermeye devam eder.

> [!IMPORTANT]
> **Bu özelliğin sunucu tarafı canlıda (20 Kasım 2026).** `vifi-831a8`'de yeni Firestore/Storage kuralları, indeksler, 13 callable,
> `processExamConversion` kuyruğu ve Vertex AI etkinleştirmesi proje sahibinin onayıyla yayınlandı; istemci 4.2.0 iOS ve Android'de
> 24 Kasım 2026'da yayınlandı. Yayın dışı kalan her şey yok sayılırsa uygulama bugünkü gibi çalışır (yapılandırılmış sınav yok, soru ekranı hiç açılmaz).

```mermaid
flowchart LR
    SUB["Gönderim (kullanıcı)"] --> A1["1. onay (admin, istemci)<br/>coin + dosya kopyası<br/>+ model seçimi"]
    OLD["Arşivdeki eski sınav"] -->|"Yeni yapıya geçir /<br/>toplu / betik"| JOB
    A1 -->|"onSubmissionModerated"| JOB[("examConversions/‹jobId›")]
    JOB --> Q["processExamConversion<br/>(Cloud Tasks)"]
    Q -->|"Vertex AI: Claude ya da Gemini"| DR["taslak sorular + kırpılmış şekiller"]
    DR -->|"conversionReady"| REV["Admin incelemesi<br/>(düzenle / yeniden üret)"]
    REV -->|"2. onay: publishExamConversion"| PUB[("questions/‹examId›-‹nnn›<br/>exams.format = structured")]
    PUB --> APP["Soru ekranı<br/>(StructuredExamView)"]
```

### Nasıl çalışır

- **İki onaylı akış.** Kullanıcı gönderimini admin 1. onayda coin verir ve dosyaları arşiv depolamasına kopyalar; sınav **henüz
  yayınlanmaz**, seçilen modelle (Claude Opus 5.5 ya da Gemini Pro, Vertex AI üzerinden) dönüştürme başlar. Taslak hazır olunca adminlere
  bildirim gider; admin taslağı orijinal sayfayla yan yana inceler, gerekirse düzenler ya da tek soruyu yeniden ürettirir ve 2. onayla
  yayınlar. Red "tekrar dene"dir (tüm sınavı yeniden üret); kalıcı vazgeçme ayrı "Sınavı iptal et" düğmesidir. Gönderene yalnızca 1. onayda
  (coin) bildirim gider.
- **Model seçimi her işlemdedir.** Varsayılan model yoktur; 1. onay, "Yeni yapıya geçir", toplu kuyruk, tümünü/tek soruyu yeniden üretme
  her seferinde Claude ya da Gemini sorar (`provider`). Seçim işe `model` olarak kaydedilir.
- **Eski sınavlar** üç yoldan geçirilir: sınav başına "Yeni yapıya geçir", Moderasyon'dan ders/bölüm toplu kuyruğu (önce tahmini maliyet) ve tek
  seferlik betik (`firebase/scripts/convert-legacy-exams.mjs`, [firebase/README.md](firebase/README.md)). Her yolda taslaklar tek tek admin
  incelemesinden geçer.
- **Sınav adı listeden** (K28, K29): yeni yapıya geçen sınavın adı Sınav Ekle listesindeki adlardan biri olur (yıl + ad + sıra no; "2017-2018
  VİZE" → "2018 VİZE", "2019 FİZİK LAB" → "2019 LABORATUVAR"). Admin önerilen adı inceleme ekranında değiştirebilir; tanınmayan adda listeden
  seçmeden yayınlanamaz. Sınavın id'si değişmez.
- **Mükerrer gönderim** arşivdeki sınavı değiştirir: moderasyon sayfası "Bu sınav arşivde zaten yüklü" uyarısı verir; 2. onay mevcut sınavın
  sorularını ve sayfa dosyalarını gönderimin kopyalarıyla değiştirir, eski dosyaları siler; ikinci kopya eklenmez.
- **Aylık 50 $ sınır.** Yapay zekâ harcaması `aiUsage/<YYYY-MM>` altında toplanır; sınır aşılırsa yeni işler ay sonuna kadar kuyrukta bekler ve
  adminlere bildirim gider. Betiğin tek seferlik işleri sınıra girmez, ayrı toplanır.
- **Veri tasarrufu.** Sınav açılınca yalnızca o sınavın soruları (`where examId == X order by order`, ~10–30 okuma) iner; şekiller ekrana
  gelince, kimlikli indirme ve disk önbelleğiyle. `ArchivePrefetcher` soruları önceden çekmez.
- **Uzaktan anahtar yok.** Yapılandırılmış sınav her zaman soru ekranında açılır; davranış uzak bayrakla değişmez (Apple App Review riski).
- **"Sınava gir" pratik modu.** Ders ekranındaki düğme, dersin havuz özetini (`questionPoolIndex`, tek okuma) gösterir; kullanıcı sınav türü ve
  kapsamı (bu ders / üniversitem / Türkiye geneli) seçer, sorular karışık sırayla tek tek gelir ("Cevabı Göster", doğru/yanlış takibi yok).
  Sorular `nextPracticeQuestions` Function'ından gelir: ücretsiz kullanıcıya günde 5 soru (sunucuda sayılır, Premium sınırsız; ön-çekme yalnız
  Premium'da). Adminler Moderasyon › Ders eşleme ekranında derslerin ülke geneli kimliğini düzeltir (taşı / yeniden adlandır / birleştir).

Android için sözleşme (veri modeli, ayrıştırma ve çizim kuralları, yayın sırası) yerel `STRUCTURED-EXAMS.md` dosyasındadır; platform
sözleşmesinin yetkili kaynağı `firebase/functions/conversions/schema.js`'tir.

## Klasör Yapısı

```
ViFi-iOS/
├── project.yml              # XcodeGen tanımı — Xcode projesinin tek kaynağı
├── .swiftlint.yml           # Lint kuralları
├── Config/                  # Base.xcconfig (commit'li), Secrets.example.xcconfig (şablon); Secrets.xcconfig git-dışı (Google Maps anahtarı)
├── firebase/                # Güvenlik kuralları, kural testleri, Cloud Functions (functions/, bildirimler: functions/notifications/, yapılandırılmış sınav hattı: functions/conversions/), belirteç iptal ve eski sınav geçiş betikleri (bkz. firebase/README.md)
├── ViFiNotificationService/ # Notification Service Extension: push'ta ikon rozeti +1 ve kampanya görseli
├── ViFi/
│   ├── App/                 # Uygulama girişi, AppDelegate, RootView, Router, AppEnvironment, NotificationRouter, NotificationPromptCoordinator
│   ├── Core/
│   │   ├── Models/          # ArchivePath, ArchiveItem, ExamDocument, PhoneNumber, UserProfile (+ Gender), AppNotification, NotificationAdmin, NotificationConsent, ExamQuestion, ExamConversion, ExamConversionAdmin
│   │   ├── Services/        # Servis protokolleri, ArchiveParser, UserProfileParser, Firebase / App Store servisleri, AuthServicing, SessionStore, ProfileServicing, ProfileStore, UniversityCatalog, App Check, RecentExamsStore; bildirim: NotificationPayloadParser, InboxStore, DeviceRegistrationStore, NotificationSettingsStore, NotificationPromptHistory, NotificationEventTracker, NotificationAdminServicing, GoogleMapsConfiguration; yapılandırılmış sınav: StructuredExamServicing, FirebaseExamQuestionReader, FirebaseExamConversionService, ExamQuestionParser, ExamConversionParser
│   │   └── Utilities/       # Loadable, Logger, FirstOutcome, ExamTitleParser, MathTextTokenizer, NotificationBadgeCounter (App Group rozet sayacı; uygulama + extension)
│   ├── DesignSystem/        # IconBadge, durum görünümleri, seviye stilleri
│   ├── Features/
│   │   ├── Auth/            # Telefon numarasıyla giriş (SMS kodu)
│   │   ├── Profile/         # Zorunlu profil tamamlama kapısı + profil düzenleme (ad/soyad/üniversite/fakülte/bölüm/cinsiyet)
│   │   ├── Account/         # Hesap: profil düzenle, Bildirim Ayarları, çıkış ve hesap silme
│   │   ├── Notifications/   # Bildirim sayfası (inbox), aksiyonlar, "Konuma Git", izin / kampanya onayı akışı
│   │   ├── NotificationComposer/ # Admin "Bildirim Gönder", geçmiş ve istatistik; LocationPicker/ (Google Maps + Places)
│   │   ├── Moderation/      # Admin: gönderim moderasyonu (gönderenin ad soyad/üniv./bölümü gösterilir, telefon numarası asla; iki düğmeli 1. onay) + yapay zekâ dönüştürme ekranları (inceleme, başarısızlar, toplu kuyruk, "Yeni yapıya geçir")
│   │   ├── Home/            # Ana sayfa, son görüntülenenler, Hakkında
│   │   ├── Browse/          # Fakülte → sınav listeleri, breadcrumb
│   │   └── Exam/            # Görsel ve PDF sınav görüntüleyicileri + ekran koruması (CaptureShield, CaptureShieldedView, kayıt / app switcher örtüleri)
│   │       └── Questions/   # 4.2.0 soru ekranı: StructuredExamView, QuestionCardView, QuestionContentView (kalkan içi), FormulaText (SwiftMath), QuestionFigureViewer (tam ekran şekil)
│   ├── Resources/           # Assets, Info.plist, GoogleService-Info.plist, turkish-universities/-faculties/-departments.json
│   └── Preview Content/     # Önizleme ve örnek veri dosyaları (yalnızca geliştirme)
├── ViFiTests/               # Birim testleri
└── ViFiUITests/             # Arayüz testleri (örnek veriyle çalışır; Inbox, NotificationComposer, NotificationPermission, LocationCampaign, StructuredExam dahil)
```

> **Not:** 2.x sürümünün UIKit/Storyboard kaynakları, `Podfile` ve `ViFi.xcworkspace` 3.0 ile kaldırıldı; git
> geçmişinde duruyorlar. Projeyi her zaman `ViFi.xcodeproj` ile açın, `pod install` çalıştırmayın.

## Gereksinimler

| Araç | Sürüm |
|---|---|
| Xcode | 26 veya üzeri |
| iOS / iPadOS | 17.0 veya üzeri |
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | 2.42 veya üzeri |
| [SwiftLint](https://github.com/realm/SwiftLint) | Önerilir (derleme sırasında çalışır) |

Bağımlılıklar Swift Package Manager ile yönetilir: Firebase iOS SDK 12 (`FirebaseFirestore`, `FirebaseDatabase`,
`FirebaseAnalyticsCore`, `FirebaseAuth`, `FirebaseAppCheck`, `FirebaseStorage`, `FirebaseFunctions`, `FirebaseMessaging`) ve
Google Maps iOS SDK + Places iOS SDK 11.2.0 (yalnızca admin konum seçicisi) ve reCAPTCHA Enterprise iOS SDK 18.9.1
(`RecaptchaEnterprise`; telefon girişi SMS Defense, yalnızca uygulama hedefinde) ve SwiftMath 1.7.3 (formül gösterimi; `exactVersion`, yalnızca uygulama hedefinde). CocoaPods kullanılmaz. Paket sürümleri
depodaki `Package.resolved` ile sabitlenir (Firebase 12.19.2, Google Maps / Places 11.2.0); güncellemek için Xcode'da
*File › Packages › Update to Latest Package Versions*. reCAPTCHA SDK'sını Firebase Auth çalışma zamanında bulur (kod değişikliği
yok); hiçbir yerde referans verilmediği için statik kütüphaneden ayıklanmasın diye `project.yml`'de `-ObjC` linker bayrağı şarttır
(yoksa Firebase boş reCAPTCHA belirteci yollar). Cloud Functions için ayrıca Node.js 22 gerekir (`firebase/functions`; 4.2.0 yapay zekâ hattı `@anthropic-ai/vertex-sdk`, `@google/genai`, `sharp`, `pdfjs-dist` ve `@napi-rs/canvas` kullanır, `npm --prefix firebase/functions ci` ile kurulur).

## Kurulum

```bash
# 1. Araçları kur
brew install xcodegen swiftlint

# 2. Depoyu klonla
git clone https://github.com/emrebuyuker/ViFiIos.git ViFi-iOS
cd ViFi-iOS

# 3. Google Maps anahtarı için yerel gizli dosyayı oluştur (yalnızca admin konum seçicisi içindir; atlanırsa proje yine derlenir)
cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig   # sonra GOOGLE_MAPS_API_KEY değerini doldurun

# 4. Xcode projesini üret
xcodegen generate

# 5. Projeyi aç (paketler ilk açılışta çözülür)
open ViFi.xcodeproj
```

- **Proje dosyası üretilir.** `ViFi.xcodeproj` XcodeGen tarafından `project.yml`'dan oluşturulur ve depoda tutulmaz
  (yalnızca SwiftPM kilit dosyası `Package.resolved` saklanır). Hedef, ayar ya da bağımlılık değişikliklerini
  `project.yml` üzerinde yapıp `xcodegen generate` komutunu tekrar çalıştırın.
- **Google Maps anahtarı (`Config/Secrets.xcconfig`).** Admin'in kampanya konumu seçtiği harita Google Maps SDK + Places
  API (New) kullanır. Anahtar `Config/Secrets.xcconfig` içindeki `GOOGLE_MAPS_API_KEY` ile verilir; dosya `.gitignore`'dadır
  ve **asla commit'lenmez** (depo herkese açıktır; şablon `Config/Secrets.example.xcconfig`). `Config/Base.xcconfig` onu
  isteğe bağlı (`#include?`) dahil eder ve `project.yml` değeri Info.plist'te `GMSApiKey` olarak yayınlar. Anahtar yoksa
  uygulama sorunsuz derlenir ve çalışır, yalnızca konum seçici "harita anahtarı yapılandırılmamış" der; SDK'lar uygulama
  açılışında değil, seçici ilk açılırken başlatılır, örnek veri modunda hiç başlatılmaz. Anahtarı Google Cloud'da (*Maps SDK
  for iOS* + *Places API (New)* açık) `com.BuyukerYazilim.ViFi2` paket kimliğine kısıtlayın, günlük kota ve bütçe uyarısı koyun.
- **GoogleService-Info.plist.** Canlı Firebase yapılandırması `ViFi/Resources/GoogleService-Info.plist` dosyasındadır.
  Kendi Firebase projenizle çalışacaksanız bu dosyayı kendi projenizin dosyasıyla değiştirin. Örnek veri modu
  Firebase'e hiç bağlanmaz ve bu dosyaya ihtiyaç duymaz.
- **Firebase Konsolu (proje sahibi yapar).**
  - *Authentication › Sign-in method*: **Phone** sağlayıcısını etkinleştirin. *Settings › SMS region policy*
    altında yalnızca Türkiye (TR) için izin listesi tanımlayın.
  - *Authentication › Phone*: geliştirme ve App Review için sahte test numaraları ekleyin (biçim `+90 5XX XXX XX XX`,
    kod `111111`). Debug'da `-ViFiPhoneAuthTesting` ile bu numaralarda uygulama doğrulaması atlanır. Depo herkese
    açık olduğundan gerçek test numaralarını hiçbir dosyaya yazmayın; bu numaralarla herkes SMS'siz giriş yapabilir.
  - *Project settings › Cloud Messaging*: Apple'dan APNs Auth Key (`.p8`) oluşturup Key ID ve Team ID ile yükleyin.
    Sessiz bildirimle doğrulama buna dayanır; yoksa giriş her zaman reCAPTCHA'ya düşer.
  - *App Check › Apps*: iOS uygulamasını **App Attest** sağlayıcısıyla kaydedin (yedek olarak DeviceCheck).
    Debug derlemesini ya da simülatörü bir kez çalıştırıp Xcode konsolundaki *Firebase App Check debug token*
    değerini *Manage debug tokens* altına ekleyin (CI için `FIRAAppCheckDebugToken`).
  - *App Check › APIs*: Realtime Database ve Storage için zorunlu kılmayı yalnızca yeni sürüm yayınlandıktan ve
    debug belirteçleri eklendikten sonra açın. **Firestore** için zorunlu kılmayı da Firestore-okuyan sürüm
    yayınlanıp App Check panelinde trafiğin "verified" olduğu görüldükten sonra açın (bkz. `FIRESTORE-MIGRATION.md`).
- **Bildirim backend'i (proje sahibi yapar).** Hedefli bildirimlerin Firestore/Storage kuralları, Cloud Functions'ı ve IAM
  / Cloud Scheduler önkoşulları **30 Ekim 2026'da yayınlandı**; sırası ve adımları için bkz. [Yayın önkoşulları](#yayın-önkoşulları).
  Yerelde `cd firebase && npm test` hepsini emulator'de doğrular (Functions emulator'ü başlatılmaz; handler'lar doğrudan çağrılır).
- **Apple Developer.** `com.BuyukerYazilim.ViFi2` kimliğinde **Push Notifications**, **App Attest** ve **App Groups**
  yeteneklerini etkinleştirip provisioning profillerini yenileyin (`ViFi.entitlements` bunları gerektirir). Bildirim
  extension'ı için `com.BuyukerYazilim.ViFi2.NotificationService` App ID'si de aynı App Group'a
  (`group.com.BuyukerYazilim.ViFi2`) bağlanır; ikon rozeti bu paylaşılan depoyla çalışır. Simülatör derlemeleri imza
  gerektirmez; cihaz derlemesinde extension otomatik imzalanır (Xcode App ID'sini ve App Group'u ekip altında kaydeder).
  App Store Connect gizlilik etiketlerine *Telefon Numarası* ve *Kullanıcı Kimliği* ekleyin.
- **İmzalama.** Simülatör derlemeleri imza gerektirmez. Gerçek cihazda çalıştırmak için `project.yml` içindeki
  `DEVELOPMENT_TEAM` ve provisioning profili ayarlarını kendi hesabınıza göre güncelleyin.

## Örnek Veriyle Çalıştırma

Uygulama, Firebase'e ve ağa hiç dokunmadan paket içindeki örnek arşivle çalışabilir. Bu mod UI testleri, demolar ve
Firebase erişimi olmayan geliştirme ortamları içindir ve yalnızca **Debug** derlemelerinde bulunur.

**Xcode'da:** *Product › Scheme › Edit Scheme… › Run › Arguments* altında *Arguments Passed On Launch* listesine
`-ViFiMockData` ekleyin.

**Komut satırında:**

```bash
# Derle (çıktı ./build altına)
xcodebuild -project ViFi.xcodeproj -scheme ViFi \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath build build

# Simülatörü aç (zaten açıksa hata verir; yok sayılabilir), uygulamayı kur ve örnek veriyle başlat
xcrun simctl boot 'iPhone 17 Pro'
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/ViFi.app
xcrun simctl launch booted com.BuyukerYazilim.ViFi2 -ViFiMockData
```

Örnek arşiv; görsel ve PDF sınavlar, uzun isimli bir üniversite, sınavı olmayan bir ders ve dosyası olmayan bir
sınav gibi uç durumları içerir. SwiftUI önizlemeleri de aynı veriyi `AppEnvironment.mock()` üzerinden kullanır.

Örnek veri modunda kullanıcı oturum açmış olarak başlar. Diğer Debug başlatma argümanları:

| Argüman | Etki |
|---|---|
| `-ViFiSignedOut` | `-ViFiMockData` ile birlikte: oturum kapalı başlar (giriş ekranı). Her numara kabul edilir, kod `111111`. |
| `-ViFiPhoneAuthTesting` | Canlı Firebase ile: telefon doğrulamasında uygulama doğrulamasını (APNs / reCAPTCHA) kapatır. Yalnızca Firebase konsolunda tanımlı test numaralarıyla çalışır. |
| `-ViFiProfileIncomplete` | `-ViFiMockData` ile birlikte: profilsiz başlar, zorunlu "Profilini Tamamla" kapısından açılır. |
| `-ViFiForceUpdate` | `-ViFiMockData` ile birlikte: kapatılamayan zorunlu güncelleme ekranından başlar. |
| `-ViFiOptionalUpdate` | `-ViFiMockData` ile birlikte: kapatılabilir "Yeni sürüm mevcut" uyarısıyla başlar. |
| `-ViFiAdmin` | `-ViFiMockData` ile birlikte: kullanıcı admin sayılır; Hesap'ta Moderasyon ve **Bildirim Gönder** görünür. |
| `-ViFiNoCoins` | `-ViFiMockData` ile birlikte: coin bakiyesi 0 başlar (kilitli sınav / coin kazan istemi). |
| `-ViFiSubscribed` | `-ViFiMockData` ile birlikte: aktif Premium abonelikle başlar (arşiv açık, coin gizli). |
| `-ViFiShowOnboarding` | `-ViFiMockData` ile birlikte: ilk açılış tanıtım turunu zorla gösterir. |
| `-ViFiNotificationsPrompt` | `-ViFiMockData` ile birlikte: bildirim izni "sorulmamış", geçmiş boş (taze kurulum); izin akışı açılır: 1/2 "Bildirimleri Aç" → 2/2 kampanya onayı. |
| `-ViFiNotificationsDenied` | `-ViFiMockData` ile birlikte: sistem bildirim izni reddedilmiş (Hesap › Bildirim Ayarları "Ayarlar'ı aç" durumu). |
| `-ViFiNotificationsReask` | `-ViFiMockData` ile birlikte: izin adımı 31 gün önce reddedilmiş, izin "provisional"; sonraki sınav gönderiminden sonra tek seferlik tekrar sorulur. |
| `-ViFiConsentReask` | `-ViFiMockData` ile birlikte: kampanya onayı 31 gün önce reddedilmiş, kampanyalar kapalı; bildirim sayfası açılınca onay bir kez daha sorulur. |
| `-ViFiOpenNotification <id>` | `-ViFiMockData` ile birlikte: `<id>` bir sonraki argümandır; o push'a dokunulmuş gibi başlar, kapılardan sonra bildirim sayfası açılır ve `<id>` vurgulanır. |
| _(argüman yok)_ | Yapılandırılmış sınav örneği (4.2.0): `-ViFiMockData` ile `KOCAELİ ÜNİVERSİTESİ › MÜHENDİSLİK FAKÜLTESİ › MATEMATİK BÖLÜMÜ › TOPOLOJİ 1 › 2003 FİNAL` soru ekranıyla (3 örnek soru) açılır; diğer sınavlar sayfa görünümünde kalır. Admin dönüştürme ekranları `-ViFiAdmin` ile görünür. |
| `-ViFiCaptureShieldSelfTest` | Her korumalı sayfa ekrana gelince ölçülür; sonuç `exam.shield.selfTest` öğesinde `verified` / `unverified` / `off`. Cihaz denemesinden önce ilk adım. |
| `-ViFiCaptureLog` | Ekran kaydı / yansıtma sinyallerini zaman damgasıyla OSLog'a yazar (Console.app'te `[CaptureLog` ile süzün). |
| `-ViFiSimulateCapture` | Ekran kaydı varmış gibi davranır (UI testleri). Kalkan çalışırken örtü çıkmaz. |

## Testler ve Kod Kalitesi

```bash
# Birim ve arayüz testleri (kod kapsamı açık)
xcodebuild test -project ViFi.xcodeproj -scheme ViFi \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# Lint ve otomatik düzeltme
swiftlint lint
swiftlint --fix
```

- **ViFiTests** — `ArchiveParser`, view model'ler, sürüm karşılaştırması ve son görüntülenenler gibi iş mantığını
  ağdan bağımsız olarak doğrular.
- **ViFiUITests** — Uygulamayı `-ViFiMockData` ile başlatır ve ana akışları (gezinme, arama, sınav açma, son
  görüntülenenler; bildirim sayfası, izin akışı, admin composer, konum kampanyası) uçtan uca test eder. Testler
  erişilebilirlik kimliklerine (`home.list`, `row.<ad>`, `breadcrumb.<i>`, `exam.images`, `inbox.row.<id>`,
  `notificationComposer.<öğe>`, `notificationSettings.<öğe>`, `locationPicker.<öğe>`…) dayanır; bu kimlikler testlerle
  yapılan bir sözleşmedir, değiştirilmemelidir.
- **firebase/tests** — Kural testlerinin yanında bildirim Function'larının handler'ları emulator'e karşı (sahte FCM ve
  imzalayıcıyla) ve `schema.js` saf birim testleriyle doğrulanır: `notificationSchema`, `notificationFunctions`,
  `notificationSchedule`, `notificationAutomatic`, `notificationStats`, `accountCleanup`. Yapılandırılmış sınav hattı: `conversionSchema`
  (sözleşme + sınav adı ayrıştırıcı), `conversionPipeline` (sahte model istemcisiyle), `conversionAdmin` (callable'lar, 2. onay, mükerrer, iptal),
  `convertLegacyExams` (geçiş betiği), `firestore.rules` / `storage.rules` (yeni koleksiyonlar).
- **4.2.0 iOS testleri** — `StructuredExamParserTests`, `ExamTitleParserTests` (sunucuyla aynı vakalar: 36 tür/yıl, 32 liste adı, 20 doğrulama), `MathTextTokenizerTests`,
  `FormulaRenderingTests` (SwiftMath, kalkan içinde yerleşim), `QuestionContentViewTests`, `StructuredExamViewModelTests`, `ExamRoutingTests`,
  `ConversionAdminViewModelTests`, `ExamConversionCallsTests`; arayüz: `StructuredExamUITests`, `ModerationUITests`.
- **SwiftLint** her derlemede çalışır. `print` yerine `Logger`, Combine yerine Observation kullanımı gibi proje
  kuralları da lint ile denetlenir.

## Firebase Güvenlik Kuralları

Kurallar ve testleri `firebase/` klasöründedir (operasyon özeti: [firebase/README.md](firebase/README.md)).
Varsayılan her şey kapalıdır; aşağıdaki izinler dışında kimse hiçbir şeye erişemez.

| Yol | Kim ne yapabilir |
|---|---|
| Firestore `catalogNodes`, `exams` | +90 telefonla girişli kullanıcılar ve yöneticiler okur; yalnızca yönetici yazar. |
| Firestore `submissions`, `wallets`, `subscriptions`, `users/<uid>/unlocks` | Coin/gönderim iskeleti: sahibi/yönetici okur; cüzdan + kilit yazımı yalnız sunucuda (istemci yazamaz). Ayrıntı: `firebase/firestore.rules`. |
| Firestore `announcements` | +90 telefonla girişli kullanıcılar ve yöneticiler okur; kimse yazamaz (yalnız Cloud Functions, Admin SDK). *(Yeni bildirim kuralları 30 Ekim 2026'da yayınlandı.)* |
| Firestore `notifications` | Yalnızca yönetici okur (geçmiş ekranı); kimse yazamaz. `events` alt koleksiyonu ve `notificationThrottle` istemciye tamamen kapalıdır. |
| Firestore `users/<uid>/inbox/<id>` | Sahibi okur; teslim kopyasını yalnız sunucu yazar. |
| Firestore `users/<uid>/devices/<kurulumId>` | Sahibi (+90) okur, oluşturur / günceller ve siler; yalnızca `{token, platform, appVersion, updatedAt}` (`updatedAt` sunucu zamanı), kimlik `^[A-Za-z0-9_-]{1,128}$`. |
| Firestore `users/<uid>/settings/notifications` | Sahibi okur ve yazar: yalnızca `{marketing, source: prompt\|settings, version, updatedAt}`; silinemez. |
| Firestore `users/<uid>/settings/inbox` | Sahibi okur; yalnızca `{readAt}` (sunucu zamanı) yazar; silinemez. |
| Firestore `questions`, `questionPools`, `subjects` *(4.2.0, canlıda 20 Kasım 2026)* | +90 telefonla girişli kullanıcılar ve yöneticiler okur; kimse yazamaz (yalnız Cloud Functions, Admin SDK). Sınav dosyaları (`exams.files`) bu sürümde de aynen korunur. |
| Firestore `examConversions` (+ `questions` alt koleksiyonu), `aiUsage` *(4.2.0, canlıda 20 Kasım 2026)* | Yalnızca yönetici okur. İstemci yazamaz; tek istisna yöneticinin taslak sorunun içerik alanlarını (`text`, `speech`, `choices`, `answer`, `solution`, `needsReview`) + `editedBy`/`editedAt` (sunucu zamanı) güncellemesidir; sıra, şekil ve işin kendisi değiştirilemez. |
| Realtime DB `/Universitiess` (silindi) | Eski arşiv kopyası 20 Kasım 2026'da silindi, kuralı 21 Kasım 2026'da kaldırıldı; yol artık herkese kapalı. Arşiv yalnızca Firestore'dadır. |
| Realtime DB `/pendingExams/<uid>` | Kullanıcı yalnızca kendi kaydını okur; yeni gönderim oluşturur, kendi `pending` gönderimini siler, var olanı değiştiremez. Yönetici hepsini okur ve yazar. Alanlar sıkı doğrulanır. |
| Realtime DB `/users/<uid>/profile` | Sahibi (+90) yalnızca kendi profilini okur ve yazar; yönetici tüm profilleri okur (yazamaz). Alanlar sıkı doğrulanır: `gender` yalnızca `female`/`male`, `phoneNumber` token'daki numarayla aynı, `updatedAt` sunucu zaman damgası. |
| Realtime DB diğer tüm düğümler | Kimseye açık değil (yönetici dahil). |
| Storage `imagess/`, `pdfs/` | Tek dosya okuma: +90 kullanıcı ve yönetici. Listeleme kimseye açık değil; yalnızca yönetici yazar. |
| Storage `pending/<uid>/<gönderim>/` | Yalnızca sahibi yeni JPEG/PDF (1 bayt – 15 MiB) yükler, üzerine yazamaz; sahibi ve yönetici okur ve siler. |
| Storage `questionFigures/<iş>/<dosya>` *(4.2.0, canlıda 20 Kasım 2026)* | Tek dosya okuma: +90 kullanıcı ve yönetici. Yazma hiçbir istemciye açık değil (yalnız Admin SDK, yani dönüştürme hattı). |
| Storage `notificationImages/<bildirimId>.jpg` | Tek dosya okuma: +90 kullanıcı ve yönetici. Yalnızca yönetici **oluşturur** (JPEG, 1 bayt – 1 MiB); güncelleme, silme ve üzerine yazma yönetici dahil hiçbir istemciye açık değil. *(30 Ekim 2026'da yayınlandı.)* |

Yönetici, `admin: true` özel talebi (custom claim) taşıyan hesaptır: `setCustomUserClaims(uid, { admin: true })`.
Uygulama içi yönetici araçları (Moderasyon, Bildirim Gönder) Hesap ekranında yalnızca bu hesaplara görünür.

**Emülatör testleri** (Firebase CLI ve Java 21 gerekir; proje kimliği `demo-vifi`, gerçek projeye dokunulmaz):

```bash
cd firebase
npm install
JAVA_HOME=/opt/homebrew/opt/openjdk@21 npm test
```

**Yayınlama** (yalnızca giriş ve App Check içeren sürüm hazır olduğunda; eski sürümler anında bozulur):

```bash
cd firebase
firebase deploy --only database,storage,firestore --project vifi-831a8 --account <sahip hesabı>
```

**Cloud Functions** (bildirim sistemi dahil) ayrı yayınlanır ve ortak backend'i değiştirir; yalnızca proje sahibinin açık
onayıyla, [Bildirimler › Yayın önkoşulları](#yayın-önkoşulları) tamamlandıktan sonra:

```bash
cd firebase
firebase deploy --only functions --project vifi-831a8 --account <sahip hesabı>
```

**4.2.0 yapılandırılmış sınavlar:** yeni kurallar + indeksler (`questions (examId, order)`, `examConversions (status, createdAt desc)`), 13 callable
ve `processExamConversion` kuyruk Function'ı aynı komutlarla yayınlanır; ek önkoşul Vertex AI API'nin açılması ve Model Garden'da Claude'un
etkinleştirilmesidir. **Hiçbiri yayınlanmadı**; yalnızca proje sahibinin açık onayıyla, 4.1.0 canlıya çıktıktan sonra. Eski sınavların toplu
geçişi için `firebase/scripts/convert-legacy-exams.mjs` ([firebase/README.md](firebase/README.md)): varsayılan dry-run, `--apply` canlı veri
yazar ve para harcar, yalnızca sahibin onayıyla.

Yayından önce konsoldan gereksiz kök düğümleri (`poc`, `2DfjkeJxHJTkdhz5VNVwFJzAeuD`, `Announcements`) silin.

**İndirme belirteçlerini iptal etme.** Mevcut `downloadURL` bağlantılarındaki `token=` parametresi kuralları
atlar. Yeni sürüm yayınlandıktan sonra `firebase/scripts/revoke-download-tokens.mjs` ile iptal edin
(`gcloud auth application-default login` ile proje sahibi olarak):

```bash
cd firebase
node scripts/revoke-download-tokens.mjs backup  --out backups/tokens-<tarih>.json
node scripts/revoke-download-tokens.mjs revoke  --backup backups/tokens-<tarih>.json           # deneme, değişiklik yapmaz
node scripts/revoke-download-tokens.mjs revoke  --backup backups/tokens-<tarih>.json --apply
node scripts/revoke-download-tokens.mjs restore --from   backups/tokens-<tarih>.json --apply   # geri al
```

> [!NOTE]
> Uygulamanın kendi indirmeleri (`alt=media`, kimlik + App Check belirteciyle) yeni belirteç **üretmez**; bu,
> 10.10.2026'daki iptal öncesinde canlı bucket'ta tek dosyayla ölçüldü. Ancak okuma yetkisi olan bir kullanıcı
> `getMetadata`/`getDownloadURL` çağırarak belirteçsiz bir dosyaya yeni belirteç ürettirebilir ve kalıcı bir genel
> bağlantı elde edebilir; bu kurallarla engellenemez. Bu yüzden iptal, sızmış bağlantıları temizleyen tek seferlik
> bir işlemdir ve her çalıştırmadan önce yeni yedek gerekir. Yükleyen kullanıcılar da kendi `pending/` dosyaları
> için belirteç alabilir. Bunlar yalnızca kurallarla kapatılamaz; ileride Cloud Functions (belirteç temizliği, kota)
> gerekebilir. Onay aracı, incelenen dosyanın `generation`/`md5Hash` değerini sabitleyip yalnızca baytları kopyalamalıdır.

## Geliştirici Rehberi

Bu bölüm ViFi'ye yeni kod eklerken izlenecek adımları toplar. Claude ile çalışırken kökteki
[`CLAUDE.md`](CLAUDE.md) aynı kuralları özetler ve ek çalışma talimatları içerir. Her yeni dosyadan önce projede
aynı isimli bir dosya olmadığını kontrol edin.

### Yeni ekran eklemek

1. Dosyaları `ViFi/Features/<Özellik>/` altına koyun: `<Ad>View.swift` ve `<Ad>ViewModel.swift`.
2. **View model:** `@Observable final class <Ad>ViewModel`. Ekran durumu `Loadable<Value>` ile tutulur;
   bağımlılıklar protokol tipinde ve `@ObservationIgnored private let` olarak saklanır.
3. **View iki parçadır:** Dışarıdaki `struct <Ad>View`, bağımlılıkları `@Environment(AppEnvironment.self)` ile alır.
   İçerideki `private struct <Ad>Screen`, view model'i `@State` ile sahiplenir (`HomeView` / `HomeScreen` gibi).
   Yükleme, hata ve boş durumlar için `LoadingStateView`, `ErrorStateView` ve `EmptyStateView` kullanılır.
4. **Gezinme:** Yığına eklenen bir ekransa `Route`'a yeni bir case ekleyip `RootView.destination(for:)` içinde
   karşılayın. Modal ekranlar `.sheet` ile açılır (`AboutView`, `AccountView` gibi).
5. **Erişilebilirlik ve analitik:** Etkileşimli her öğeye `accessibilityIdentifier("<ekran>.<öğe>")` verin. Ekran
   görüntülemesini `environment.analytics.track(.screenView(name:))` ile bildirin.
6. **Önizleme ve test:** `#if DEBUG` içinde `AppEnvironment.mock()` kullanan bir `#Preview` ekleyin. View model için
   `ViFiTests/<Ad>ViewModelTests.swift` birim testini, kullanıcı akışı varsa UI testini yazın.

### Yeni servis eklemek

1. **Protokol:** `ViFi/Core/Services/ServiceProtocols.swift` içine (ya da `AuthServicing.swift` gibi kendi dosyasına)
   `AnyObject` protokolü olarak, `async` API ile tanımlayın. Kullanıcıya gösterilecek hatalar `ArchiveError`,
   `AuthError` ya da Türkçe `errorDescription` sağlayan yeni bir `LocalizedError` olmalıdır.
2. **Canlı implementasyon:** `ViFi/Core/Services/` altına ekleyin. Firebase kullanıyorsa yalnızca
   `AppEnvironment.live()` içinde oluşturun. Örnek veri modu Firebase'i hiç yapılandırmaz.
3. **Örnek ve test sürümleri:** Debug örneği `ViFi/Preview Content/MockServices.swift` (`#if DEBUG`), test double'ı
   `ViFiTests/TestDoubles.swift` içine eklenir.
4. **Bağlama:** `AppEnvironment`'a özellik ve `init` parametresi ekleyip `live()` ile `mock()`'u güncelleyin.
5. **Eşzamanlılık:** Ağır işler (JSON, görsel çözme, disk) `@concurrent nonisolated static` fonksiyonlarda yapılır.
   Ana iş parçacığına taşınan modeller `nonisolated` ve `Sendable` olur. Günlükler `Logger.archive`, `Logger.files`
   ya da `Logger.app` ile yazılır.

### Test yazmak

- **Birim testleri:** Swift Testing kullanılır (`import Testing`, `@Test`, `#expect`, `#require`); testler ağa
  çıkmaz. Hazır yardımcılar `TestDoubles.swift` içindedir: `StubArchiveRepository`, `StubAuthService`,
  `StubRequestAuthorizer`, `StubURLProtocol`, `AsyncGate`, `TestClock`, `TemporaryDefaults` ve `Fixture`.
- **Arayüz testleri:** Uygulamayı `-ViFiMockData` ile (giriş akışı için ek olarak `-ViFiSignedOut`) başlatır ve
  erişilebilirlik kimlikleriyle ilerler. Örnek modda doğrulama kodu `111111`'dir.
- **Bildirim test yardımcıları:** `NotificationTestDoubles.swift` (`StubNotificationAdminService`, `SpyDeviceRegistrar`),
  `InboxTestDoubles.swift`, `NotificationPromptTestDoubles.swift`; saat ve `UserDefaults` enjekte edilir (`TemporaryDefaults`,
  `NotificationPromptHistory(now:)`), böylece 30 günlük tekrar-sorma süresi beklemeden test edilir.
- **Kural ve Function testleri:** Her kural değişikliği için `firebase/tests/` altına hem izin verilen hem reddedilen durumu
  kapsayan test eklenir ve `cd firebase && npm test` ile çalıştırılır. Cloud Function handler'ları bağımlılık
  enjeksiyonludur (`db`, `rtdb`, `messaging`, `bucket`, `signImageUrl`, `auth`, `now`): testler onları emulator Firestore/RTDB
  ve sahte FCM ile doğrudan çağırır, Functions emulator'ü gerekmez.
- **Yapılandırılmış sınav testleri:** iOS tarafında `StructuredExamTestDoubles.swift` (`StubExamQuestionReader`, dönüştürme servisi sahtesi); örnek soru verisi
  `SampleExams/sample-questions.json` (yalnız Debug). Sunucu tarafında yapay zekâ **sahte sağlayıcıyla** test edilir (`conversionPipeline.test.mjs`: `getProvider`
  bir sahte döndürür, `pdf` ve `bucket` enjekte edilir); testler Vertex'e, gerçek modele ya da internete çıkmaz ve para harcamaz.

### Proje ayarı veya bağımlılık değiştirmek

Hedef, derleme ayarı, paket ve Info.plist değişiklikleri yalnızca `project.yml` üzerinden yapılır. Ardından
`xcodegen generate` çalıştırılır ve proje derlenir. `ViFi/Resources/Info.plist` üretilen bir dosyadır, elle
düzenlenmez. Entitlement değerleri `ViFi/Resources/ViFi.entitlements` dosyasında düzenlenir (yolu `project.yml`'de
`CODE_SIGN_ENTITLEMENTS` ile tanımlıdır). Paket sürümü değişirse `Package.resolved` commit'lenir.

Bildirim extension'ı (`ViFiNotificationService`) `project.yml`'de ayrı bir `app-extension` hedefidir ve uygulamaya gömülür;
Info.plist'i `info:` bloğundan üretilir, entitlement'ı `ViFiNotificationService/ViFiNotificationService.entitlements`'tadır.
Uygulama ile extension aynı App Group'u taşır; birini değiştirirsen ikisini de değiştir. Extension'a uygulama kodu
yalnızca `project.yml`'de açıkça listelenen, yalnızca Foundation kullanan dosyayla (`NotificationBadgeCounter.swift`)
paylaşılır; extension kodu `nonisolated`'dır. Gizli değerler `Config/Secrets.xcconfig`'e (git-dışı) ve şablonuna
(`Secrets.example.xcconfig`) eklenir; `Config/Base.xcconfig` paylaşılan ayarları ve `#include?` satırını tutar.

### Firebase kuralı değiştirmek

1. `firebase/database.rules.json`, `firebase/firestore.rules` (+ gerekiyorsa `firestore.indexes.json`) veya
   `firebase/storage.rules` dosyasını düzenleyin.
2. Değişikliği kapsayan olumlu ve olumsuz testleri `firebase/tests/` altına ekleyin.
3. `cd firebase && npm test` ile emulator'de doğrulayın.
4. Proje sahibinin onayıyla yayınlayın (komut: [Firebase Güvenlik Kuralları](#firebase-güvenlik-kuralları)).
5. Uygulamayı simülatörde canlı veriyle deneyin: giriş, liste ve sınav açma.

### Bildirim eklemek veya değiştirmek

Sözleşme üç yerde aynı olmalıdır: `firebase/functions/notifications/schema.js` (yetkili), iOS modelleri
(`AppNotification.swift`, `NotificationAdmin.swift`) ve `NotificationPayloadParser.swift`.

1. **Yeni tür, aksiyon tipi, limit ya da alan:** önce `schema.js` (+ `notificationSchema.test.mjs`), sonra iOS modelleri ve
   ayrıştırıcı (+ `NotificationPayloadParserTests`), sonra arayüz (`InboxView` aksiyon düğmesi, composer seçicisi) ve
   gerekiyorsa `firestore.rules` şekil kuralı + testi. Yeni arayüz öğesine `inbox.…` / `notificationComposer.…` kimliği verin.
2. **Yeni gönderim yolu ya da otomatik bildirim:** kaydı `notifications/<id>`'ye yazıp **`deliverNotification`**'a verin
   (yalnızca `status: 'sending'` kaydı teslim eder; yeni bir teslim kodu yazmayın). Otomatik bildirimde deterministik bir
   id kullanıp kaydı `create()` ile yazın (olay iki kez gelirse iki kez gitmesin); handler'ı `notifications/` altına,
   bağımlılık enjeksiyonlu yazıp `index.js`'te bağlayın.
3. **Kampanya ya da sessiz saat davranışı:** kararlar yalnızca sunucuda (`deliveryMode`, `respectsQuietHours`,
   `filterMarketingConsent`) verilir; istemci yalnızca onay tercihini yazar. İstemciye "promo'yu atla" yolu eklemeyin.
4. **Yeni mock/UI test senaryosu:** `LaunchArgument` + `AppEnvironment.mock(arguments:)` tohumlaması; tabloyu
   [Örnek Veriyle Çalıştırma](#örnek-veriyle-çalıştırma) ve `CLAUDE.md`'de güncelleyin.
5. **Yayın:** kural ve Function değişiklikleri canlıya yalnızca proje sahibinin onayıyla çıkar
   ([Yayın önkoşulları](#yayın-önkoşulları)).

### Sınav ekranında içerik göstermek (ekran koruması)

Sınav pikseli gösteren her yüzey ekran koruma kabından geçer; ayrıntılı kurallar `CLAUDE.md` › *Ekran koruması*.

1. **UIKit yüzeyini `CaptureShieldedView` içine alın:** `makeUIView`'da `CaptureShieldedView(content: …)` kurun, `updateUIView`'da
   `uiView.content`'i yerinde güncelleyin (asla yeni bir `content` vermeyin). Görsel için hazır sarmalayıcı `ProtectedImageView`'dır.
   `content` opak olmalı; onu soldurup gösteren karta `.compositingGroup()` ekleyin.
2. **Ekranı `.screenCaptureProtection()` ile sarın** (kayıt / yansıtma örtüsü ve ekran görüntüsü bildirimi). Yeni bir sheet ya da
   tam ekran sunum kökü varsa ona `.appSwitcherCover()` ekleyin; kökteki örtü sunulan ekranlara ulaşmaz.
3. **Yasaklara uyun:** sınav ekranlarında `render(in:)`, `ImageRenderer`, snapshot geçişi, `.drawingGroup()`, `shouldRasterize`,
   `contextMenu(preview:)`, `draggable`, paylaş/yazdır kullanılmaz. Generic `UIView` alt sınıfına açık `deinit {}` yazın ve
   Release'te (`-O`) de derleyin.
4. **Doğrulayın:** `CaptureShieldUITests`'e yüzeyi ekleyin (`-ViFiCaptureShieldSelfTest` ile `verified` beklenir) ve gerekiyorsa
   `XCUIScreen.main.screenshot()` ile sayfanın kart olarak çıktığını örnekleyin. `simctl io screenshot` bayrağı uygulamaz, kanıt
   değildir. Simülatör yalnızca hiyerarşiyi doğrular; gerçek cihazda ekran görüntüsü ve kayıt denemesi şarttır.
5. **Uzaktan anahtar yoktur:** kalkan Release'te hep açıktır, yalnız kendi başına fail-open olur (cihazda kalkan bulunamaz ya da
   `CaptureShieldCrashGuard` devreye girer). Kapatmak yeni bir sürüm gerektirir (App Review 5.6 reddi sonrası karar, 16 Kasım 2026).

### Yapılandırılmış sınavları değiştirmek (4.2.0)

Sözleşme üç yerde aynı olmalıdır: `firebase/functions/conversions/schema.js` (yetkili), iOS modelleri (`ExamQuestion.swift`, `ExamConversion.swift`) ile
ayrıştırıcıları (`ExamQuestionParser`, `ExamConversionParser`, `ExamTitleParser`) ve yerel `STRUCTURED-EXAMS.md` (Android).

1. **Alan, limit, durum ya da id biçimi değişirse:** önce `schema.js` (+ `conversionSchema.test.mjs`), sonra iOS modeli/ayrıştırıcı
   (+ `StructuredExamParserTests`; sınav adı ayrıştırıcıda `ExamTitleParserTests` ile sunucudaki **aynı** vakalar), sonra gerekiyorsa
   `firestore.rules` taslak-düzenleme kuralı + testi, sonra `STRUCTURED-EXAMS.md`. Yayınlanmış sorunun şekli değişiyorsa `QUESTION_SCHEMA_VERSION`
   ve `ExamQuestionParser.supportedSchemaVersion` birlikte yükseltilir (bilinmeyen sürümü okuyan istemci o soruyu atlar).
2. **Soru ekranında içerik göstermek:** her piksel `QuestionContentView` (UIKit) içinde çizilir ve o da `QuestionContentRepresentable` ile
   `CaptureShieldedView`'a konur; SwiftUI `Text`/`Image` ile soru ya da cevap çizmeyin. Yeni bir yüzey için ayrıca
   [Sınav ekranında içerik göstermek](#sınav-ekranında-içerik-göstermek-ekran-koruması) adımları geçerlidir. Formül yalnızca `FormulaText` üzerinden,
   kalkanın içinde çizilir; `MathTextTokenizer` kuralları (Pandoc `$`) değişirse `MathTextTokenizerTests` ve `STRUCTURED-EXAMS.md` güncellenir. SwiftMath
   `exactVersion`'dır: sürümü yükseltmek yerleşimi değiştirir, `FormulaRenderingTests` + gerçek cihazda görsel kontrol gerekir.
3. **Yeni sınav açma yolu:** karar `ExamRouting`'dedir (`format == structured` + `questionCount > 0` + uzaktan anahtar). Yeni bir giriş noktası ekliyorsanız
   (liste, arama, bildirim, son görüntülenenler gibi) bu karardan geçin ve kilit kuralını (`ExamAccessResolver`) atlamayın. Soruları önceden çekmeyin
   (`ArchivePrefetcher` dokunmaz).
4. **Yeni yapay zekâ işlemi ya da callable:** işlem `provider` almalı, varsayılan model eklenmemelidir (K9). Aylık sınır yalnızca `usage.js`'ten geçmelidir; yeni bir
   koşu yolu açıyorsanız `claimJob`/`addUsage` akışını kullanın ve `exams`'e yazan başka bir yayın yolu eklemeyin (tek yol `publishExamConversion`).
   Callable'ı `conversions/admin.js`'e yazıp `index.js`'te bağlayın, `schema.js` `CALLABLES` listesini ve `FirebaseExamConversionService`/`ExamConversionCalls`'ı güncelleyin.
5. **Model kimliği, bölge, fiyat:** yalnızca `providers/config.js`; istem (`prompt.js`) değişirse `PROMPT_VERSION` artırılır.
6. **Yerelde denemek:** `cd firebase && JAVA_HOME=/opt/homebrew/opt/openjdk@21 npm test` tüm hattı (sahte sağlayıcıyla) çalıştırır. Sınav ekranını görmek için
   `-ViFiMockData` (admin ekranları için `-ViFiAdmin`) ile `TOPOLOJİ 1 › 2003 FİNAL` açılır. Geçiş betiğini emulator'de denemek: emulator'ü başlatıp
   `FIRESTORE_EMULATOR_HOST` ayarlı bir kabukta `node scripts/convert-legacy-exams.mjs --provider claude --course <ders-id>` (varsayılan dry-run; emulator'de iş
   kuyruğa verilmez).
7. **Canlı işlem yasağı:** kural/Function yayını, Vertex etkinleştirme, `--apply` ile betik, yalnızca proje sahibinin açık
   onayıyla yapılır; `--apply` gerçek para harcar.

### Sürüm öncesi kontrol listesi

- [ ] `project.yml` içinde `MARKETING_VERSION` ve `CURRENT_PROJECT_VERSION` güncellendi.
- [ ] Birim, arayüz ve kural testleri geçiyor; SwiftLint uyarısı yok.
- [ ] Apple Developer'da *Push Notifications*, *App Attest* ve *App Groups* açık (ana uygulama ve `…ViFi2.NotificationService`
  App ID'leri aynı `group.com.BuyukerYazilim.ViFi2` grubunda), provisioning profilleri yenilendi.
- [ ] Sürüm derlemesi `Config/Secrets.xcconfig` ile (Google Maps anahtarıyla) alındı; anahtar dosyası commit'lenmedi.
- [ ] Bildirim backend'i yayınlandı: Firestore + Storage kuralları, Cloud Functions, IAM rolü, Cloud Scheduler — yeni istemci
  App Store'a gönderilmeden **önce**, cihaz testinden de önce ([Yayın önkoşulları](#yayın-önkoşulları)).
- [ ] Gerçek cihazda bildirim testi: provisional → tam izin, görselli push, rozet, push'a dokunuşla bildirim sayfası.
- [ ] Firebase'de APNs anahtarı yüklü, App Attest kayıtlı, App Check zorunlu.
- [ ] App Store Connect gizlilik etiketi `PrivacyInfo.xcprivacy` ile birebir (Telefon Numarası, Kullanıcı Kimliği vb.); bildirim
  epiği için Google Maps SDK (Crash Data + Performance Data) ve kampanya hedeflemesi ("Developer's Advertising or Marketing"
  amacı) eklendi. Uygulamanın ve bildirim eklentisinin gizlilik manifesti pakette (eklentide App Group `UserDefaults`).
- [ ] 4.1.0 (11) öncesi: App Store gizlilik etiketine reCAPTCHA Enterprise SDK'sının 4 veri türü (Crash Data, Device ID, Performance Data,
  Product Interaction) *App Functionality* amacıyla, kullanıcıya bağlı, takipsiz eklenir (SDK'nın kendi manifesti var).
- [ ] SMS Defense (giriş SMS'i "Error code: 39" çözümü): SDK'lı sürümü yayınla → `minimumVersion` yükselt (Android dahil) →
  Console'da AUDIT (eşik 0,8) → metrik izle → ENFORCE. SDK'sız sürümler kalırken AUDIT bile açılmaz (Firebase iOS ≥ 11.6 SDK'sız istemciyi kilitler). Android ayrı repoda: Auth ≥ 23.1.0 + `com.google.android.recaptcha:recaptcha`
  ≥ 18.5.1. Console test numaraları ve `-ViFiPhoneAuthTesting` reCAPTCHA'yı atlar; gerçek doğrulama gerçek cihazda.
- [ ] Ekran koruması: Debug build'de `-ViFiCaptureShieldSelfTest` liste, sayfalayıcı ve PDF için `verified`; gerçek cihazda
  (en az bir güncel iOS ve bir önceki ana sürüm) donanım ekran görüntüsü (liste, sayfalayıcı yakınlaştırmalı/yakınlaştırmasız, PDF),
  Denetim Merkezi kaydı ve uygulama değiştirici denendi (`SCREEN-CAPTURE-RESEARCH-FABLE.md` Bölüm 9.3). Her iOS betasında ve
  Xcode/SDK değişiminde tekrarlanır. App Store ekran görüntüleri simülatörde `xcrun simctl io booted screenshot` ile alındı
  (bayrağı uygulamaz; kalkanı kapatan bir argüman yok).
- [ ] App Review notunda konum izninin yalnızca admin harita seçicisinde istendiği ve konumun saklanmadığı yazıldı.
- [ ] **App Review notu (her gönderimde, hesap kapatma riski — Guideline 2.3.1 / 2.1):** iki demo hesap verildi: normal kullanıcı
  (Sign-In alanları) **ve** `admin: true` claim'li yönetici (notta), ikisi de Firebase Console test numarası + kod. Numaralar yalnızca App Store
  Connect ve Console'da durur, depoya yazılmaz. Her gizli ya da rolle açılan özellik yoluyla anlatıldı (Hesap › Moderasyon, Hesap › Bildirim
  Gönder ve sonradan eklenen her yeni özellik); "review hesabına görünmez" gibi bir ifade kullanılmaz. Uzaktan ayarlar (`config/appUpdate`,
  `config/rewards`) ve hata gibi görünebilecek davranışlar (ekran koruması kartı, PDF seçim kilidi, bildirim izin
  akışı) açıklandı. What's New bu derlemenin bütün görünür değişikliklerini kesin iddia kullanmadan içeriyor. Göndermeden önce admin
  hesabıyla giriş yapılıp iki admin girişinin göründüğü doğrulandı.
- [ ] **4.2.0 (yapılandırılmış sınavlar):** Android ile **aynı anda** yayın (iOS, Android hazır olana kadar incelemeye gönderilmez); backend (kurallar + indeksler,
  13 callable + kuyruk, Vertex AI + Model Garden'da Claude) yeni istemciden **önce** ve yalnızca sahibin onayıyla yayınlandı; `providers/config.js`'teki `VERIFY`
  değerleri canlı Vertex'te doğrulandı; 1 eski sınavla uçtan uca (geçir → bildirim → incele → yayınla) ve 1 test gönderimiyle iki onaylı akış denendi;
  soru ekranının ekran koruması gerçek cihazda denendi; Google Cloud bütçe uyarısı (Vertex) kuruldu; gizlilik politikasına üçüncü taraf işleyici (Vertex AI)
  notu eklendi, gizlilik manifesti/etiketi gerekiyorsa güncellendi; App Review notunda yapay zekâ içeriği ve admin dönüştürme ekranları anlatıldı (iki demo hesap).
- [ ] [Sürüm Notları](#sürüm-notları) güncellendi.

### Commit kuralları

Başlık `[feat]`, `[fix]` ya da `[chore]` önekiyle kısa tutulur. Gerekirse boş bir satırdan sonra açıklama yazılır.
Test numaraları, debug token'ları, kişisel e-postalar, servis hesabı anahtarları ve `firebase/backups/` içeriği
commit'lenmez; depo herkese açıktır.

## Sürüm Notları

### 4.3.0

Soru ekranında görünüm düzeltmeleri ve şekil büyütme.

> **4.3.0 (14)**: hazırlanıyor, incelemeye gönderilmedi. Yalnız istemci değişikliği; yeni kural, Function ya da veri alanı gerektirmez.

**Yeni**

- Soru şeklini büyüt: şekle (ya da altındaki "Büyüt" yazısına) dokununca şekil tam ekran açılır, iki parmakla ya da çift dokunuşla yakınlaştırılır.
  Bu ekran da sınav içeriği korumasının kapsamındadır; VoiceOver her şekli ayrı bir düğme olarak okur.

**Düzeltilen**

- Birden çok satıra yayılan soru, şık ve çözüm metinlerinin son satırı bazen görünmüyordu (cevap açılınca geri geliyordu).
- Formül içeren kalın yazılar `**` işaretleriyle görünüyordu.
- Formüllerdeki ondalık virgülden sonra boşluk kalıyordu ("4, 39" yerine "4,39").
- Alt satıra geçen uzun formüllerde kesirler birbirine değiyordu.

**App Store "Yenilikler" metni (taslak)**

```
• Soru şekillerini büyüt: şekle dokun, tam ekran aç ve yakınlaştır.
• Bazı soru ve şıklarda son satırın görünmemesi düzeltildi.
• Formüller ve kalın yazılar daha düzgün gösteriliyor.
• Hata düzeltmeleri ve iyileştirmeler.
```

### 4.2.0

Sınavlar artık soru soru açılabiliyor.

> **4.2.0 (13)**: sunucu tarafı 20 Kasım 2026'da canlıya alındı; iOS ve Android 4.2.0 24 Kasım 2026'da aynı anda yayınlandı (K16).

**Yeni**

- Soruları tek tek gör: bazı sınavlar sayfa görseli yerine soru soru açılır. Soru metni, şıklar ve sorunun şekli ayrı ayrı okunur; formüller matematik
  gösterimiyle çizilir.
- **Cevabı Göster:** istediğin soruda cevabı ve adım adım çözümü aç, istemezsen kapalı bırak. Çözümlerin altında bunların yapay zekâ ile hazırlandığını
  belirten bir not yer alır; yapay zekâ hata yapabilir.
- Sınavın kilit kuralı (coin / Premium) değişmedi: soru ekranı da sınavı açabildiğin sürece açılır.
- Yazı boyutuna (Dynamic Type) uyum ve VoiceOver desteği; formüller sesli okunacak düz metinle okunur.
- **Sınava gir:** soru soru hazırlanmış derslerde sınav türü ve kapsam (bu ders / üniversitem / Türkiye geneli) seçip rastgele sorularla çalış.
  Ücretsiz kullanıcıya günde 5 soru, Premium'da sınırsız.
- Satıra sığmayan uzun formüller kelimeler gibi alt satıra geçer.
- Soru içeriği de sınav içeriği korumasının kapsamındadır (ekran görüntüsü / kayıtta sayfa yerine koruma kartı); bu en iyi çaba korumasıdır.
  Gerçek cihazda ekran görüntüsü, ekran kaydı ve uygulama değiştiricide doğrulandı (21 Kasım 2026).
- Henüz soru soru hazırlanmamış sınavlar bugünkü gibi sayfa görünümüyle açılmaya devam eder.
- Son görüntülenenler kartı soru soru açılan sınavı "Sorular" rozetiyle gösterir.

**Yönetici araçları**

- Gönderimleri onaylarken yapay zekâ modelini (Claude ya da Gemini) seç; hazır taslağı orijinal sayfayla yan yana incele, düzenle, soruyu yeniden ürettir ve yayınla.
- Eski sınavları "Yeni yapıya geçir" ile ya da ders/bölüm için toplu olarak soru soru yapıya aktar; bu ayın yapay zekâ harcamasını (aylık 50 $ sınır) gör.
- "Ders eşleme": derslerin ülke geneli ders kimliğini ("Sınava gir" havuzları) yönet.
- Yayındaki bir sorudaki hatayı doğrudan düzelt ya da soruyu yeniden ürettir.

**Değişen**

- Aynı sınavı yeniden yükleyen bir gönderim, sınavı ikinci kopya eklemek yerine yenisiyle değiştirir.
- Gönderimden oluşturulan yeni üniversite/fakülte/bölüm/ders adları arşivin geri kalanı gibi büyük harfle yazılır.
- Güncelleme önerisi uyarısı "Daha Sonra" ile kapatıldığında artık yeniden açılmıyor.
- Eski Realtime Database arşivi ve ona ait kod/kural kaldırıldı (arşiv yalnızca Firestore'da).
- Yeni bağımlılık: SwiftMath 1.7.3 (formül gösterimi). Sunucuda yapay zekâ hattı Vertex AI üzerinden çalışır (üçüncü taraf işleyici olarak gizlilik
  politikasında belirtilir).

**App Store "Yenilikler" metni (taslak)**

```
• Sınavları soru soru incele: bazı sınavlar artık sayfa görseli yerine tek tek sorular hâlinde açılıyor; formüller matematik gösterimiyle.
• Cevabı Göster: istediğin soruda cevabı ve adım adım çözümü aç. Çözümler yapay zekâ ile hazırlanıp incelenmiştir; hata içerebilir.
• Sınava gir: soru soru hazırlanmış derslerde rastgele sorularla çalış (ücretsiz günde 5 soru, Premium'da sınırsız).
• Soru içeriği de sınav içeriği korumasının kapsamında.
• Hata düzeltmeleri ve iyileştirmeler.
```

### 4.1.0

Hedefli bildirim sistemi, sınav içeriği korumasının yeniden yazılması ve giriş SMS'i için reCAPTCHA SMS Defense hazırlığı.
Backend (kurallar + 13 Cloud Function) bu sürümden önce yayınlandı ve 4.0.0 ile geriye uyumludur.

> 4.1.0 (10) 30 Ekim 2026'da incelemeye gönderildi; 8 Kasım 2026'da geri çekilip ekran koruması ve reCAPTCHA SDK'sı eklenerek
> **4.1.0 (11)** olarak yeniden gönderildi. 4.1.0 (10) hiç yayınlanmadı.
> 4.1.0 (11) iki kez Guideline 5.6 ile reddedildi (10 ve 16 Kasım 2026); ekran korumasının uzaktan anahtarı
> (`config/captureProtection/ios`) ve Debug `-ViFiCaptureShieldOff` argümanı kaldırılarak **4.1.0 (12)** olarak yeniden gönderilir.

**Sınav içeriği koruması**

Eski katman (3.0.0–4.0.0) iOS 17 ve sonrasında sınav sayfalarını ekran görüntüsünden fiilen gizlemiyordu: güvenli alanın
yanlış alt görünümüne gömülüydü. Yeni yapı gerçek cihazda doğrulandı (iPhone 14 / iOS 27: ekran görüntüsü ve ekran kaydı).

- `CaptureShield` + `CaptureShieldedView`: liste kartları, tam ekran sayfalayıcı (yakınlaştırma dahil), PDF ve moderasyon
  önizlemesi ekran görüntüsünde ve ekran kaydında sayfa yerine "Sınav içeriği korumalıdır" kartı olarak çıkar.
- PDF'te metin seçimi, kopyalama, paylaşma, sözlükte arama, Bul ve sürükleme kapalı; kaydırma ve yakınlaştırma çalışır.
- Aynı sürüm + iOS'ta üst üste iki çökmede kalkanı kapatan koruma. Uzaktan anahtar ve kalkanı kapatan başlatma argümanı yok (4.1.0 (12)).
- Kayıt / yansıtma örtüsü iki sinyalle (sahne yakalama durumu + ekran bildirimi) ve animasyonsuz çalışır; kalkan çalışırken
  cihazda sayfa görünür kalır, örtü yalnızca kalkan devre dışıyken çıkar. Uygulama değiştirici örtüsü Hesap ve Sınav Ekle
  sayfalarına ve tam ekran sayfalayıcıya da eklendi. `SecureHostingView` kaldırıldı.
- Sürüm notunda "ekran görüntüsü alınamaz" gibi kesin bir iddia kullanılmaz (iPhone Yansıtma engellenemez).

**reCAPTCHA SMS Defense**

- reCAPTCHA Enterprise iOS SDK 18.9.1 (`RecaptchaEnterprise`, `-ObjC`): Firebase Auth telefonla girişte reCAPTCHA belirteci
  gönderir ("Error code: 39": Google'ın dolandırıcılık süzgeci bazı Türk operatör hatlarına doğrulama SMS'ini engelliyordu).
  Uygulama kodu değişmedi; SDK çalışma zamanında bulunur.
- Gizlilik: SDK'nın kendi manifesti var (Crash Data, Device ID, Performance Data, Product Interaction; App Functionality,
  kullanıcıya bağlı, takipsiz); App Store etiketine eklenir.
- **Yayın sonrası:** `config/appUpdate/ios.minimumVersion` → 4.1.0 (Android'in SDK'lı sürümüyle birlikte), ardından Console'da
  SMS Defense AUDIT → ENFORCE. SDK'sız sürümler kalırken AUDIT açılmaz (Firebase iOS ≥ 11.6 onları kilitler).

**Bildirim sistemi**

**Yeni**

- Bildirimleri sunucu gönderir (Cloud Functions): herkese ya da üniversite › fakülte › bölüm segmentine, isteğe bağlı
  cinsiyetle. Admin seçicilerinde yalnızca kayıtlı kullanıcısı olan değerler, kişi sayılarıyla listelenir.
- Bildirim sayfası: genel duyurular ve kişisel bildirimler tek listede; okunmamış sayısı cihazlar arası senkron, ikon
  rozeti okunmamış sayısını gösterir.
- Push'a dokununca (uygulama açık, arka planda ya da kapalı) bildirim sayfası açılır ve bildirim vurgulanır.
- Görselli bildirimler ve aksiyon düğmeleri: *Konuma Git* (Google / Apple Haritalar), *Sınava Git* (arşivin kilit
  kuralıyla), *Premium'a Göz At*, *Sınav Ekle*, *Bağlantıyı Aç*.
- Bildirim izni akışı: ilk açılışta sessiz (provisional) izin, tanıtım turundan sonra iki adım (tam izin, ardından
  kampanya onayı); ret sonrası en erken 30 gün sonra bir kez bağlamsal tekrar; *Hesap › Bildirim Ayarları*.
- Kampanya bildirimleri yalnızca onay verenlere gider (Apple 4.5.4); 22:00–09:00 arası sessiz saatlerde 09:00'a ertelenir.
- Otomatik bildirimler: sınavın onaylandı (+coin), reddedildi (sebebiyle), bölümüne yeni sınav (bölüm başına günde en
  fazla 1), admin'e yeni gönderim (gönderen başına saatte en fazla 3).
- Admin *Bildirim Gönder*: kitle önizlemesi + onay, *Bana test gönder*, zamanlama ve geçerlilik süresi, geçmiş,
  istatistik (açılma / aksiyon) ve iptal; Google Maps + Places konum seçici (cihaz konumuna odak, haritadaki yere
  dokunarak seçim).
- Notification Service Extension (`ViFiNotificationService`): push görselini ekler, rozeti artırır.
- Hesap silindiğinde kişisel veriler sunucuda temizlenir (`onAccountDeleted`).

**Değişen**

- FCM token'ı hesap başına `users/<uid>/devices` altında tutulur; çıkış ve hesap silmeden önce silinir.
- Gizlilik: kampanya hedeflemesi için *Developer's Advertising or Marketing* amacı, App Group gerekçesi (`1C8F.1`);
  bildirim eklentisinin kendi gizlilik manifesti var. App Store etiketine Google Maps SDK'nın Crash + Performance Data'sı
  eklendi.
- Yeni bağımlılık: Google Maps / Places SDK 11.2.0 (yalnızca admin konum seçicisi; anahtar git-dışı
  `Config/Secrets.xcconfig`'te).

**Düzeltilen**

- Push ile gönderilen bildirimlerin bildirim sayfasında görünmemesi: push ve sayfa artık aynı kayıttan beslenir.
- İzin ve kampanya onayı pencerelerinde metnin düğmelerin arkasında kalması.

### 3.0.0

2.x sürümüne göre uygulama baştan yazıldı.

**Yeni**

- Karanlık mod desteği.
- Tüm listelerde Türkçe karakter duyarsız arama.
- Ana sayfada son görüntülenen sınavlar.
- PDF sınavlar artık Safari yerine uygulama içinde, PDFKit ile sayfa göstergesiyle açılıyor.
- Yakınlaştırma ve çift dokunma destekleyen yeni tam ekran görüntüleyici.
- Açılan sınavlar için çevrimdışı önbellek.
- Yeni sürüm bildirimi.
- Dynamic Type, VoiceOver ve iPad için iyileştirilmiş erişilebilirlik.
- Telefon numarasıyla giriş (SMS kodu, yalnızca +90) ve hesap ekranı: çıkış yapma, hesabı silme.
- Firebase App Check (App Attest) ve sıkılaştırılmış Realtime Database / Storage güvenlik kuralları.

**Değişen**

- UIKit / Storyboard tabanlı uygulama SwiftUI ile yeniden yazıldı (MVVM + Observation, Swift 6).
- Sekme çubuğuyla gezinme yerine tek gezinme yığını ve breadcrumb kullanılıyor.
- CocoaPods yerine Swift Package Manager; Xcode projesi XcodeGen ile üretiliyor.
- Firebase 10'dan 12'ye güncellendi; `FirebaseDatabase`, `FirebaseAnalyticsCore`, `FirebaseAuth` ve `FirebaseAppCheck` kullanılıyor.
- Dosyalar Firebase Storage SDK'sı yerine `downloadURL` üzerinden `URLSession` ile indiriliyor; indirme artık `token=` yerine kullanıcının ID belirteci ve App Check belirteciyle yapılıyor.
- Uygulamanın tamamı giriş gerektiriyor; arşiv artık herkese açık değil.
- Minimum sürüm iOS 14'ten iOS 17'ye yükseltildi.

**Kaldırılan**

- Reklamlar, reklam kimliği (IDFA) ve takip izni.
- Kullanılmayan bağımlılıklar: Alamofire, SDWebImage, Firebase Messaging ve Firebase Storage SDK'sı.

**Düzeltilen**

- Listeler yenilenirken eski bir satıra dokunulduğunda oluşan çökmeler.
- iPad'de üst seviye seçilmeden bir sekme açıldığında oluşan çökme.
- Görsel sınava geri dönüldüğünde sayfaların çoğalması.

## Bilinen Durumlar

> [!NOTE]
> **Ekran koruması en iyi çaba korumasıdır.** Koruma iOS'un belgelenmemiş bir iç yapısına dayanır; yeni bir iOS sürümünde
> çalışmazsa sayfa yine gösterilir (fail-open), olay günlüğe yazılır ve kayıt örtüsü devreye girer. iPhone Yansıtma (Mac'ten
> iPhone'u görüntüleme) ve ekranın başka bir cihazla fotoğraflanması engellenemez. Simülatör bayrağı yalnızca
> `XCUIScreen` / `drawHierarchy` yolunda uygular; donanım ekran görüntüsü ve kayıt yalnızca gerçek cihazda doğrulanır.

> [!WARNING]
> **Eski sürümler çalışmaz.** Sıkı güvenlik kuralları yayınlandığında giriş ve App Check içermeyen eski uygulama
> sürümleri arşive erişemez; bu bilinçli bir karardır. Kuralları ve belirteç iptalini yalnızca yeni sürüm
> yayınlandıktan sonra devreye alın.

> [!NOTE]
> **4.2.0 yapılandırılmış sınavların sunucu tarafı canlıda (20 Kasım 2026).** Yeni Firestore/Storage kuralları, indeksler, 13 callable, `processExamConversion`
> kuyruğu ve Vertex AI etkinleştirmesi yayınlandı; istemci 4.2.0 iki platformda 24 Kasım 2026'da yayınlandı. Yapay zekâ çıktısı her taslakta admin
> incelemesinden geçer ve yine de hata içerebilir; soru ekranında bu yüzden kısa bir not gösterilir. Sınav silme, yapılandırılmış verinin
> (sorular, havuzlar, şekiller, iş) sunucuda temizliğine henüz bağlı değildir (açık iş).

> [!NOTE]
> **Bildirim backend'i yeni istemciden önce yayınlandı (30 Ekim 2026).** Firestore/Storage kuralları ve 13 Cloud
> Function canlıda; 4.0.0 istemcisi `all` topic'i ve `announcements` ile çalışmaya devam eder. Önkoşullar ve sıra:
> [Bildirimler › Yayın önkoşulları](#yayın-önkoşulları).

> [!NOTE]
> **Firebase Storage — HTTP 402 (çözüldü).** Proje ücretsiz **Spark** planındayken `appspot.com` uzantılı Storage
> bucket'larına yapılan dosya istekleri `HTTP 402 Payment Required` ile reddediliyordu ve kullanıcıya *"Dosya şu
> anda sunucudan alınamıyor"* mesajı gösteriliyordu (`ArchiveError.fileUnavailable`). Proje **Blaze** (kullandıkça
> öde) planına geçirilerek sorun giderildi; kod değişikliği gerekmedi.
