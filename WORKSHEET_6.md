# Worksheet 6 - State Management & Mobile Application Architecture

Identitas Mahasiswa:
- **Nama**: Komang Kynan
- **NIM**: 2415051040

## Tahap 1: Identifikasi Local State dan Shared State

| No | State di Course Explorer | Jenis State | Alasan Klasifikasi |
|---|---|---|---|
| 1 | `_isExpanded` (expand/collapse ringkasan course pada `CourseCard`) | **Local State** | Hanya memengaruhi tampilan satu kartu tertentu dan tidak dibutuhkan oleh screen/widget lain. |
| 2 | `_selectedIndex` (tab navigasi aktif `Home`/`Courses`/`Favorites`) | **Local State** | Hanya mengatur perpindahan tampilan pada shell navigasi utama. |
| 3 | `favorites` (daftar kode course favorit) | **Shared State** | Dibutuhkan lintas screen (`HomePage`, `CourseDetailPage`, `FavoritesPage`) dan harus selalu sinkron. |
| 4 | `courses` (daftar data mata kuliah dari JSON) | **Shared State** | Ditampilkan di beberapa screen (`Home`, `Courses`, `Favorites`) sehingga cukup dimuat satu kali sebagai single source of truth. |
| 5 | `isLoading` & `error` (status pemuatan data asinkron) | **Shared State** | Digunakan oleh UI di beberapa tempat untuk menampilkan loading indicator atau pesan error secara konsisten. |

**Pertanyaan Tahap 1:** *Mengapa tidak semua state perlu dikelola Provider?*
**Jawaban:** Karena state yang sifatnya lokal/sementara (seperti expand/collapse kartu, visibility password, atau teks input sementara) hanya digunakan oleh satu widget saja. Memasukkannya ke Provider justru membuat Provider penuh dengan detail UI kecil, menambah boilerplate, dan memicu notifikasi yang tidak diperlukan.

## Tahap 2: Masalah `setState()` Saat Aplikasi Membesar

- **Temuan:** Parameter `favorites` dan callback `onToggleFavorite` harus diteruskan berulang kali dari `CourseExplorerBaselinePage` -> `_HomeSectionWithPropDrilling` / `_CoursesSectionWithPropDrilling` -> `_LocalExpandableCourseTile`, padahal widget perantara sebenarnya tidak memakai `favorites` secara langsung. Selain itu, saat membuka `CourseDetailBaselinePage` lewat `Navigator.push`, halaman detail belum ikut sinkron jika tidak ikut dikirimi state dan callback.

**Pertanyaan Tahap 2:** *Apa yang dimaksud prop drilling pada contoh Anda?*
**Jawaban:** Prop drilling adalah kondisi ketika data state (`favorites`) dan fungsi callback (`onToggleFavorite`) harus dilewatkan melalui constructor widget-widget perantara (`_HomeSectionWithPropDrilling`, `_CoursesSectionWithPropDrilling`) hanya agar bisa sampai ke widget anak yang benar-benar membutuhkannya (`_LocalExpandableCourseTile` atau `_SummaryRow`).

## Tahap 3: Lifting State Up dan Single Source of Truth

- **Temuan:** Dengan memindahkan kepemilikan `_favorites` ke parent terdekat dan mengirim `isFavorite` serta `onFavoriteChanged` ke `_SummaryRow` dan `_CourseCardLifted`, jumlah favorit pada kartu ringkasan dan status ikon hati pada daftar course selalu sinkron karena berasal dari satu sumber kebenaran (*single source of truth*).

## Tahap 4: `ValueNotifier` dan `ValueListenableBuilder`

- **Temuan & Perbandingan dengan `setState()`:**
  - `setState()` memicu `build()` pada seluruh widget `State` pemiliknya beserta anak-anaknya.
  - `ValueNotifier<int>` + `ValueListenableBuilder<int>` hanya membangun ulang bagian kecil di dalam `builder` saat `.value` berubah, cocok untuk satu nilai sederhana tanpa perlu membuat class `ChangeNotifier` terpisah.

## Tahap 5: `ChangeNotifier` dan `notifyListeners()`

- **Implementasi:** Dibuat `lib/providers/course_provider.dart` berisi `CourseProvider extends ChangeNotifier` dengan collection `favorites`, getter `favoriteCount`, method `isFavorite()`, dan `toggleFavorite()` yang memanggil `notifyListeners()` setelah state berubah.

## Tahap 6: Memasang Provider pada Widget Tree

- **Implementasi:** Menambahkan dependency `provider` pada `pubspec.yaml`, menjalankan `flutter pub get`, dan membungkus root widget `MyApp` dengan `ChangeNotifierProvider(create: (_) => CourseProvider(), child: const MyApp())`.

## Tahap 7: `context.watch()`, `context.read()`, dan `Consumer`

- **Implementasi:**
  - `_SummaryRow` memakai `context.watch<CourseProvider>()` untuk menampilkan jumlah favorit dan otomatis rebuild saat state berubah.
  - Tombol ikon favorit memakai `Consumer<CourseProvider>` agar area rebuild terbatas hanya pada `IconButton`, dan callback `onPressed` memakai `context.read<CourseProvider>().toggleFavorite(code)`.

**Pertanyaan Tahap 7:** *Mengapa `onPressed` lebih cocok memakai `read()` daripada `watch()`?*
**Jawaban:** Karena `onPressed` adalah event callback untuk menjalankan aksi, bukan membangun tampilan UI. Memakai `watch()` di dalam callback/event handler tidak diperlukan untuk rebuild widget dan dapat menyebabkan error runtime di Provider (`Tried to listen to a value exposed with provider, from outside of the widget tree`).

## Tahap 8: Membuat Model `Course`

- **Implementasi:** Membuat `lib/models/course.dart` dengan field `code`, `title`, `credits`, `status`, dan `description`, serta `factory Course.fromJson(Map<String, dynamic> json)` untuk menggantikan akses key `Map` langsung di UI.

## Tahap 9: Service / Data Source

- **Implementasi:** Membuat `assets/data/student_data.json`, mendaftarkannya pada `pubspec.yaml`, dan membuat `lib/services/course_service.dart` dengan method `loadCourses()` yang membaca JSON via `rootBundle.loadString()` dan mengembalikan `Future<List<Course>>`.

## Tahap 10: Repository Pattern

- **Implementasi:** Membuat `lib/repositories/course_repository.dart` yang menerima `CourseService` lewat constructor dan menyediakan method `getCourses()`. `CourseProvider` sekarang hanya bergantung pada `CourseRepository`.

**Pertanyaan Tahap 10:** *Apa keuntungan repository jika sumber data minggu depan diganti ke API?*
**Jawaban:** Perubahan hanya perlu dilakukan pada layer `CourseService` (atau implementasi sumber data di dalam `CourseRepository`). `CourseProvider` dan seluruh widget UI tidak perlu diubah karena kontrak API repository (`Future<List<Course>> getCourses()`) tetap sama.

## Tahap 11: Provider untuk Async State

- **Implementasi:** Menambahkan state `courses`, `isLoading`, `error`, dan method `loadCourses()` pada `CourseProvider` untuk menangani siklus Initial -> Loading (`CircularProgressIndicator`) -> Success (list data) / Error (pesan error + tombol Coba Lagi).

## Tahap 12: Refactor Struktur Folder

- **Implementasi:** Memisahkan kode berdasarkan *separation of concerns* ke dalam `lib/constants/`, `lib/models/`, `lib/services/`, `lib/repositories/`, `lib/providers/`, `lib/screens/`, dan `lib/widgets/`.

## Tahap 13: Shared Favorites di Beberapa Screen

- **Implementasi:** Menambahkan `lib/screens/favorites_page.dart` dan tombol/status favorit pada `CourseDetailPage` serta `CourseCard`. Saat favorit diubah di salah satu screen, `HomePage`, `CourseDetailPage`, dan `FavoritesPage` langsung sinkron karena membaca satu `CourseProvider` yang sama.

## Tahap 14: Mini Project Integrasi: Course Explorer v2

- **Implementasi:** Integrasi penuh **Course Explorer v2** dengan identitas `2415051040 • Komang Kynan`, ringkasan `Courses` dan `Favorites`, navigasi responsif (`Home`, `Courses`, `Favorites`), alur data `Provider -> Repository -> Service -> JSON`, serta async state (`loading`, `error`, `success`).

## Tahap 15: Debugging State Management

- **Kasus A (Hapus `notifyListeners()`):** State `favorites` berubah di memori, tetapi `Consumer` dan `context.watch<CourseProvider>()` tidak pernah menerima sinyal perubahan sehingga UI ikon hati dan angka favorit tidak ikut berubah. Setelah `notifyListeners()` dikembalikan, UI langsung ter-update.
- **Kasus B (`BuildContext` di atas `ChangeNotifierProvider`):** Memanggil `context.read<CourseProvider>()` atau `context.watch<CourseProvider>()` menggunakan `context` yang posisinya di atas `ChangeNotifierProvider` memicu `ProviderNotFoundException`. Perbaikannya adalah memanggil Provider dari widget child di bawah `ChangeNotifierProvider` (atau memakai `Builder`).
- **Kasus C (Simulasi Error di `CourseService`):** Menu `Simulasi Error Service` di `AppBar` memanggil `loadCourses(simulateError: true)`. `CourseProvider` menangkap exception ke field `error`, lalu `HomePage` menampilkan pesan error dan tombol `Coba Lagi` untuk memulihkan data.
- **Kasus D (Async + `mounted` check):** Pada `CourseDetailPage._verifyCompletionAsync()`, sebelum memanggil `setState()` setelah `await`, ditambahkan `if (!mounted) return;` agar tidak terjadi error `setState() called after dispose()` jika user keluar dari halaman sebelum proses selesai.

**Pertanyaan Tahap 15:** *Apa langkah pertama Anda ketika data state berubah tetapi UI tidak ikut berubah?*
**Jawaban:** Memeriksa apakah `notifyListeners()` sudah dipanggil setelah state diubah di dalam `ChangeNotifier`, lalu memastikan widget UI membaca state menggunakan `context.watch<T>()` atau `Consumer<T>` (bukan `context.read<T>()` di dalam `build()`) pada `BuildContext` di bawah `ChangeNotifierProvider`.

## Tahap 16: Audit Architecture dan Dependency Direction

- **Hasil Audit:**
  - `lib/screens/` dan `lib/widgets/` **tidak** memanggil `rootBundle` maupun `jsonDecode`.
  - `lib/services/` dan `lib/repositories/` **tidak** mengimpor `material.dart` dan tidak mengandung widget UI.
  - `lib/providers/course_provider.dart` **tidak** menyimpan `BuildContext` sebagai state.
  - Tanggung jawab setiap folder telah didokumentasikan pada `README.md`.

## Tahap 17: Final Git, Log, dan Pengumpulan

- Seluruh tahap (Tahap 0–17) memiliki commit terpisah dan terstruktur di branch `master`.
- Working tree bersih, tidak ada secret/token/keystore/build folder yang ikut ter-commit.

---

## E. Jawaban Pertanyaan Refleksi

1. **Perbedaan local state dan shared state:**
   Local state hanya digunakan oleh satu widget tertentu (misalnya `_isExpanded` pada `CourseCard` atau `_selectedIndex` pada `HomePage`), sedangkan shared state digunakan oleh lebih dari satu widget atau lintas screen (misalnya `favorites`, `courses`, `isLoading`, dan `error` pada `CourseProvider`).
2. **Mengapa `setState()` tetap berguna walaupun memakai Provider:**
   Karena tidak semua state bersifat global; untuk state lokal yang sifatnya UI-only seperti expand/collapse ringkasan kartu atau loading tombol lokal di satu halaman, `setState()` jauh lebih ringkas dan tidak membebani Provider.
3. **Fungsi `notifyListeners()`:**
   Memberi tahu seluruh widget yang mendengarkan (`context.watch` / `Consumer`) bahwa data di dalam `ChangeNotifier` telah berubah sehingga widget tersebut perlu dibangun ulang (*rebuild*).
4. **Perbedaan `context.watch()` dan `context.read()`:**
   `context.watch()` berlangganan (*listen*) terhadap perubahan state dan memicu rebuild widget saat state berubah (dipakai di `build()`), sedangkan `context.read()` hanya mengambil instance Provider tanpa listen dan cocok untuk memanggil aksi di callback seperti `onPressed`.
5. **Arti *single source of truth* pada aplikasi ini:**
   Seluruh screen (`HomePage`, `CourseDetailPage`, `FavoritesPage`) dan `CourseCard` membaca serta mengubah daftar `courses` dan `favorites` dari satu sumber yang sama yaitu `CourseProvider`, sehingga tidak ada salinan state ganda yang bisa tidak sinkron.
6. **Mengapa parsing JSON sebaiknya tidak dilakukan langsung di screen:**
   Agar logika UI tidak tercampur dengan detail teknis sumber data (*data parsing*), kode screen tetap bersih, dan jika format atau sumber data berubah (misalnya ke REST API), screen tidak perlu ikut dimodifikasi.
7. **Fungsi Repository pada arsitektur:**
   Menjadi lapisan abstraksi antara `CourseProvider` dan `CourseService`, sehingga `CourseProvider` cukup memanggil `repository.getCourses()` tanpa peduli apakah datanya berasal dari JSON asset, API, atau database lokal.
8. **Alur data dari JSON hingga tampil sebagai `CourseCard`:**
   `assets/data/student_data.json` dibaca `CourseService.loadCourses()` -> didecode dan diparsing via `Course.fromJson()` -> diteruskan oleh `CourseRepository.getCourses()` -> disimpan di `CourseProvider.courses` lalu memanggil `notifyListeners()` -> `HomePage` membaca `provider.courses` dan menampilkannya ke `CourseCard`.
9. **Keuntungan struktur folder terpisah saat sumber data diganti dari JSON ke API:**
   Perubahan cukup dilakukan pada `CourseService` (dan penyesuaian kecil di `CourseRepository` bila perlu), sementara `CourseProvider`, `screens/`, dan `widgets/` tetap utuh tanpa risiko merusak UI.
10. **Contoh bug state management yang ditemui dan perbaikannya:**
    - Jika `notifyListeners()` lupa dipanggil setelah `favorites` diubah, UI tidak berubah (perbaikan: pastikan `notifyListeners()` selalu dipanggil setelah mutasi state).
    - Pemanggilan `setState()` setelah operasi `await` ketika user sudah menutup halaman dapat memicu error lifecycle (perbaikan: cek `if (!mounted) return;` sebelum `setState()`).
















