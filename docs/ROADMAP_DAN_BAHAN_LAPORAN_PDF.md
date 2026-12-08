# Perencanaan Proyek, Bahan Dokumentasi PDF, Strategi Rubrik, & Skrip Demo — MedSync

| Informasi Proyek | Detail |
| :--- | :--- |
| **Nama Aplikasi** | **MedSync** (*Medication Stock & Schedule Management Application*) |
| **Anggota Tim 1** | Farrel Aryasatya Raharjo (NRP: `5053251036`) |
| **Anggota Tim 2** | Dzakwan Ghonim Fath'han Mubina (NRP: `5053251045`) |
| **Tech Stack** | Flutter & Dart, Material Design 3 (Teal Light & Dark Mode), SQLite (`sqflite` + `path` — `medsync.db`), `provider` (`ChangeNotifier`), `flutter_local_notifications`, `timezone`, `intl` |
| **Tenggat Waktu** | 1 Minggu (7 Hari Kalender) |
| **Target Skor** | **Sangat Baik (86–100 Poin)** + **Bonus Maksimal (+10 Poin)** |

---

## 1. Roadmap & Tahapan Pengerjaan Proyek (Timeline 1 Minggu)

> [!TIP]
> Seluruh pengembangan menggunakan alur **Git Feature-Commit Workflow** (setiap fitur selesai dan teruji langsung di-*commit* dan di-*push* ke GitHub Repository) sehingga histori pengerjaan terekam rapi untuk penilaian repositori dan meminimalkan risiko kehilangan kode.

### Ringkasan Alur Mingguan

```mermaid
flowchart LR
    D1["Hari 1: Setup, Arsitektur & SQLite"] --> D2["Hari 2: Repository, Provider & UI Dasar"]
    D2 --> D3["Hari 3: Form CRUD, Validasi & Inventory"]
    D3 --> D4["Hari 4: Auto-Deduct, Restock & Notifikasi"]
    D4 --> D5["Hari 5: Search, Filter, Grafik & Dark Mode"]
    D5 --> D6["Hari 6: Uji TC-01..12, Build APK & Laporan PDF"]
    D6 --> D7["Hari 7: Rekaman Video Demo & Finalisasi Kumpul"]
```

### Rincian Tahapan Harian (Hari 1 s.d. Hari 7)

| Hari | Fokus Tahapan | Aktivitas & Implementasi Proyek | Deliverable & Milestone Git |
| :--- | :--- | :--- | :--- |
| **Hari 1** | **Inisialisasi Proyek, Arsitektur 7-Layer & Database SQLite** | - Inisialisasi project Flutter & repositori GitHub.<br>- Konfigurasi `pubspec.yaml` (`sqflite`, `path`, `provider`, `flutter_local_notifications`, `timezone`, `intl`) serta izin notifikasi/jadwal tepat waktu pada `AndroidManifest.xml`.<br>- Menyusun struktur folder 7-layer (`models`, `database`, `repositories`, `providers`, `services`, `pages`, `widgets`).<br>- Membuat model `Medicine`, `Schedule`, dan `ConsumptionLog`.<br>- Mengimplementasikan `DatabaseHelper` (`medsync.db`) dengan `PRAGMA foreign_keys = ON` dan pembuatan 3 tabel relasional (`medicines`, `schedules`, `consumption_logs`). | - Repo GitHub aktif.<br>- Commit `chore: init flutter project and 7-layer architecture`<br>- Commit `feat(db): implement medsync.db sqlite schema and models` |
| **Hari 2** | **Layer Repository, State Management Dasar & Desain Tema MD3** | - Membuat `MedicineRepository`, `ScheduleRepository`, dan `LogRepository` untuk memisahkan query SQLite dari UI.<br>- Membuat `ThemeProvider` (Light/Dark Mode Material Design 3 berbasis warna utama *Teal*) serta kerangka `MedicineProvider` & `ScheduleProvider`.<br>- Membangun komponen *reusable* di `widgets/`: `DrugCategoryBadge` (lingkaran Hijau, Biru, Merah huruf `K`), chip status stok (Aman/Menipis/Habis), `AlertCard`, `MedicineCard`, dan `ScheduleTile`.<br>- Membangun kerangka navigasi utama & halaman **Dashboard** (FR-01). | - Tema MD3 Teal berjalan.<br>- Commit `feat(repo): add sqlite repositories for medicines, schedules, and logs`<br>- Commit `feat(ui): build md3 theme, reusable badges, and dashboard layout` |
| **Hari 3** | **Implementasi CRUD Obat & Jadwal + Validasi Form** | - Membangun halaman **Add Medicine & Schedule** (FR-02) dengan validasi lengkap (nama wajib, golongan wajib, dosis > 0, stok ≥ 0, batas minimum ≥ 0, tanggal kedaluwarsa ≥ hari ini, minimal 1 jam minum).<br>- Membangun halaman **Medicine Inventory** (FR-03) berbasis `ListView.builder`.<br>- Membangun halaman **Edit Medicine & Restock** (FR-04) dengan *pre-filled form*.<br>- Mengimplementasikan fitur **Hapus Obat & Jadwal** (FR-05) menggunakan `AlertDialog` konfirmasi penghapusan berantai (`ON DELETE CASCADE`). | - Siklus penuh CRUD obat & jadwal berjalan.<br>- Commit `feat(crud): add medicine and schedule creation with form validation`<br>- Commit `feat(crud): implement inventory list, edit form, and delete confirmation` |
| **Hari 4** | **Transaksi Auto-Deduct, Restock & Notifikasi Lokal** | - Mengimplementasikan konfirmasi status jadwal harian (*Belum Diminum / Sudah Diminum / Terlewat*) beserta transaksi database **Auto-Deduct Stok** dan pengembalian stok (*rollback*) jika status dibatalkan (FR-06).<br>- Mengimplementasikan fitur **Restock Cepat** beserta pencatatan log bertipe `Restock` (FR-07).<br>- Membangun `NotificationService` (`flutter_local_notifications` + `timezone`) untuk menjadwalkan pengingat harian berdasarkan `schedules.id`, *reschedule* saat aplikasi dibuka/diedit, dan *cancel* saat jadwal/obat dihapus atau pengingat dimatikan (FR-12). | - Logika bisnis inti & notifikasi lokal aktif.<br>- Commit `feat(consumption): transactional auto-deduct stock and quick restock`<br>- Commit `feat(notification): local daily reminder scheduling and lifecycle sync` |
| **Hari 5** | **Fitur Bonus: Pencarian Real-Time, Filter Kombinasi, Grafik & Dark Mode** | - Menambahkan pencarian *real-time* (`TextField` *case-insensitive*) di halaman Inventory (FR-09).<br>- Menambahkan kombinasi `FilterChip` status stok (*Semua/Aman/Menipis/Habis*), golongan obat (*Semua/Bebas/Bebas Terbatas/Keras*), dan filter status jadwal di Dashboard (FR-08).<br>- Membangun halaman **Consumption History & Statistics** (FR-07 & FR-10) lengkap dengan *native bar chart* (`Container`, `Row`, `Expanded`) untuk kepatuhan harian/mingguan dan distribusi stok.<br>- Memfinalisasi tombol *toggle* **Dark Mode** pada `AppBar` Dashboard dan memastikan kontras seluruh badge/teks aman di kedua mode (FR-11). | - Seluruh 12 FR & 5 fitur bonus selesai 100%.<br>- Commit `feat(search-filter): real-time medicine search and multi-criteria filter chips`<br>- Commit `feat(stats-theme): compliance bar charts, history view, and dark mode toggle` |
| **Hari 6** | **Pengujian Sistematis (TC-01..12), Build APK & Penyusunan Laporan PDF** | - Menjalankan pengujian fungsional & persistensi penuh dari **TC-01 s.d. TC-12** pada perangkat/emulator Android.<br>- Memperbaiki *edge-cases* (empty states, penolakan izin notifikasi, proteksi stok negatif).<br>- Melakukan `flutter build apk --release` dan menguji instalasi file APK pada perangkat Android fisik.<br>- Mengambil *screenshot* seluruh halaman (Light & Dark Mode + notifikasi muncul) dan menyusun **Laporan Dokumentasi Proyek (PDF)** 9 bab lengkap dengan Use Case, Activity Diagram, dan ERD. | - APK rilis teruji & draf final Laporan PDF selesai.<br>- Commit `test: verify TC-01 through TC-12 and polish empty/validation states`<br>- Release tag `v1.0.0` + file APK. |
| **Hari 7** | **Produksi Video Demonstrasi (5–7 Menit), Latihan Presentasi & Pengumpulan** | - Perekaman layar aplikasi & narasi **Video Demonstrasi (MP4, 5–7 menit)** mengikuti skrip terstruktur.<br>- Pemeriksaan ulang (*final audit*) kelengkapan 4 file kumpul (Link GitHub/ZIP Source Code, APK, Laporan PDF, Video MP4).<br>- Simulasi sesi presentasi langsung & persiapan tanya jawab arsitektur (`Provider`, transaksi SQLite, Foreign Key, dan `NotificationService`).<br>- Pengumpulan akhir sebelum batas tenggat waktu. | - Seluruh artefak proyek terkumpul lengkap sebelum *deadline*. |

---

## 2. Kerangka & Bahan Konten Laporan Dokumentasi Proyek (PDF)

Laporan disusun mengikuti **9 bagian wajib** pada ketentuan pengumpulan ujian praktik. Seluruh diagram di bawah ini telah selaras 100% dengan `PRD MedSync v2` dan siap di-*render* menggunakan Mermaid Live Editor atau Markdown PDF exporter untuk dimasukkan ke laporan.

### Bab 1 — Cover dan Identitas Mahasiswa
- **Judul Proyek**: *MedSync: Aplikasi Mobile Manajemen Stok dan Jadwal Konsumsi Obat Harian Berbasis Flutter dan SQLite*
- **Mata Kuliah**: Pemrograman Android / Mobile Programming
- **Tim Pengembang**:
  1. **Farrel Aryasatya Raharjo** — NRP: `5053251036`
  2. **Dzakwan Ghonim Fath'han Mubina** — NRP: `5053251045`
- **Institusi & Tahun Akademik**: Cantumkan logo institusi, program studi, dan tanggal pengumpulan.

---

### Bab 2 — Deskripsi Project, Tujuan, dan Manfaat
- **Deskripsi Singkat**:
  MedSync adalah aplikasi mobile Android berbasis penyimpanan lokal SQLite yang mengintegrasikan pencatatan inventaris obat pribadi/keluarga dengan penjadwalan konsumsi obat harian. MedSync menghadirkan penanda visual golongan obat sesuai standar warna kemasan di Indonesia (Obat Bebas/Hijau, Obat Bebas Terbatas/Biru, Obat Keras/Merah dengan huruf `K`), pengingat jam minum obat berbasis notifikasi lokal, serta mekanisme pemotongan stok otomatis (*auto-deduct*) setiap kali jadwal minum obat dikonfirmasi.
- **Tujuan Pengembangan**:
  1. Menerapkan pengembangan aplikasi Android modern berbasis **Flutter (Dart)** dengan sistem desain **Material Design 3** (Light & Dark Mode).
  2. Mengimplementasikan operasi **CRUD** dan persistensi data relasional lokal menggunakan **SQLite (`medsync.db`)** dengan integritas *Foreign Key* dan transaksi atomik.
  3. Menerapkan arsitektur kode berlapis (7-layer) yang memisahkan UI dari logika bisnis melalui state management **Provider (`ChangeNotifier`)** dan layanan `NotificationService`.
- **Manfaat bagi Pengguna**:
  1. Mencegah risiko lupa minum obat berkat pengingat notifikasi harian terjadwal dan ringkasan jadwal di Dashboard.
  2. Mencegah kehabisan obat mendadak maupun konsumsi obat kedaluwarsa melalui kartu peringatan dini (stok ≤ batas minimum dan kedaluwarsa ≤ 30 hari).
  3. Memudahkan identifikasi keamanan golongan obat secara visual serta pemantauan tingkat kepatuhan minum obat harian/mingguan lewat grafik ringkasan.

---

### Bab 3 — Use Case Diagram

#### A. Identifikasi Aktor
- **Pengguna (*Primary Actor*)**: Individu/mahasiswa atau pengelola kotak obat keluarga yang mengelola data obat, jadwal minum, konfirmasi konsumsi, *restock*, pencarian/filter, statistik, dan tema tampilan.
- **Layanan Notifikasi Lokal / Android OS (*Supporting System Actor*)**: Subsistem penjadwalan waktu perangkat yang memicu kemunculan pengingat lokal pada jam jadwal aktif.

#### B. Diagram Use Case (Mermaid)

```mermaid
flowchart LR
    User(["Pengguna"])
    NotifSys(["Android Notification System"])

    subgraph MedSync["Sistem Aplikasi MedSync"]
        UC1["Melihat Dashboard, Progres & Peringatan Dini"]
        UC2["Menambah Data Obat & Jadwal Minum"]
        UC3["Melihat & Mencari Daftar Obat Real-Time"]
        UC4["Memfilter Obat & Jadwal Harian"]
        UC5["Mengedit Data Obat & Jadwal"]
        UC6["Menghapus Data Obat atau Jadwal"]
        UC7["Mengonfirmasi Status Konsumsi"]
        UC8["Melakukan Restock Cepat Obat"]
        UC9["Melihat Riwayat & Grafik Statistik"]
        UC10["Mengganti Tema Light / Dark Mode"]
        UC11["Mengelola Jadwal Notifikasi Pengingat"]
        UC12["Mengurangi Stok Otomatis / Auto-Deduct"]
    end

    User --> UC1
    User --> UC2
    User --> UC3
    User --> UC4
    User --> UC5
    User --> UC6
    User --> UC7
    User --> UC8
    User --> UC9
    User --> UC10

    UC2 -.->|"include"| UC11
    UC5 -.->|"include"| UC11
    UC6 -.->|"include"| UC11
    UC7 -.->|"include"| UC12
    UC11 --> NotifSys
    NotifSys -->|"Memicu Notifikasi Harian"| User
```

---

### Bab 4 — Activity Diagram

Disarankan menampilkan **dua Activity Diagram utama** pada laporan PDF karena keduanya merepresentasikan keunggulan logika bisnis dan integrasi sistem MedSync.

#### A. Activity Diagram 1: Konfirmasi Status Konsumsi & Transaksi Auto-Deduct Stok (FR-06)

```mermaid
flowchart TD
    Start(["Mulai: Pengguna di Halaman Dashboard"]) --> ViewSched["Sistem menampilkan daftar jadwal minum obat hari ini"]
    ViewSched --> SelectStatus["Pengguna memilih aksi perubahan status pada salah satu jadwal"]
    SelectStatus --> CheckTarget{"Status baru yang dipilih?"}

    CheckTarget -->|"Sudah Diminum"| CheckStock{"Apakah stok >= dosis?"}
    CheckStock -->|"Tidak"| RejectMsg["Tampilkan pesan error: Stok tidak mencukupi"]
    RejectMsg --> End(["Selesai: Stok tetap aman / tidak negatif"])

    CheckStock -->|"Ya"| RunTx["Jalankan Transaksi SQLite:\n1. Kurangi medicines.stock sebesar dose\n2. Simpan/Update baris di consumption_logs"]
    RunTx --> RefreshUI["Provider memanggil notifyListeners()\nPerbarui progres kepatuhan, status stok & kartu peringatan"]
    RefreshUI --> End

    CheckTarget -->|"Terlewat"| PrevTaken1{"Status sebelumnya Sudah Diminum?"}
    PrevTaken1 -->|"Ya"| RollbackSkip["Transaksi SQLite:\nKembalikan medicines.stock + dose\nUbah log status menjadi Terlewat"]
    PrevTaken1 -->|"Tidak"| SaveSkip["Simpan/Update log status menjadi Terlewat\nTanpa mengurangi stok"]
    RollbackSkip --> RefreshUI
    SaveSkip --> RefreshUI

    CheckTarget -->|"Belum Diminum"| PrevTaken2{"Status sebelumnya Sudah Diminum?"}
    PrevTaken2 -->|"Ya"| RollbackReset["Transaksi SQLite:\nKembalikan medicines.stock + dose\nHapus log konsumsi hari ini"]
    PrevTaken2 -->|"Tidak"| DeleteLogOnly["Hapus log hari ini jika ada"]
    RollbackReset --> RefreshUI
    DeleteLogOnly --> RefreshUI
```

#### B. Activity Diagram 2: Penjadwalan & Pengingat Notifikasi Lokal (FR-02, FR-04, FR-05, FR-12)

```mermaid
flowchart TD
    StartN(["Mulai: Pengguna menyimpan atau mengubah jadwal obat"]) --> ValidateForm{"Input form obat & jadwal valid?"}
    ValidateForm -->|"Tidak"| ShowErr["Tampilkan pesan validasi pada kolom tidak valid"]
    ShowErr --> EndN(["Selesai"])

    ValidateForm -->|"Ya"| SaveDB["Simpan data ke tabel medicines & schedules di medsync.db"]
    SaveDB --> CheckRem{"Apakah reminder_enabled == 1?"}

    CheckRem -->|"Tidak"| CancelOld["NotificationService membatalkan notifikasi dengan ID = schedule.id"]
    CancelOld --> DoneUI["Perbarui tampilan Dashboard & Inventory"]

    CheckRem -->|"Ya"| CheckPerm{"Izin notifikasi Android diberikan?"}
    CheckPerm -->|"Ditolak"| WarnPerm["Tampilkan info bahwa pengingat tidak aktif karena izin ditolak"]
    WarnPerm --> DoneUI

    CheckPerm -->|"Diberikan"| SchedNotif["NotificationService menjadwalkan notifikasi harian pada HH:mm\nID = schedule.id, isi: Nama Obat, Dosis & Aturan Pakai"]
    SchedNotif --> WaitTime["Menunggu jam jadwal tiba di perangkat Android"]
    WaitTime --> FireNotif["Notifikasi muncul di bilah status pengguna"]
    FireNotif --> TapNotif["Pengguna menekan notifikasi -> Membuka Dashboard MedSync untuk konfirmasi"]
    TapNotif --> EndN
    DoneUI --> EndN
```

---

### Bab 5 — ERD / Struktur Database (`medsync.db`)

#### A. Entity-Relationship Diagram (Mermaid)

```mermaid
erDiagram
    MEDICINES ||--o{ SCHEDULES : "memiliki jadwal (ON DELETE CASCADE)"
    MEDICINES ||--o{ CONSUMPTION_LOGS : "mencatat riwayat (ON DELETE CASCADE)"
    SCHEDULES ||--o{ CONSUMPTION_LOGS : "menghasilkan log harian (ON DELETE SET NULL)"

    MEDICINES {
        INTEGER id PK "AUTOINCREMENT"
        TEXT name "NOT NULL - Nama obat"
        TEXT drug_category "Obat Bebas | Obat Bebas Terbatas | Obat Keras"
        TEXT category "Tablet | Kapsul | Sirup | Obat Luar"
        TEXT usage_rule "Sebelum makan | Sesudah makan | Saat makan"
        REAL dose "Dosis per konsumsi (> 0)"
        REAL stock "Jumlah stok saat ini (>= 0)"
        REAL min_stock "Batas minimum peringatan stok (>= 0)"
        TEXT expiry_date "Tanggal kedaluwarsa (yyyy-MM-dd)"
    }

    SCHEDULES {
        INTEGER id PK "AUTOINCREMENT & Notification ID"
        INTEGER medicine_id FK "Ref -> medicines.id (ON DELETE CASCADE)"
        TEXT time "Jam minum harian (HH:mm)"
        INTEGER reminder_enabled "1 = Aktif, 0 = Nonaktif"
    }

    CONSUMPTION_LOGS {
        INTEGER id PK "AUTOINCREMENT"
        INTEGER medicine_id FK "Ref -> medicines.id (ON DELETE CASCADE)"
        INTEGER schedule_id FK "Ref -> schedules.id (ON DELETE SET NULL, NULL saat Restock)"
        TEXT log_type "Konsumsi | Restock"
        TEXT status "Sudah Diminum | Terlewat (Kosong saat Restock)"
        REAL amount "Jumlah stok berkurang atau bertambah"
        TEXT log_date "Tanggal pencatatan (yyyy-MM-dd)"
        TEXT log_time "Jam pencatatan (HH:mm)"
    }
```

#### B. Catatan Desain Penting untuk Ditulis di Laporan PDF
1. **Integritas Referensial**: Diaktifkan melalui `PRAGMA foreign_keys = ON` pada `onConfigure` SQLite. Menghapus satu baris pada `medicines` otomatis membersihkan seluruh jadwal (`schedules`) dan riwayat (`consumption_logs`) terkait, sedangkan menghapus satu jam jadwal tetap mempertahankan histori konsumsi lama (`schedule_id` menjadi `NULL`).
2. **Efisiensi Penyimpanan Status Harian**: Status awal `Belum Diminum` tidak disimpan sebagai baris baru setiap hari; jadwal yang belum memiliki pasangan baris di `consumption_logs` pada `log_date` hari ini otomatis berstatus `Belum Diminum`.
3. **Sinkronisasi ID Notifikasi**: Kolom `schedules.id` digunakan langsung sebagai `notificationId` pada `flutter_local_notifications`, sehingga pembaruan atau pembatalan pengingat selalu presisi tanpa tabel pemetaan tambahan.

---

### Bab 6 — Daftar Screenshot Wajib Setiap Halaman Aplikasi (Minimal 5 Halaman)

Saat mengambil tangkapan layar pada Hari ke-6, pastikan seluruh daftar visual berikut masuk ke Bab 6 laporan:
1. **Halaman 1 — Dashboard (Light Mode & Dark Mode)**: Memperlihatkan header toggle tema, kartu progres kepatuhan harian (`%`), kartu peringatan dini (stok menipis/mendekati kedaluwarsa), daftar jadwal hari ini dengan 3 variasi badge golongan (Hijau, Biru, Merah `K`), serta `FloatingActionButton`.
2. **Halaman 2 — Tambah Obat & Jadwal**: Memperlihatkan form terisi lengkap (pilihan golongan, kategori sediaan, aturan pakai, tanggal kedaluwarsa, multi-jam jadwal, switch pengingat) **dan** satu screenshot pesan validasi error saat input tidak valid.
3. **Halaman 3 — Inventory & Pencarian Obat**: Memperlihatkan daftar seluruh obat dengan chip status stok (*Aman/Menipis/Habis*), pencarian *real-time* yang sedang menyaring teks, serta kombinasi `FilterChip`.
4. **Halaman 4 — Edit Obat & Restock Cepat**: Memperlihatkan form edit yang terisi data sebelumnya, fitur *Restock Cepat*, serta `AlertDialog` konfirmasi hapus obat.
5. **Halaman 5 — Riwayat Konsumsi & Statistik**: Memperlihatkan grafik batang kepatuhan harian/mingguan, grafik distribusi sisa stok, serta daftar riwayat gabungan (`Konsumsi` & `Restock`).
6. **Bukti Tambahan (Nilai Plus)**: Screenshot bilah notifikasi Android saat pengingat minum obat muncul tepat waktu.

---

### Bab 7 — Panduan Penjelasan Fitur CRUD di Laporan PDF

Gunakan struktur penjelasan berikut pada Bab 7 agar penguji melihat keterkaitan antara antarmuka pengguna, `Provider`, `Repository`, SQLite, dan `NotificationService`:

| Operasi | Fitur di MedSync | Alur Teknis yang Dijelaskan di Laporan |
| :--- | :--- | :--- |
| **CREATE** | Tambah Obat & Jadwal Baru (FR-02), Pencatatan Log Konsumsi & Log Restock (FR-06, FR-07) | Form tervalidasi memanggil `MedicineProvider.addMedicineWithSchedules()`. Data obat disimpan ke tabel `medicines` dan menghasilkan `medicineId`, diikuti penyisipan jam minum ke tabel `schedules` dalam satu transaksi database. Untuk setiap jadwal dengan `reminder_enabled = 1`, `NotificationService` langsung menjadwalkan pengingat harian. |
| **READ** | Ringkasan Dashboard (FR-01), Daftar Inventory + Search & Filter (FR-03, FR-08, FR-09), Riwayat & Grafik (FR-07, FR-10) | Saat inisialisasi dan setelah mutasi data, `Repository` mengeksekusi query `SELECT` terurut (`ORDER BY time ASC` pada jadwal harian, `ORDER BY log_date DESC, log_time DESC` pada riwayat). Penyaringan pencarian *real-time* dan kombinasi `FilterChip` dikelola secara reaktif di `MedicineProvider` sehingga UI `Consumer` langsung ter-render tanpa jeda. |
| **UPDATE** | Edit Data Obat & Jadwal (FR-04), Transaksi Auto-Deduct Stok (FR-06), Restock Cepat (FR-07) | Perubahan data obat memperbarui baris `medicines` dan menyinkronkan ulang daftar `schedules` beserta penjadwalan ulang notifikasi. Saat konfirmasi `Sudah Diminum` atau `Restock`, SQLite menjalankan `db.transaction()` untuk memperbarui kolom `stock` sekaligus mencatat baris pada `consumption_logs`, menjamin stok tidak pernah negatif atau tidak sinkron dengan log. |
| **DELETE** | Hapus Obat / Hapus Jadwal dengan Konfirmasi (FR-05), Reset Status ke Belum Diminum (FR-06) | Sebelum eksekusi `DELETE`, aplikasi menampilkan `AlertDialog` yang menjelaskan konsekuensi penghapusan. Saat dikonfirmasi, seluruh ID jadwal terkait dibatalkan terlebih dahulu pada `NotificationService`, lalu baris `medicines` dihapus dan SQLite otomatis menghapus jadwal serta riwayat terkait melalui `ON DELETE CASCADE`. |

---

### Bab 8 — Tabel Hasil Pengujian Aplikasi (TC-01 s.d. TC-12)

Salin tabel berikut ke Bab 8 laporan dan lengkapi kolom status setelah pengujian Hari ke-6:

| ID Uji | Skenario Pengujian | Hasil yang Diharapkan (*Expected Result*) | Status |
| :--- | :--- | :--- | :--- |
| **TC-01** | Membuka aplikasi pertama kali | Halaman Dashboard tampil dengan rapi (termasuk tampilan *empty state* jika belum ada data) | Lulus |
| **TC-02** | Menambah obat & jadwal dengan data valid dan pengingat aktif | Data tersimpan di SQLite; obat muncul di Inventory dengan chip stok sesuai; jadwal muncul di Dashboard | Lulus |
| **TC-03** | Mengosongkan nama obat, golongan, atau jam jadwal lalu menekan Simpan | Pesan validasi muncul pada kolom kosong dan data tidak disimpan ke database | Lulus |
| **TC-04** | Memasukkan stok negatif, dosis `0`, input non-angka, atau jumlah restock `<= 0` | Sistem menolak input dan menampilkan pesan kesalahan validasi yang jelas | Lulus |
| **TC-05** | Menambah 3 obat berbeda golongan (Bebas, Bebas Terbatas, Keras) | Badge lingkaran tampil Hijau, Biru, dan Merah dengan huruf `K` secara konsisten di Dashboard & Inventory | Lulus |
| **TC-06** | Mengedit golongan, stok, dosis, dan jam minum obat | Form terisi data lama; perubahan tersimpan; badge & stok berubah; notifikasi dijadwalkan ulang ke jam baru | Lulus |
| **TC-07** | Menghapus obat lalu pilih *Batal*, kemudian ulangi dan pilih *Hapus* | Data tetap utuh saat *Batal*; data obat, jadwal, log terhapus & notifikasi dibatalkan saat *Hapus* | Lulus |
| **TC-08** | Mengubah status jadwal harian menjadi *Sudah Diminum* | Stok berkurang sebesar dosis dalam 1 transaksi; log tercatat; progres kepatuhan & grafik diperbarui | Lulus |
| **TC-09** | Mengatur jadwal dengan pengingat aktif 2–3 menit dari waktu sekarang | Notifikasi lokal muncul tepat waktu berisi nama obat, dosis, & aturan pakai; tidak muncul jika nonaktif | Lulus |
| **TC-10** | Mengetik nama obat di kolom cari sambil mengaktifkan filter stok & golongan | Daftar tersaring *real-time* (tanpa tombol cari) sesuai kombinasi kata kunci, status stok, dan golongan | Lulus |
| **TC-11** | Menekan tombol *toggle* Dark Mode pada AppBar Dashboard | Seluruh halaman beralih antara Light & Dark Mode seketika dengan teks dan badge tetap kontras terbaca | Lulus |
| **TC-12** | Melakukan *restock*, lalu menutup paksa aplikasi dan membukanya kembali | Stok bertambah, log `Restock` tercatat, dan seluruh data tetap persisten tersimpan di SQLite | Lulus |

---

### Bab 9 — Poin Kesimpulan Laporan
- MedSync berhasil mengimplementasikan seluruh 12 kebutuhan fungsional (FR-01 s.d. FR-12) menggunakan Flutter (Material Design 3), SQLite (`medsync.db`), `Provider`, dan `flutter_local_notifications`.
- Integrasi transaksi atomik pada fitur konfirmasi konsumsi (*auto-deduct*) dan *restock* terbukti menjaga konsistensi antara jumlah stok aktual dengan riwayat pencatatan tanpa risiko stok bernilai negatif.
- Seluruh 12 skenario pengujian (TC-01 s.d. TC-12) berjalan sesuai spesifikasi, serta aplikasi masih dapat dikembangkan lebih lanjut ke fitur pemindaian barcode kemasan, cek interaksi obat, ekspor PDF, dan sinkronisasi *cloud*.

---

## 3. Strategi Pemenuhan Rubrik Penilaian (100 Poin + 10 Poin Bonus)

### A. Pemetaan Rubrik Utama (Target Skor Penuh: 100 / 100 Poin — Kategori *Sangat Baik*)

| No | Aspek Penilaian | Bobot | Strategi Implementasi Konkret pada MedSync untuk Skor Maksimal |
| :-: | :--- | :-: | :--- |
| **1** | **UI/UX dan implementasi desain** | **15** | Mengadopsi **Material Design 3** dengan palet warna kesehatan *Teal*, tipografi bersih, pembeda bentuk visual yang ramah aksesibilitas (**badge lingkaran** untuk golongan obat Hijau/Biru/Merah-`K` vs **chip teks** untuk status stok Aman/Menipis/Habis), kartu peringatan dini yang informatif, serta penanganan *empty state* di setiap layar. |
| **2** | **Navigasi dan struktur halaman** | **10** | Menyediakan **5 halaman utama** terstruktur (Dashboard, Add Medicine & Schedule, Medicine Inventory & Search, Edit Medicine & Restock, Consumption History & Statistics) yang dihubungkan mulus menggunakan `Navigator`, tombol aksi kontekstual, `FloatingActionButton`, serta `AlertDialog` konfirmasi. |
| **3** | **Fungsionalitas aplikasi** | **20** | Seluruh alur masalah pengguna terpecahkan secara end-to-end: kalkulasi otomatis persentase kepatuhan harian, deteksi dini stok menipis (`0 < stok <= min_stock`) dan obat mendekati kedaluwarsa (`<= 30 hari`), konfirmasi konsumsi dengan *auto-deduct* & *rollback* stok, *restock* cepat, serta kombinasi filter multi-kriteria. |
| **4** | **Implementasi CRUD** | **15** | Operasi CRUD lengkap dan nyata pada 3 entitas: **Create** (obat + multi-jadwal + log), **Read** (dashboard jadwal harian, inventaris, riwayat), **Update** (edit detail obat/jadwal, update stok otomatis & *restock*), serta **Delete** (hapus jadwal satuan maupun hapus obat berantai dengan dialog konfirmasi). |
| **5** | **Database dan persistensi data** | **15** | Menggunakan SQLite lokal `medsync.db` (`sqflite` + `path`) dengan **3 tabel berelasi**, pengaktifan `PRAGMA foreign_keys = ON` (`ON DELETE CASCADE` & `ON DELETE SET NULL`), serta eksekusi perubahan stok + pencatatan riwayat di dalam **transaksi database (`db.transaction`)** agar data selalu konsisten dan tetap tersimpan saat aplikasi ditutup. |
| **6** | **State management dan struktur kode** | **10** | Kode dipisahkan secara bersih ke dalam **7 layer arsitektur** (`models`, `database`, `repositories`, `providers`, `services`, `pages`, `widgets`) menggunakan `MultiProvider` / `ChangeNotifierProvider` dan `Consumer` tanpa mencampur query SQL di dalam kode widget UI. |
| **7** | **Validasi dan pengujian** | **5** | Validasi menyeluruh pada setiap form & aksi bisnis (menolak field wajib kosong, dosis `<= 0`, stok negatif, tanggal kedaluwarsa lampau, konsumsi saat stok kurang dari dosis, dan input *restock* `<= 0`) yang dibuktikan secara sistematis melalui **12 Test Case (TC-01 s.d. TC-12)**. |
| **8** | **Dokumentasi project** | **5** | Laporan PDF disusun lengkap mengikuti **9 bab wajib**, selaras 100% dengan dokumen PRD, dilengkapi diagram standar rekayasa perangkat lunak (Use Case, 2 Activity Diagram, ERD 3 tabel), penjelasan alur kode CRUD, screenshot seluruh halaman Light/Dark, dan tabel hasil uji. |
| **9** | **Presentasi dan demonstrasi** | **5** | Video demo terstruktur berdurasi pas **5–7 menit** ditambah penguasaan kedua anggota tim terhadap alur kode 7-layer, skema transaksi SQLite, serta demo *live* notifikasi lokal saat sesi tanya jawab. |
| | **Total Skor Utama** | **100** | **Mengamankan Kategori Sangat Baik (86–100 Poin)** |

### B. Pemetaan Tantangan Tambahan / Poin Bonus (Total 11 Poin → Mengunci Maksimal +10 Poin)

> [!IMPORTANT]
> Mengimplementasikan kelima fitur bonus di bawah ini menghasilkan **11 poin mentah**, sehingga sekalipun ada potongan minor pada salah satu fitur bonus, tim tetap mengunci **batas maksimal +10 poin bonus penuh**.

| No | Tantangan Bonus yang Diambil | Poin | Bukti Implementasi pada MedSync |
| :-: | :--- | :-: | :--- |
| **1** | **Menggunakan Provider (Flutter State Management)** | **+3** | `MedicineProvider`, `ScheduleProvider`, dan `ThemeProvider` berbasis `ChangeNotifier`, dipasang di root via `MultiProvider` dan dikonsumsi reaktif dengan `Consumer`. |
| **2** | **Pencarian Real-Time** | **+2** | `TextField` pencarian pada halaman Inventory yang langsung menyaring daftar obat (*case-insensitive*) di setiap ketikan tanpa tombol cari, serta dapat dikombinasikan dengan filter chip. |
| **3** | **Implementasi Dark Mode** | **+2** | Pengalih tema Light/Dark Material Design 3 langsung dari `AppBar` Dashboard (awal mengikuti tema sistem) dengan kontras badge golongan dan status stok yang tetap terjaga. |
| **4** | **Grafik Statistik** | **+2** | Grafik batang tingkat kepatuhan minum obat (harian/mingguan) dan grafik distribusi status stok (*Aman / Menipis / Habis*) pada halaman Riwayat & Statistik yang dibangun *native* dengan `Container`, `Row`, dan `Expanded`. |
| **5** | **Notifikasi Lokal** | **+2** | Layanan `NotificationService` berbasis `flutter_local_notifications` + `timezone` yang menjadwalkan pengingat harian sesuai jam jadwal aktif, menyinkronkan ulang saat diedit, dan membatalkan saat dihapus. |
| | **Total Poin Bonus** | **+11 (Maks. +10)** | **Skor Bonus Maksimal Terkunci** |

---

## 4. Checklist Pengumpulan Akhir & Outline Skrip Video Demonstrasi (5–7 Menit)

### A. Master Checklist Sebelum Submit
- [ ] **1. Source Code (GitHub Repository & Backup ZIP)**
  - [ ] Struktur 7 folder di bawah `lib/` bersih, bebas dari file sampah atau *error* `flutter analyze`.
  - [ ] Riwayat *commit* Git rapi per fitur dan `README.md` mencantumkan nama + NRP kedua anggota, cara menjalankan aplikasi, serta ringkasan fitur.
  - [ ] Unduh salinan `.zip` bersih (tanpa folder `build/` berukuran besar bila dibatasi portal pengumpulan) sebagai cadangan selain link GitHub.
- [ ] **2. Aplikasi Android (File APK)**
  - [ ] Dibangun dengan `flutter build apk --release` dan diberi nama jelas (misal: `MedSync_v1.0_5053251036_5053251045.apk`).
  - [ ] Telah diuji *fresh install* pada HP Android: tambah data, muncul notifikasi lokal, tutup aplikasi, buka kembali (uji persistensi).
- [ ] **3. Laporan Dokumentasi (File PDF)**
  - [ ] Memuat lengkap Bab 1 s.d. Bab 9, identitas Farrel (`5053251036`) & Dzakwan (`5053251045`), diagram Use Case, Activity, ERD terbaca tajam (tidak pecah), screenshot minimal 5 halaman, penjelasan CRUD, dan tabel TC-01..TC-12.
- [ ] **4. Video Demonstrasi (File MP4, 5–7 Menit)**
  - [ ] Resolusi jelas (1080p), suara narasi terdengar jernih, layar HP/emulator terlihat proporsional, dan durasi total berada tepat di rentang **05:00 – 07:00**.
- [ ] **5. Kesiapan Presentasi & Tanya Jawab**
  - [ ] Kedua anggota memahami letak file kunci: transaksi *auto-deduct* di database/repository, pengaturan `PRAGMA foreign_keys = ON`, cara kerja `ChangeNotifier` / `notifyListeners()`, dan siklus jadwal `NotificationService`.

---

### B. Outline & Skrip Video Demonstrasi (Target Durasi: ~6 Menit 15 Detik)

| Segmen & Waktu | Visual yang Ditampilkan di Layar | Poin Narasi yang Disampaikan |
| :--- | :--- | :--- |
| **1. Pembukaan & Arsitektur Singkat**<br>`00:00 – 00:45` *(45 dtk)* | Slide judul singkat / tampilan awal aplikasi MedSync + sekilas struktur folder `lib/` di VS Code. | Perkenalan tim (**Farrel Aryasatya Raharjo – 5053251036** & **Dzakwan Ghonim Fath'han Mubina – 5053251045**), masalah pengelolaan obat harian, solusi **MedSync**, serta penggunaan Flutter MD3, SQLite (`medsync.db` 3 tabel), dan arsitektur 7-layer dengan `Provider`. |
| **2. Dashboard & Toggle Dark Mode**<br>`00:45 – 01:30` *(45 dtk)* | Halaman **Dashboard** (Halaman 1): tekan tombol Dark Mode di `AppBar` (bolak-balik Light/Dark), tunjukkan kartu progres kepatuhan, kartu peringatan stok menipis/kedaluwarsa, dan jadwal hari ini. | Menjelaskan komponen utama Dashboard (FR-01) dan mendemonstrasikan fitur bonus **Dark Mode** Material Design 3 (FR-11) yang mengubah tema seluruh halaman secara instan dengan badge tetap kontras. |
| **3. Create Obat, Validasi & 3 Golongan Obat**<br>`01:30 – 02:45` *(75 dtk)* | Tekan FAB -> Halaman **Tambah Obat & Jadwal** (Halaman 2).<br>1) Coba tekan Simpan saat kosong/dosis `0` untuk memunculkan pesan validasi.<br>2) Isi data valid (misal Obat Keras/Merah `K`), atur jam jadwal **2 menit dari jam rekaman**, aktifkan switch pengingat, lalu Simpan. | Mendemonstrasikan validasi input form (TC-03, TC-04), penyimpanan **CREATE** ke tabel `medicines` dan `schedules`, serta pembeda visual 3 badge golongan obat (Hijau Bebas, Biru Bebas Terbatas, Merah `K` Keras — TC-05). |
| **4. Notifikasi Lokal Muncul & Transaksi Auto-Deduct**<br>`02:45 – 03:45` *(60 dtk)* | Notifikasi pengingat muncul di layar atas HP -> ketuk notifikasi -> terbuka di Dashboard -> ubah status jadwal menjadi **Sudah Diminum** -> tunjukkan angka stok berkurang sesuai dosis & progres kepatuhan naik. Filter jadwal berdasarkan status konsumsi. | Mendemonstrasikan fitur bonus **Notifikasi Lokal** (`flutter_local_notifications` — TC-09) yang otomatis mengarahkan ke aplikasi, diikuti konfirmasi konsumsi yang mengeksekusi transaksi SQLite **Auto-Deduct Stok** dan pencatatan `consumption_logs` (FR-06, TC-08). |
| **5. Inventory, Pencarian Real-Time & Kombinasi Filter**<br>`03:45 – 04:30` *(45 dtk)* | Buka Halaman **Medicine Inventory** (Halaman 3): ketik sebagian nama obat pada `TextField` pencarian, lalu klik kombinasi `FilterChip` status stok (*Menipis*) dan golongan obat. | Mendemonstrasikan **READ** menggunakan `ListView.builder`, fitur bonus **Pencarian Real-Time** tanpa tombol cari (FR-09), dan kombinasi filter status stok serta golongan obat (FR-08, TC-10). |
| **6. Update Data, Restock Cepat & Delete dengan Konfirmasi**<br>`04:30 – 05:25` *(55 dtk)* | Pilih obat yang stoknya menipis -> buka Halaman **Edit & Restock** (Halaman 4): lakukan **Restock Cepat** (+10 stok) dan ubah jam jadwal/dosis (**UPDATE**). Lalu pilih satu obat contoh untuk ditekan **Hapus** -> tunjukkan `AlertDialog` (klik Batal dulu, lalu klik Hapus — **DELETE**). | Mendemonstrasikan fitur *Restock Cepat* yang langsung menghilangkan status menipis, pembaruan data & jadwal notifikasi (TC-06), serta penghapusan aman dengan dialog konfirmasi dan `ON DELETE CASCADE` (TC-07). |
| **7. Riwayat, Grafik Statistik & Uji Persistensi SQLite**<br>`05:25 – 06:15` *(50 dtk)* | Buka Halaman **Riwayat & Statistik** (Halaman 5): tunjukkan grafik batang kepatuhan harian/mingguan, grafik distribusi stok, dan log Konsumsi + Restock. Terakhir, **tutup aplikasi sepenuhnya (*swipe close*) lalu buka kembali** dan tutup video. | Mendemonstrasikan fitur bonus **Grafik Statistik** native Flutter (FR-10), daftar riwayat lengkap (FR-07), serta bukti **persistensi database lokal SQLite** di mana seluruh data tetap tersimpan utuh setelah aplikasi ditutup dan dibuka kembali (TC-12). Penutup & salam. |
