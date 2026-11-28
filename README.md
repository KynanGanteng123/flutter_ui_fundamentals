# Course Explorer v2 (`flutter_ui_fundamentals`)

Aplikasi Flutter praktikum Pertemuan 6: **State Management & Mobile Application Architecture**.

- **Nama**: Komang Kynan
- **NIM**: 2415051040

## Arsitektur & Arah Dependency

Aliran data dan arah dependency pada aplikasi ini:

`Screens / Widgets -> Provider -> Repository -> Service / Data Source -> JSON Asset`

## Tanggung Jawab Setiap Folder (`lib/`)

- `lib/main.dart`: Entry point aplikasi, konfigurasi `MaterialApp`, dan pemasangan `ChangeNotifierProvider` pada root widget tree.
- `lib/constants/`: Menyimpan konstanta identitas mahasiswa (`studentName`, `studentId`).
- `lib/models/`: Representasi model data terstruktur (`Course`) beserta parsing `fromJson()`.
- `lib/services/`: Akses sumber data teknis (`CourseService` membaca `assets/data/student_data.json` dan melakukan `jsonDecode`). Tidak mengandung widget UI.
- `lib/repositories/`: Lapisan abstraksi sumber data (`CourseRepository`) sebagai penghubung antara `CourseService` dan `CourseProvider`.
- `lib/providers/`: Pengelola shared state dan async state (`CourseProvider` dengan `ChangeNotifier`, `notifyListeners()`, `isLoading`, `error`, `courses`, dan `favorites`). Tidak menyimpan `BuildContext` maupun widget UI.
- `lib/screens/`: Halaman aplikasi (`HomePage`, `CourseDetailPage`, `FavoritesPage`) yang hanya membaca state dari `CourseProvider` dan tidak mengakses `rootBundle` atau `jsonDecode` secara langsung.
- `lib/widgets/`: Komponen UI reusable (`CourseCard`, `IdentityBanner`).
