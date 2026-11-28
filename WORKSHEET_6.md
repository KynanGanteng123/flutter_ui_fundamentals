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
