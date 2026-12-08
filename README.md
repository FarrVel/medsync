# MedSync — Medication Stock & Schedule Management Application

Aplikasi mobile Android berbasis **Flutter (Material Design 3)** dan **SQLite (`medsync.db`)** untuk mengelola stok obat pribadi/keluarga beserta penjadwalan konsumsi obat harian secara terintegrasi.

## Tim Pengembang
1. **Farrel Aryasatya Raharjo** — NRP: `5053251036`
2. **Dzakwan Ghonim Fath'han Mubina** — NRP: `5053251045`

## Fitur Utama & Tantangan Bonus
- **Dashboard Harian (FR-01)**: Progres kepatuhan harian (`%`), kartu peringatan dini stok menipis/habis & mendekati kedaluwarsa (`<= 30 hari`), serta konfirmasi jadwal terdekat.
- **Manajemen Obat & Jadwal (FR-02 s.d. FR-05)**: CRUD lengkap dengan pembeda visual **Badge Golongan Obat** (Hijau: *Obat Bebas*, Biru: *Obat Bebas Terbatas*, Merah `K`: *Obat Keras*), kategori sediaan, aturan pakai, dosis, stok, batas minimum, dan tanggal kedaluwarsa.
- **Konfirmasi Konsumsi & Auto-Deduct Stok (FR-06)**: Status *Belum Diminum / Sudah Diminum / Terlewat* dengan transaksi SQLite atomik yang mengurangi atau mengembalikan stok secara konsisten.
- **Riwayat Konsumsi & Restock Cepat (FR-07)**: Log aktivitas harian/7 hari terakhir beserta tombol penambahan stok ulang.
- **Filter Kombinasi & Pencarian Real-Time (FR-08, FR-09)**: Filter status stok, golongan obat, status jadwal, dan pencarian nama obat secara instan.
- **Grafik Statistik Native (FR-10)**: Visualisasi grafik batang tingkat kepatuhan dan distribusi sisa stok (*Aman / Menipis / Habis*).
- **Material Design 3 Light & Dark Mode (FR-11)**: Pengalih tema langsung dari `AppBar` Dashboard.
- **Notifikasi Lokal Terjadwal (FR-12)**: Pengingat jam minum obat harian berbasis `flutter_local_notifications` dan `timezone`.

## Arsitektur 7-Layer (`lib/`)
```text
lib/
  models/        medicine.dart, schedule.dart, consumption_log.dart
  database/      database_helper.dart
  repositories/  medicine_repository.dart, schedule_repository.dart, log_repository.dart
  providers/     medicine_provider.dart, schedule_provider.dart, theme_provider.dart
  services/      notification_service.dart
  pages/         dashboard_page.dart, add_medicine_page.dart, inventory_page.dart, edit_medicine_page.dart, history_page.dart
  widgets/       medicine_card.dart, schedule_tile.dart, alert_card.dart, drug_category_badge.dart, bar_chart.dart
  main.dart
```

## Cara Menjalankan
```bash
flutter pub get
flutter run
```

## Build Release APK
```bash
flutter build apk --release
```
