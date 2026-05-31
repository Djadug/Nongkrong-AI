# 🔍 NONGKRONG.AI — Expert Code Audit & Review Prompt
> Posisi reviewer: **Senior Flutter Engineer + Tech Lead** dengan pengalaman production-grade mobile app  
> Tujuan: Menemukan bug, kelemahan arsitektur, celah keamanan, dan peluang optimasi di seluruh project

---

## 📌 CARA PAKAI

Buka VS Code Copilot Chat (`Ctrl+Shift+I`), ketik `@workspace` di awal setiap prompt agar Copilot membaca **seluruh project**, lalu copy-paste prompt di bawah ini **satu per satu** secara berurutan.

---

---

# ══════════════════════════════════════════
# AUDIT 1 — STATIC ANALYSIS & BUILD CHECK
# ══════════════════════════════════════════

## PROMPT A1 — Dart Analyzer & Dependency Audit

```
@workspace

Kamu adalah Senior Flutter Engineer dengan 8 tahun pengalaman di production app berskala besar.
Lakukan full static analysis pada project ini seperti seorang tech lead yang sedang code review sebelum release.

Jalankan dan interpretasikan hasil dari perintah-perintah berikut, lalu berikan laporan detail:

1. DART ANALYZER:
   Jalankan `flutter analyze` pada seluruh project.
   - Kategorikan setiap issue: ERROR (blocker), WARNING (harus diperbaiki), INFO (nice to fix)
   - Untuk setiap ERROR: tunjukkan file + baris + penjelasan mengapa berbahaya + kode perbaikannya
   - Untuk setiap WARNING: jelaskan dampak di production + cara perbaikan terbaik
   - Jangan hanya list, tapi BERIKAN SOLUSI KODE KONKRET untuk setiap issue

2. PUBSPEC.YAML AUDIT:
   Review pubspec.yaml dan identifikasi:
   - Package yang versinya sudah outdated (bandingkan dengan pub.dev)
   - Package yang memiliki breaking changes di versi terbaru yang perlu diantisipasi
   - Duplikasi fungsionalitas (misalnya: 2 package untuk hal yang sama)
   - Package yang tidak digunakan sama sekali di codebase (dead dependency)
   - Potensi konflik versi antar dependency
   - Missing dependency yang seharusnya ada (misalnya: tidak ada error_handler, tidak ada logging)

3. IMPORT ANALYSIS:
   Cek semua file .dart dan identifikasi:
   - Circular imports yang bisa menyebabkan runtime error
   - Relative imports yang seharusnya absolute (atau sebaliknya)
   - Unused imports di setiap file
   - Import yang menembus layer boundary (misalnya: data layer import dari presentation layer)

4. NULL SAFETY COMPLIANCE:
   - Cek apakah ada penggunaan `!` (force unwrap) yang tidak aman
   - Identifikasi tempat yang seharusnya menggunakan `?` tapi tidak
   - Cari pola `as Type` yang berbahaya tanpa null check
   - Temukan late variable yang berisiko LateInitializationError

Sajikan hasil dalam format tabel per kategori, diurutkan dari severity tertinggi ke terendah.
Di akhir, berikan PRIORITAS PERBAIKAN: 3 hal yang paling mendesak untuk diperbaiki sekarang.
```

---

## PROMPT A2 — Architecture & Layer Violation Check

```
@workspace

Kamu adalah Software Architect dengan spesialisasi Clean Architecture di Flutter.
Audit arsitektur project ini dengan sangat ketat.

1. CLEAN ARCHITECTURE COMPLIANCE:
   Periksa setiap fitur (auth, transaction, budget, squad, ai_insight, fingame, merchant):
   
   a. DEPENDENCY RULE VIOLATION:
      - Apakah ada Domain layer yang import dari Data layer? (FATAL VIOLATION)
      - Apakah ada Domain layer yang import dari Presentation layer? (FATAL VIOLATION)
      - Apakah ada Presentation layer yang bypass domain dan langsung ke Data? (FATAL VIOLATION)
      - Tunjukkan file + baris yang melanggar beserta penjelasan dampaknya
   
   b. ENTITY PURITY:
      - Apakah ada Entity yang mengandung anotasi @JsonSerializable atau sejenisnya? (Entity seharusnya murni Dart object)
      - Apakah ada Entity yang bergantung pada package external selain equatable?
      - Berikan list entity yang tidak murni + cara memperbaikinya
   
   c. USECASE SINGLE RESPONSIBILITY:
      - Apakah ada UseCase yang melakukan lebih dari 1 hal?
      - Apakah ada UseCase yang langsung memanggil multiple repository tanpa alasan yang jelas?
      - Apakah return type UseCase sudah konsisten (selalu Either<Failure, T>)?

2. BLOC PATTERN COMPLIANCE:
   Review semua Bloc/Cubit di seluruh project:
   
   a. Apakah ada business logic di dalam Widget/Page? (seharusnya di Bloc)
   b. Apakah ada Bloc yang melakukan setState atau memanipulasi UI secara langsung?
   c. Apakah semua state bersifat immutable (menggunakan Equatable atau Freezed)?
   d. Apakah ada Event yang bisa di-consolidate (terlalu banyak event untuk hal yang sama)?
   e. Apakah ada state yang redundant atau overlap?
   f. Apakah error handling di Bloc sudah konsisten di semua fitur?
   
   Untuk setiap pelanggaran: tunjukkan kode yang salah + kode yang benar side-by-side.

3. DEPENDENCY INJECTION AUDIT:
   Review setup GetIt/Injectable:
   - Apakah semua dependency sudah terdaftar dengan scope yang benar (singleton vs factory vs lazySingleton)?
   - Apakah ada circular dependency dalam DI graph?
   - Apakah ada class yang masih menggunakan hardcoded instantiation (new SomeClass()) di luar DI?
   - Apakah test dapat mengganti dependency dengan mock secara mudah?

4. REPOSITORY PATTERN:
   - Apakah setiap repository interface di domain memiliki implementasi yang lengkap?
   - Apakah ada method di interface yang tidak diimplementasikan (throw UnimplementedError)?
   - Apakah offline-first strategy sudah diimplementasikan dengan benar?
   - Apakah ada race condition potensial antara local dan remote data source?

Buat laporan dengan format:
✅ BAIK: [hal yang sudah benar]
⚠️ PERLU PERBAIKAN: [hal yang bisa lebih baik]
🚨 CRITICAL: [hal yang harus segera diperbaiki]

Sertakan kode perbaikan untuk setiap poin 🚨 CRITICAL.
```

---

---

# ══════════════════════════════════════════
# AUDIT 2 — SECURITY & DATA SAFETY
# ══════════════════════════════════════════

## PROMPT A3 — Security Vulnerability Assessment

```
@workspace

Kamu adalah Mobile Security Engineer yang spesialis di fintech mobile apps.
Lakukan security audit menyeluruh pada project Nongkrong.AI.
Ini adalah aplikasi keuangan yang menangani data sensitif — standar keamanan harus sangat tinggi.

1. HARDCODED SECRETS SCAN:
   Cari di SELURUH codebase (termasuk file config, .env, dart files):
   - API keys yang hardcoded (Firebase, payment gateway, AI service)
   - Base URLs yang seharusnya di environment variable
   - JWT secrets atau encryption keys
   - Database connection strings
   
   Untuk setiap temuan: tunjukkan lokasi + cara memindahkannya ke flutter_dotenv atau --dart-define

2. SENSITIVE DATA EXPOSURE:
   a. Local Storage Security:
      - Apakah ada data sensitif (token, password, nomor rekening) yang disimpan di SharedPreferences? (HARUS di FlutterSecureStorage)
      - Apakah ada data sensitif yang ditulis ke log/print statement?
      - Apakah Hive database dienkripsi untuk data finansial?
   
   b. Network Security:
      - Apakah semua request menggunakan HTTPS? Adakah HTTP yang slip?
      - Apakah Certificate Pinning sudah diimplementasikan? (Wajib untuk fintech)
      - Apakah ada data sensitif yang dikirim via GET parameter (bukan body)?
      - Apakah response dari API di-log secara penuh? (Bisa expose data user)
   
   c. Memory Security:
      - Apakah password atau PIN pernah disimpan di variable String yang bisa tertinggal di memory?
      - Apakah ada screenshot prevention untuk halaman yang tampilkan data finansial?

3. AUTHENTICATION & AUTHORIZATION:
   - Apakah JWT token di-refresh secara proper sebelum expire?
   - Apakah ada endpoint yang bisa diakses tanpa authentication? (Termasuk di backend)
   - Apakah userId selalu diambil dari server-side token, bukan dari client request body?
   - Apakah ada proteksi terhadap brute force login?
   - Apakah biometric auth fallback ke PIN, bukan langsung bypass auth?

4. FIRESTORE SECURITY RULES:
   Review Firestore security rules (jika ada file firestore.rules):
   - Apakah user bisa membaca data user lain? (FATAL)
   - Apakah user bisa menulis ke koleksi yang bukan miliknya?
   - Apakah ada rule `allow read, write: if true;`? (FATAL - data exposed)
   - Berikan contoh rules yang benar untuk setiap koleksi

5. INPUT VALIDATION & INJECTION:
   - Apakah semua input user divalidasi di client side?
   - Apakah ada query ke Firestore yang menggunakan raw string interpolation dari input user?
   - Apakah amount/nominal finansial divalidasi untuk mencegah negative value atau overflow?
   - Apakah upload gambar (struk OCR) divalidasi tipe dan ukurannya?

6. DEEP LINK & INTENT SECURITY:
   - Apakah squad invite link bisa dieksploitasi untuk join tanpa izin?
   - Apakah deep link handling memvalidasi parameter sebelum diproses?

Berikan CVSS Score (1-10) untuk setiap vulnerability yang ditemukan.
Prioritaskan: Critical (9-10) > High (7-8) > Medium (4-6) > Low (1-3).
Sertakan langkah remediasi yang konkret dan kode implementasinya.
```

---

---

# ══════════════════════════════════════════
# AUDIT 3 — PERFORMA & OPTIMASI
# ══════════════════════════════════════════

## PROMPT A4 — Flutter Performance Deep Dive

```
@workspace

Kamu adalah Flutter Performance Engineer yang pernah mengoptimasi app hingga 60fps stabil di low-end device.
Audit performa project ini secara menyeluruh.

1. BUILD METHOD ANALYSIS:
   Scan seluruh widget tree dan identifikasi:
   
   a. EXPENSIVE REBUILDS:
      - Widget yang rebuild terlalu sering karena parent rebuild
      - setState() yang dipanggil di dalam loop atau stream tanpa debounce
      - BlocBuilder yang wrap terlalu banyak widget (seharusnya granular)
      - InheritedWidget / Provider yang menyebabkan rebuild masif
      
   b. MISSING CONST:
      - Widget yang bisa const tapi tidak diberi keyword const
      - Berapa persen widget di project sudah menggunakan const? (Target: >60%)
      
   c. LAYOUT INEFFICIENCY:
      - Nested Column/Row yang tidak perlu (bisa disederhanakan)
      - Penggunaan Expanded/Flexible yang salah
      - Opacity widget yang wrap banyak children (gunakan FadeTransition)
      - ClipRRect yang nested (sangat expensive)

2. LIST & SCROLL PERFORMANCE:
   - Apakah semua list panjang menggunakan ListView.builder/separated? (Bukan ListView dengan children)
   - Apakah ada ListView di dalam SingleChildScrollView? (Nested scroll — ANTI-PATTERN)
   - Apakah item list menggunakan AutomaticKeepAliveClientMixin dengan benar?
   - Apakah ada GridView yang tidak menggunakan addRepaintBoundaries?
   - Apakah pagination (infinite scroll) sudah diimplementasikan di semua list yang punya banyak data?

3. IMAGE & ASSET PERFORMANCE:
   - Apakah semua network image menggunakan cacheWidth/cacheHeight?
   - Apakah ada Image.network tanpa CachedNetworkImage? (Tidak ada cache = re-download setiap kali)
   - Apakah Lottie animation di-pause ketika off-screen?
   - Apakah asset image di pubspec sudah dikonfigurasi dengan 2x/3x variant?

4. ANIMATION PERFORMANCE:
   - Apakah ada animasi yang menggunakan setState? (Seharusnya AnimationController)
   - Apakah AnimationController sudah di-dispose di dispose() method?
   - Apakah ada Transform.rotate/scale di dalam AnimatedBuilder yang tidak perlu rebuild?
   - Apakah ada Lottie atau kompleks CustomPainter tanpa RepaintBoundary?

5. ASYNC & FUTURE HANDLING:
   - Apakah ada unawaited Future yang di-fire-and-forget tanpa error handling?
   - Apakah ada FutureBuilder yang dipanggil di build method tanpa memoization? (Re-trigger setiap rebuild)
   - Apakah ada StreamController yang tidak di-close di dispose?
   - Apakah ada async operation tanpa timeout? (Bisa hanging forever)

6. MEMORY LEAK DETECTION:
   Identifikasi pattern yang berpotensi memory leak:
   - Listener / subscription yang tidak di-cancel di dispose()
   - Timer yang tidak di-cancel
   - AnimationController tanpa vsync yang tepat
   - GlobalKey yang dibuat di build method (buat baru setiap rebuild)
   - BlocListener / BlocBuilder di luar context yang benar

7. STARTUP TIME:
   - Identifikasi operasi berat yang dilakukan di main() atau app startup
   - Apakah Firebase initialization blocking? (Seharusnya async)
   - Apakah ada heavy computation yang bisa dipindah ke compute() isolate?
   - Apakah ada package yang diinisialisasi di startup tapi jarang dipakai?

Untuk setiap issue, berikan:
📊 IMPACT: Low/Medium/High/Critical
🔧 FIX COMPLEXITY: Easy/Medium/Hard
💻 CODE BEFORE vs CODE AFTER (contoh konkret)
```

---

---

# ══════════════════════════════════════════
# AUDIT 4 — CODE QUALITY & MAINTAINABILITY
# ══════════════════════════════════════════

## PROMPT A5 — Code Quality & Technical Debt

```
@workspace

Kamu adalah Engineering Manager yang sedang mengevaluasi kualitas codebase untuk long-term maintainability.
Lakukan audit code quality secara menyeluruh.

1. DEAD CODE ANALYSIS:
   - Fungsi/method yang didefinisikan tapi tidak pernah dipanggil
   - Widget yang dibuat tapi tidak pernah dirender
   - Variabel yang dideklarasikan tapi tidak digunakan
   - Import yang tidak dipakai
   - Commented-out code yang sudah lama dan tidak relevan
   - Feature flag atau TODO yang sudah expired
   Berikan list lengkap dengan lokasi file + baris.

2. DUPLICATION & DRY VIOLATIONS:
   - Cari kode yang ditulis berulang lebih dari 2 kali (copy-paste code)
   - Widget yang hampir identik di berbagai tempat (kandidat untuk dijadikan reusable component)
   - Logic yang sama diulang di multiple Bloc (kandidat untuk utility function)
   - String yang hardcoded berulang (seharusnya di AppStrings constants)
   - Magic numbers yang tersebar (seharusnya di constants)
   Untuk setiap temuan: tunjukkan cara mengekstraknya menjadi reusable.

3. ERROR HANDLING CONSISTENCY:
   Audit error handling di seluruh app:
   - Apakah ada try-catch yang catch Exception tanpa melakukan apa-apa (silent failure)?
   - Apakah semua network error ditampilkan ke user dengan pesan yang informatif?
   - Apakah ada perbedaan pesan error antara debug dan production mode?
   - Apakah error dari Firestore/API sudah di-map ke domain Failure yang spesifik?
   - Apakah ada generic "Terjadi kesalahan" tanpa context yang cukup untuk debugging?
   - Apakah crash reporting (Crashlytics) sudah dipasang di semua catch block yang kritis?

4. API RESPONSE HANDLING:
   - Apakah semua fromJson bisa crash jika field tidak ada? (Missing null check)
   - Apakah ada asumsi bahwa field tertentu selalu ada tanpa validasi?
   - Apakah pagination response dihandle dengan benar (hasMore, cursor)?
   - Apakah HTTP status code di-handle dengan benar (401, 403, 404, 500)?
   - Apakah ada retry logic untuk network timeout?

5. STATE MANAGEMENT ANTI-PATTERNS:
   - Apakah ada BlocProvider yang terlalu tinggi di tree (menyebabkan rebuild yang tidak perlu)?
   - Apakah ada state yang seharusnya local (pakai StatefulWidget) tapi dipaksa jadi global Bloc?
   - Apakah ada BlocBuilder tanpa buildWhen yang menyebabkan rebuild tidak perlu?
   - Apakah ada multiple Bloc yang state-nya saling bergantung tanpa BlocListener?

6. DOCUMENTATION & READABILITY:
   - Apakah semua public API (method, class) memiliki dartdoc comment?
   - Apakah algoritma kompleks (debt calculation, AI insight generation) memiliki penjelasan yang cukup?
   - Apakah nama variabel dan fungsi sudah self-explanatory?
   - Apakah ada abbreviation yang tidak jelas (misalnya: `mgr`, `tmp`, `x`)?
   - Apakah file panjang (>300 baris) sudah dipecah menjadi file yang lebih kecil?

7. TEST COVERAGE:
   - Jalankan `flutter test --coverage` dan analisis hasilnya
   - Identifikasi file yang coverage-nya 0% (belum pernah ditest sama sekali)
   - Identifikasi logic kritis yang belum ditest (debt algorithm, budget calculation, AI insight parsing)
   - Apakah ada test yang sebenarnya tidak test apa-apa (false positive test)?
   - Berikan rekomendasi 5 test case terpenting yang harus segera dibuat

8. LOCALIZATION & HARDCODED STRING:
   - Scan seluruh UI widget dan cari string Indonesia yang hardcoded di kode
   - Apakah semua string user-facing sudah di AppStrings atau l10n?
   - Apakah format tanggal/angka menggunakan locale-aware formatting?
   - Apakah ada string yang berbeda penulisannya untuk hal yang sama (inkonsistensi)?

Buat laporan dalam format:
TECHNICAL DEBT SCORE: X/100 (berikan nilai jujur)
TOP 10 ISSUES BY PRIORITY: (urutan paling kritis)
ESTIMATED REFACTOR TIME: X hari untuk membersihkan semua issue
QUICK WINS: 5 hal yang bisa diperbaiki dalam <1 jam masing-masing
```

---

---

# ══════════════════════════════════════════
# AUDIT 5 — FITUR KRITIS NONGKRONG.AI
# ══════════════════════════════════════════

## PROMPT A6 — Business Logic & Feature Correctness

```
@workspace

Kamu adalah Lead Developer yang sangat familiar dengan domain fintech dan budgeting apps.
Audit correctness dari semua business logic kritis di Nongkrong.AI.

1. KALKULASI KEUANGAN:
   Verifikasi kebenaran matematika di semua kalkulasi:
   
   a. Budget Progress:
      - Apakah kalkulasi persentase budget terpakai sudah benar? (spent/allocated * 100)
      - Apakah ada potensi division by zero jika allocated = 0?
      - Apakah angka dibulatkan dengan benar? (Rupiah: tidak ada desimal)
      - Apakah ada floating point precision issue? (0.1 + 0.2 ≠ 0.3 dalam floating point)
      - Apakah konversi antara int dan double sudah benar?
   
   b. Squad Debt Minimization Algorithm:
      - Verifikasi algoritma dengan test case manual:
        Input: A bayar 300rb (3 orang), B bayar 150rb (3 orang), C tidak bayar
        Expected: C hutang 150rb ke A, C hutang 50rb ke A (total C hutang: 200rb tidak benar — harus dihitung net)
        Correct expected: A punya net credit 200rb, B punya net credit 50rb, C hutang 250rb
        Transaksi minimal: C bayar 200rb ke A, C bayar 50rb ke B
      - Apakah algoritma handle edge case: 1 orang dalam squad?
      - Apakah algoritma handle jika payer bukan anggota squad?
      - Apakah ada kemungkinan infinite loop?
   
   c. Split Bill Methods:
      - Equal split: jika total 100.001 dibagi 3 orang, siapa dapat Rp lebih?
      - Percentage split: apakah validasi total = 100%?
      - Custom split: apakah validasi total custom = total expense?

2. ONBOARDING AI BUDGET SUGGESTION:
   - Apakah formula budget suggestion sudah sesuai kondisi Indonesia?
   - Jika income = 0, apakah handle gracefully?
   - Jika income sangat kecil (Rp 100.000), apakah allocation masuk akal?
   - Apakah suggestion mempertimbangkan kota domisili (biaya hidup berbeda)?
   - Apakah ada validasi bahwa total allocation = 100% dari income?

3. GAMIFIKASI XP SYSTEM:
   - Apakah ada protection terhadap XP farming? (Misalnya: tambah transaksi 100x sehari)
   - Apakah streak counter reset dengan benar saat melewati tengah malam?
   - Apakah ada edge case: user cari di timezone berbeda (WIB vs WITA vs WIT)?
   - Apakah level up trigger benar? (Level 5 = 5.500 XP, bukan 5.499)
   - Apakah XP bisa negatif? (Jika ada penalti)

4. TRANSACTION DEDUPLICATION:
   - Jika user import SMS dan juga input manual untuk transaksi yang sama, apakah ada deteksi duplikat?
   - Apakah OCR result bisa menyebabkan double-entry?
   - Apakah ada idempotency key pada API create transaction?

5. REAL-TIME SYNC:
   - Apakah ada conflict resolution jika dua anggota squad mengedit data yang sama secara bersamaan?
   - Apakah offline transaction yang disync bisa menimpa data yang lebih baru dari server?
   - Apakah ada optimistic update yang tidak di-rollback jika request gagal?

6. NOTIFICATION LOGIC:
   - Apakah notifikasi "budget hampir habis" bisa spam jika user terus transaksi di 80%?
   - Apakah ada rate limiting untuk notifikasi yang sama?
   - Apakah notifikasi dikirim di waktu yang tepat atau bisa datang tengah malam?
   - Apakah deregistrasi notifikasi berjalan saat user logout?

7. PREMIUM FEATURE GATING:
   - Apakah semua fitur premium benar-benar tidak bisa diakses oleh free user?
   - Apakah ada bypass di UI (tombol tersembunyi yang masih clickable)?
   - Apakah pengecekan premium status dilakukan di server-side, bukan hanya client-side?
   - Apakah ada race condition: premium expire di tengah sesi aktif?

8. DATA CONSISTENCY:
   - Jika user hapus transaksi, apakah budget statistics ter-update?
   - Jika user edit amount transaksi, apakah semua aggregate yang bergantung padanya ikut terupdate?
   - Jika squad expense dihapus setelah sebagian sudah settle, apakah handle correctly?

Untuk setiap bug yang ditemukan:
🐛 BUG DESCRIPTION: [deskripsi jelas]
📍 LOCATION: [file + method + baris]
💣 IMPACT: [apa yang terjadi di production]
✅ FIX: [kode perbaikan]
```

---

---

# ══════════════════════════════════════════
# AUDIT 6 — UI/UX & AKSESIBILITAS
# ══════════════════════════════════════════

## PROMPT A7 — UI Consistency & UX Quality

```
@workspace

Kamu adalah Senior UI Engineer dan UX specialist untuk mobile fintech apps.
Audit kualitas UI/UX seluruh aplikasi Nongkrong.AI.

1. DESIGN SYSTEM CONSISTENCY:
   Cek seluruh UI widget dan identifikasi inkonsistensi:
   
   - Apakah ada hardcoded color (#E94560) di luar AppColors? List semua.
   - Apakah ada hardcoded font size (16.0) di luar AppTypography? List semua.
   - Apakah ada hardcoded padding/margin di luar AppDimensions? List semua.
   - Apakah ada border radius yang berbeda untuk komponen yang seharusnya sama?
   - Apakah warna tombol CTA konsisten di seluruh app? (Ada yang coral red, ada yang lain?)
   - Apakah shadow dan elevation konsisten?
   
   Berikan contoh kode yang tidak konsisten + versi yang sudah diperbaiki.

2. EMPTY STATES:
   Cek SETIAP halaman yang menampilkan list/data:
   - Dashboard (tidak ada transaksi hari ini)
   - Transaction list (belum pernah transaksi)
   - Budget planner (belum buat budget)
   - Squad list (belum punya squad)
   - Challenge list (belum ikut challenge)
   - Merchant list (tidak ada deal tersedia)
   - AI Insight (belum cukup data untuk insight)
   
   Untuk setiap halaman yang TIDAK memiliki empty state:
   - Ini adalah bug UX — berikan kode implementasi empty state yang sesuai

3. LOADING & ERROR STATES:
   - Apakah setiap async operation memiliki loading indicator?
   - Apakah loading indicator blocking seluruh layar atau hanya area yang relevan?
   - Apakah error state memiliki tombol "Coba Lagi"?
   - Apakah pesan error informatif dan dalam Bahasa Indonesia yang baik?
   - Apakah ada skeleton loader (shimmer) sebagai placeholder loading?
   - Apakah retry setelah error berjalan dengan benar?

4. FORM VALIDATION UX:
   - Apakah error message muncul inline di bawah field (bukan dialog)?
   - Apakah validasi real-time (on-change) atau hanya saat submit?
   - Apakah ada panduan format yang jelas sebelum user input? (placeholder atau helper text)
   - Apakah keyboard type sesuai dengan input? (numerik untuk nominal, email untuk email, dll)
   - Apakah form bisa di-submit dengan tombol Enter/Done pada keyboard?
   - Apakah focus otomatis berpindah ke field berikutnya setelah input valid?

5. NAVIGATION & FLOW:
   - Apakah tombol Back selalu ada dan bekerja dengan benar?
   - Apakah tidak ada dead end (halaman yang tidak bisa kembali)?
   - Apakah deep link ke notifikasi membawa ke halaman yang tepat?
   - Apakah ada infinite back stack? (Press back terus-terusan tidak berakhir)
   - Apakah pop-up/modal bisa di-dismiss dengan swipe atau tap outside?

6. RESPONSIVE & DEVICE COMPATIBILITY:
   - Apakah layout tidak overflow di device dengan layar kecil (5 inch, 360dp width)?
   - Apakah layout tidak terlalu tersebar di device layar besar (tablet)?
   - Apakah ada widget yang overflow saat system font size di-set besar?
   - Apakah keyboard muncul dan tidak menutupi input field yang sedang aktif? (Gunakan resizeToAvoidBottomInset)
   - Apakah ada handling untuk notch/cutout di berbagai device?

7. ACCESSIBILITY AUDIT:
   - Apakah semua tombol interaktif memiliki Semantics label?
   - Apakah minimum tap target 44x44dp terpenuhi untuk semua elemen interaktif?
   - Apakah kontras warna teks vs background memenuhi WCAG AA (4.5:1)?
   - Apakah app bisa dioperasikan hanya dengan keyboard (untuk accessibility)?
   - Apakah animasi bisa dinonaktifkan untuk pengguna dengan motion sensitivity?

8. DARK MODE COMPLETENESS:
   - Apakah SEMUA halaman sudah menggunakan warna dari theme, bukan hardcoded?
   - Apakah gambar/ilustrasi ada versi dark mode nya?
   - Apakah dialog, bottom sheet, snackbar juga ikut dark mode?
   - Apakah ada komponen yang terlihat aneh di dark mode (teks hitam di background gelap)?

Berikan SCORE UI/UX: X/100 dengan breakdown per kategori.
List 10 UX issue yang paling berdampak pada user experience dan cara memperbaikinya.
```

---

---

# ══════════════════════════════════════════
# AUDIT 7 — BACKEND & API QUALITY
# ══════════════════════════════════════════

## PROMPT A8 — Backend API & Database Audit

```
@workspace

Kamu adalah Backend Engineer senior dengan pengalaman membangun fintech API yang handle jutaan request.
Audit backend NestJS dan schema database project ini.

1. API DESIGN REVIEW:
   - Apakah naming convention endpoint konsisten? (REST principles: noun bukan verb)
   - Apakah HTTP method sudah tepat? (GET untuk read, POST untuk create, PUT/PATCH untuk update, DELETE untuk hapus)
   - Apakah response format konsisten di semua endpoint? (Ada field: data, message, statusCode)
   - Apakah pagination diimplementasikan di semua list endpoint?
   - Apakah filtering dan sorting tersedia dan efisien?
   - Apakah versioning API ada? (/api/v1/) — penting untuk backward compatibility

2. PRISMA SCHEMA AUDIT:
   Review schema database dan identifikasi:
   
   a. INDEX MISSING:
      - Field yang sering digunakan sebagai filter tanpa index (userId, createdAt, categoryId)
      - Foreign key tanpa index (Prisma tidak otomatis membuat index untuk FK)
      - Composite index yang dibutuhkan (misalnya: [userId, month, year] untuk budget query)
      - Berikan migration SQL untuk menambahkan index yang hilang
   
   b. RELATION DESIGN:
      - Apakah ada N+1 query problem? (Loop query dalam resolver)
      - Apakah relasi sudah menggunakan @relation dengan benar?
      - Apakah cascade delete sudah dikonfigurasi? (Jika user dihapus, data apa yang ikut terhapus?)
      - Apakah ada orphan data yang bisa terjadi?
   
   c. DATA TYPE:
      - Apakah amount finansial menggunakan Float atau Decimal? (HARUS Decimal untuk uang — Float menyebabkan precision error!)
      - Apakah tanggal menggunakan DateTime dengan timezone yang benar?
      - Apakah field yang NOT NULL sudah dikonfigurasi dengan benar?
      - Apakah ada field yang terlalu besar (String tanpa @db.VarChar limit)?

3. SECURITY DI BACKEND:
   - Apakah setiap endpoint memiliki JwtAuthGuard?
   - Apakah userId selalu diambil dari token (req.user.id), BUKAN dari body/params?
   - Apakah ada throttling/rate limiting di endpoint sensitif?
   - Apakah ada helmet middleware untuk security headers?
   - Apakah CORS dikonfigurasi dengan whitelist yang benar?
   - Apakah ada SQL injection protection? (Prisma parameterizes by default, tapi cek raw query)
   - Apakah ada validasi bahwa user hanya bisa akses data miliknya sendiri?

4. ERROR HANDLING DI BACKEND:
   - Apakah ada global exception filter yang menangkap unhandled error?
   - Apakah stack trace tidak ter-expose di production response?
   - Apakah error message sudah localized ke Bahasa Indonesia?
   - Apakah Prisma error (NotFoundError, UniqueConstraintError) ditangkap dengan benar?

5. PERFORMANCE BACKEND:
   - Apakah ada N+1 query yang bisa diganti dengan include/join?
   - Apakah response besar di-paginate dan tidak di-return semuanya?
   - Apakah Redis caching digunakan untuk query yang sering sama? (Stats, leaderboard)
   - Apakah ada database connection pooling yang dikonfigurasi dengan benar?
   - Apakah ada timeout untuk long-running query?

6. LOGGING & MONITORING:
   - Apakah setiap request di-log dengan correlation ID?
   - Apakah error di-log dengan stack trace yang cukup untuk debugging?
   - Apakah sensitive data (token, password) tidak masuk ke log?
   - Apakah ada health check endpoint (/health)?
   - Apakah ada metrics endpoint untuk monitoring?

Buat laporan Backend Health Score: X/100
Identifikasi 5 bug paling kritis yang harus diperbaiki sebelum production launch.
```

---

---

# ══════════════════════════════════════════
# AUDIT 8 — FINAL COMPREHENSIVE REPORT
# ══════════════════════════════════════════

## PROMPT A9 — Master Summary & Action Plan

```
@workspace

Berdasarkan seluruh audit yang sudah dilakukan (A1 hingga A8), buat LAPORAN AUDIT KOMPREHENSIF FINAL.

Kamu berperan sebagai CTO yang memberikan laporan kepada tim development sebelum product launch.
Laporan harus jujur, actionable, dan diprioritaskan dengan benar.

### FORMAT LAPORAN YANG DIBUTUHKAN:

---

## EXECUTIVE SUMMARY
- Overall Project Health Score: X/100
- Launch Readiness: READY / NOT READY / CONDITIONAL READY (dengan kondisinya)
- Ringkasan 3 kalimat tentang kondisi project secara keseluruhan

## CRITICAL ISSUES (MUST FIX BEFORE LAUNCH)
Buat tabel dengan kolom: No | Issue | Lokasi | Impact | Estimasi Fix Time
Hanya masukkan issue yang benar-benar blocker untuk launch.

## HIGH PRIORITY (Fix dalam Sprint 1 setelah launch)
Sama seperti di atas tapi untuk issue penting tapi tidak blocker.

## MEDIUM PRIORITY (Fix dalam Sprint 2-3)
Issue yang memengaruhi kualitas tapi tidak kritikal.

## LOW PRIORITY / TECHNICAL DEBT (Backlog)
Issue kecil yang bisa dicicil nanti.

## STRENGTHS — APA YANG SUDAH BAGUS
Berikan apresiasi yang konkret dan spesifik untuk hal-hal yang sudah diimplementasikan dengan baik.
Ini penting untuk motivasi tim.

## ARCHITECTURE ASSESSMENT
Penilaian singkat (3-5 paragraf) tentang kualitas arsitektur secara keseluruhan:
- Apakah Clean Architecture sudah diimplementasikan dengan benar?
- Apakah pilihan tech stack sudah tepat untuk kebutuhan?
- Apakah codebase siap untuk scale ke 100.000 user?

## SECURITY ASSESSMENT
- Level keamanan saat ini: LOW / MEDIUM / HIGH / PRODUCTION-GRADE
- Top 3 security risk yang harus diatasi
- Apakah siap untuk audit keamanan eksternal?

## PERFORMANCE ASSESSMENT
- Prediksi performa di low-end device (Android Go, 2GB RAM)
- Bottleneck performa utama
- Apakah siap untuk 10.000 concurrent users?

## RECOMMENDED SPRINT PLAN (2 MINGGU SEBELUM LAUNCH):
Buat sprint plan yang realistis:

Sprint 1 (Minggu 1): [list task critical issues]
Sprint 2 (Minggu 2): [list task high priority + final QA]

## CHECKLIST SEBELUM SUBMIT KE APP STORE:
□ [checklist item 1]
□ [checklist item 2]
... (buat checklist yang komprehensif dan spesifik untuk project ini)

## PESAN UNTUK TIM:
Tulis pesan singkat dan memotivasi untuk tim developer (Max 5 kalimat).
Acknowledge kerja keras mereka sambil tetap jujur tentang pekerjaan yang masih ada.

---

Buat laporan ini dalam Bahasa Indonesia yang profesional namun tetap mudah dipahami.
Sertakan estimasi waktu untuk setiap kategori perbaikan agar tim bisa planning dengan baik.
```

---

---

# ══════════════════════════════════════════
# BONUS — PROMPT AUTO-FIX
# ══════════════════════════════════════════

## PROMPT A10 — Auto-Fix Critical Issues

```
@workspace

Sekarang implementasikan perbaikan untuk semua CRITICAL ISSUES yang ditemukan di audit sebelumnya.

Lakukan satu per satu secara berurutan, untuk setiap perbaikan:
1. Tunjukkan kode SEBELUM (masalah apa)
2. Tunjukkan kode SESUDAH (yang sudah diperbaiki)
3. Jelaskan dalam 1-2 kalimat MENGAPA perubahan ini penting
4. Jika ada file baru yang perlu dibuat, buat sekarang
5. Jika ada dependency baru yang dibutuhkan, tambahkan ke pubspec.yaml

Setelah semua critical fix diterapkan:
- Jalankan `flutter analyze` dan pastikan tidak ada ERROR baru
- Jalankan `flutter test` dan pastikan semua test masih passing
- Berikan summary: "X dari Y critical issues berhasil diperbaiki"

Jika ada critical issue yang tidak bisa auto-fix (membutuhkan keputusan arsitektur atau perubahan besar):
- Jelaskan mengapa tidak bisa otomatis diperbaiki
- Berikan panduan langkah-langkah manual yang harus dilakukan developer
- Estimasi berapa lama perbaikan manual tersebut
```

---

---

# 📋 RINGKASAN URUTAN AUDIT

| # | Prompt | Area | Waktu Estimasi |
|---|--------|------|----------------|
| A1 | Static Analysis | Dart analyzer, dependency | 15 menit |
| A2 | Architecture | Clean architecture, BLoC, DI | 20 menit |
| A3 | Security | Vulnerability, data safety | 20 menit |
| A4 | Performance | Flutter rendering, memory | 20 menit |
| A5 | Code Quality | Technical debt, duplication | 15 menit |
| A6 | Business Logic | Kalkulasi, edge cases | 25 menit |
| A7 | UI/UX | Consistency, accessibility | 15 menit |
| A8 | Backend | API, database, security | 20 menit |
| A9 | Final Report | Master summary, sprint plan | 15 menit |
| A10 | Auto-Fix | Implementasi perbaikan | 30-60 menit |

**Total Estimasi: 3-4 jam audit menyeluruh**

---

## ⚡ TIPS AUDIT YANG EFEKTIF

1. **Selalu mulai dengan `@workspace`** — tanpa ini Copilot tidak baca seluruh project
2. **Simpan hasil setiap audit** ke file `.md` terpisah sebelum lanjut ke prompt berikutnya
3. **Jangan langsung fix sambil audit** — selesaikan semua audit dulu, baru fix berdasarkan prioritas
4. **Screenshot error yang muncul** — lebih mudah untuk di-reference saat perbaikan
5. **Buat branch Git baru** sebelum mulai fix: `git checkout -b fix/audit-corrections`
6. **Commit setelah setiap perbaikan**: `git commit -m "fix: [deskripsi singkat dari audit A#]"`
7. **Jalankan test setelah setiap fix**: `flutter test` — jangan tunggu semua fix selesai baru test

---

*Audit prompt ini dibuat untuk project Nongkrong.AI — Smart Budget, Smart Lifestyle*  
*© 2026 Kelompok 2 — Muhammad Syahrur | Limifrohatin Fauzziyah | Nico Djadug Apriliano*
