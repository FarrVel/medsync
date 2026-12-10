# Laporan Dokumentasi Proyek â€” MedSync

**Medication Stock & Schedule Management Application**  
*Aplikasi Mobile Android Manajemen Stok dan Jadwal Konsumsi Obat Harian Berbasis Flutter (Material Design 3) dan Database Lokal SQLite*

| Informasi Proyek | Keterangan |
| :--- | :--- |
| **Anggota Kelompok 1** | **Farrel Aryasatya Raharjo** â€” NRP: `5053251036` |
| **Anggota Kelompok 2** | **Dzakwan Ghonim Fath'han Mubina** â€” NRP: `5053251045` |
| **Framework & Bahasa** | Flutter & Dart (Material Design 3 â€” Light & Dark Mode) |
| **Database Lokal** | SQLite Relasional (`sqflite` + `path` â€” file `medsync.db`) |
| **State Management** | `provider` (`ChangeNotifier` & `Consumer`) |
| **Notifikasi & Utilitas** | `flutter_local_notifications`, `timezone`, `intl` |
| **GitHub Repository** | https://github.com/FarrVel/medsync |

---

## Bab 1 â€” Deskripsi Project, Tujuan, dan Manfaat

### 1.1 Latar Belakang & Deskripsi Project
Pengelolaan obat pribadi maupun kotak obat keluarga secara mandiri sering menghadapi tiga masalah utama: lupa terhadap jam minum obat harian, kehabisan stok obat secara mendadak ketika akan dikonsumsi, serta tidak menyadari obat telah mendekati atau melewati tanggal kedaluwarsa. Selain itu, pengguna sering kesulitan mengenali golongan keamanan obat (*Obat Bebas*, *Obat Bebas Terbatas*, dan *Obat Keras*) karena pencatatan konvensional tidak memiliki indikator visual maupun penghubung otomatis antara jadwal minum dengan sisa stok.

**MedSync** adalah aplikasi mobile Android berbasis database lokal persisten **SQLite (`medsync.db`)** yang mengintegrasikan pencatatan inventaris obat dengan penjadwalan konsumsi harian. Setiap obat dilengkapi **badge lingkaran golongan obat** sesuai standar penandaan di Indonesia (**Hijau** untuk *Obat Bebas*, **Biru** untuk *Obat Bebas Terbatas*, dan **Merah berhuruf `K`** untuk *Obat Keras*), sedangkan kondisi stok ditampilkan melalui **chip berlabel teks** (*Aman*, *Menipis*, *Habis*) agar bentuk visual keduanya mudah dibedakan. Ketika pengguna mengonfirmasi jadwal sebagai *Sudah Diminum*, sistem otomatis mengeksekusi transaksi SQLite untuk memotong stok sebesar dosis (*auto-deduct*) sekaligus menyimpan riwayat konsumsi.

### 1.2 Tujuan Pengembangan
1. Menerapkan pengembangan aplikasi Android modern menggunakan **Flutter (Dart)** dan prinsip **Material Design 3** (*Light Mode* & *Dark Mode*) dengan tipografi *Plus Jakarta Sans*.
2. Mengimplementasikan operasi **CRUD**, pencarian *real-time*, dan kombinasi filter pada database lokal relasional **SQLite** dengan integritas *Foreign Key* dan transaksi atomik.
3. Menerapkan arsitektur kode berlapis (*7-layer architecture*) menggunakan state management **Provider (`ChangeNotifier`)** untuk memisahkan tampilan UI dari logika bisnis dan akses database.
4. Mengintegrasikan pengingat harian berbasis notifikasi lokal terjadwal (`flutter_local_notifications` + `timezone`) serta visualisasi grafik kepatuhan *native* Flutter.

### 1.3 Manfaat Aplikasi
1. **Kedisiplinan Minum Obat**: Mencegah lupa minum obat lewat notifikasi harian terjadwal dan ringkasan persentase kepatuhan di Dashboard.
2. **Peringatan Dini Stok & Kedaluwarsa**: Memberi peringatan otomatis pada Dashboard ketika stok obat menipis (`stok <= batas minimum`) atau mendekati kedaluwarsa (`<= 30 hari`).
3. **Pengenalan Keamanan Golongan Obat**: Memudahkan identifikasi sekilas antara obat bebas, bebas terbatas, dan obat keras.
4. **Pemantauan Kepatuhan Terukur**: Menyediakan riwayat konsumsi dan *restock* lengkap beserta grafik batang kepatuhan harian/7 hari terakhir dan distribusi status stok.

### 1.4 Struktur Arsitektur 7-Layer (`lib/`)
```text
lib/
 â”œâ”€â”€ models/        medicine.dart, schedule.dart, consumption_log.dart
 â”œâ”€â”€ database/      database_helper.dart (medsync.db & PRAGMA foreign_keys = ON)
 â”œâ”€â”€ repositories/  medicine_repository.dart, schedule_repository.dart, log_repository.dart
 â”œâ”€â”€ providers/     medicine_provider.dart, schedule_provider.dart, theme_provider.dart
 â”œâ”€â”€ services/      notification_service.dart
 â”œâ”€â”€ pages/         dashboard_page.dart, add_medicine_page.dart, inventory_page.dart,
 â”‚                  edit_medicine_page.dart, history_page.dart
 â”œâ”€â”€ widgets/       drug_category_badge.dart, alert_card.dart, schedule_tile.dart,
 â”‚                  medicine_card.dart, bar_chart.dart, medsync_bottom_nav.dart
 â””â”€â”€ main.dart
```

---

## Bab 2 â€” Use Case Diagram

### 2.1 Identifikasi Aktor
- **Pengguna (*Primary Actor*)**: Mahasiswa, individu, atau pengelola obat keluarga yang mengelola data obat, jadwal minum, konfirmasi konsumsi, *restock*, pencarian, filter, riwayat/statistik, dan tema tampilan.
- **Android Notification System (*Supporting Actor*)**: Subsistem sistem operasi Android yang memicu kemunculan pengingat lokal sesuai jam jadwal aktif.

### 2.2 Diagram Use Case

```mermaid
flowchart LR
    User(["Pengguna"])
    Notif(["Android Notification System"])

    subgraph MedSync["Sistem Aplikasi MedSync"]
        UC01["UC-01: Melihat Dashboard, Progres & Peringatan Dini"]
        UC02["UC-02: Menambah Data Obat & Jadwal Minum"]
        UC03["UC-03: Melihat & Mencari Obat Real-Time"]
        UC04["UC-04: Memfilter Obat & Jadwal Harian"]
        UC05["UC-05: Mengedit Data Obat & Jadwal"]
        UC06["UC-06: Menghapus Data Obat atau Jadwal"]
        UC07["UC-07: Mengonfirmasi Status Konsumsi"]
        UC08["UC-08: Melakukan Restock Cepat Obat"]
        UC09["UC-09: Melihat Riwayat & Grafik Statistik"]
        UC10["UC-10: Mengganti Tema Light / Dark Mode"]
        UC11["UC-11: Mengelola Jadwal Notifikasi Pengingat"]
        UC12["UC-12: Mengurangi Stok Otomatis / Auto-Deduct"]
    end

    User --> UC01
    User --> UC02
    User --> UC03
    User --> UC04
    User --> UC05
    User --> UC06
    User --> UC07
    User --> UC08
    User --> UC09
    User --> UC10

    UC02 -.->|"include"| UC11
    UC05 -.->|"include"| UC11
    UC06 -.->|"include"| UC11
    UC07 -.->|"include"| UC12
    UC11 --> Notif
    Notif -->|"Memicu Notifikasi Harian"| User
```

### 2.3 Deskripsi Use Case
| Kode | Nama Use Case | Deskripsi Fungsional |
| :--- | :--- | :--- |
| **UC-01** | Melihat Dashboard & Peringatan | Menampilkan progres kepatuhan hari ini (`%`), kartu peringatan stok menipis/kedaluwarsa, dan jadwal harian (FR-01). |
| **UC-02** | Menambah Obat & Jadwal | Memvalidasi input obat baru beserta satu/lebih jam minum harian dan menyimpannya ke SQLite (FR-02). |
| **UC-03** | Mencari Obat Real-Time | Menampilkan daftar seluruh obat (FR-03) dan menyaring berdasarkan nama secara instan saat mengetik (FR-09). |
| **UC-04** | Memfilter Obat & Jadwal | Menyaring obat berdasarkan kombinasi status stok dan golongan obat, serta jadwal berdasarkan status konsumsi (FR-08). |
| **UC-05** | Mengedit Obat & Jadwal | Memperbarui detail obat dan jam jadwal tanpa menghapus histori konsumsi yang sudah tercatat (FR-04). |
| **UC-06** | Menghapus Obat / Jadwal | Menampilkan `AlertDialog` konfirmasi sebelum menghapus jadwal satuan atau menghapus obat secara berantai (FR-05). |
| **UC-07** | Konfirmasi Status Konsumsi | Mengubah status jadwal harian antara *Belum Diminum*, *Sudah Diminum*, atau *Terlewat* (FR-06). |
| **UC-08** | Restock Cepat Obat | Menambah stok pembelian ulang secara cepat dan mencatat log bertipe `Restock` (FR-07). |
| **UC-09** | Riwayat & Grafik Statistik | Menampilkan log harian/7 hari terakhir beserta grafik kepatuhan dan distribusi status stok (FR-07, FR-10). |
| **UC-10** | Mengganti Tema Tampilan | Mengalihkan tema aplikasi antara *Light Mode* dan *Dark Mode* secara instan (FR-11). |
| **UC-11** | Mengelola Pengingat Lokal | Menjadwalkan, memperbarui, atau membatalkan notifikasi lokal harian sesuai atribut `reminder_enabled` (FR-12). |
| **UC-12** | Auto-Deduct & Rollback Stok | Memotong stok sebesar dosis saat *Sudah Diminum* dan mengembalikan stok saat status dibatalkan (FR-06). |

---

## Bab 3 â€” Activity Diagram

### 3.1 Activity Diagram Konfirmasi Konsumsi & Auto-Deduct Stok (FR-06)

```mermaid
flowchart TD
    Start(["Mulai: Pengguna di Halaman Dashboard"]) --> ShowList["Sistem menampilkan daftar jadwal minum obat hari ini"]
    ShowList --> PickStatus["Pengguna memilih status baru pada kartu jadwal"]
    PickStatus --> CheckNew{"Status baru yang dipilih?"}

    CheckNew -->|"Sudah Diminum"| CheckStock{"Apakah stock >= dose?"}
    CheckStock -->|"Tidak"| ErrStock["Tolak aksi dan tampilkan pesan stok tidak mencukupi"]
    ErrStock --> EndNode(["Selesai: Stok tetap aman / tidak negatif"])

    CheckStock -->|"Ya"| TxTake["Transaksi SQLite: kurangi stock sebesar dose dan simpan log konsumsi"]
    TxTake --> Refresh["Provider notifyListeners: perbarui kepatuhan, chip stok, dan peringatan"]
    Refresh --> EndNode

    CheckNew -->|"Terlewat"| WasTaken1{"Sebelumnya Sudah Diminum?"}
    WasTaken1 -->|"Ya"| TxRefundSkip["Transaksi SQLite: kembalikan stock + dose dan ubah log menjadi Terlewat"]
    WasTaken1 -->|"Tidak"| SaveSkip["Simpan log status Terlewat tanpa mengurangi stok"]
    TxRefundSkip --> Refresh
    SaveSkip --> Refresh

    CheckNew -->|"Belum Diminum"| WasTaken2{"Sebelumnya Sudah Diminum?"}
    WasTaken2 -->|"Ya"| TxRefundReset["Transaksi SQLite: kembalikan stock + dose dan hapus log hari ini"]
    WasTaken2 -->|"Tidak"| DelLog["Hapus baris log hari ini bila ada"]
    TxRefundReset --> Refresh
    DelLog --> Refresh
```

### 3.2 Activity Diagram Tambah/Edit Jadwal & Pengingat Notifikasi Lokal (FR-02, FR-04, FR-12)

```mermaid
flowchart TD
    StartN(["Mulai: Pengguna mengisi form Tambah atau Edit Obat"]) --> Submit["Pengguna menekan tombol Simpan"]
    Submit --> Valid{"Seluruh field dan minimal 1 jam jadwal valid?"}
    Valid -->|"Tidak"| ShowErr["Tampilkan pesan validasi pada kolom tidak valid"]
    ShowErr --> EndN(["Selesai"])

    Valid -->|"Ya"| SaveTx["Transaksi SQLite: simpan data ke tabel medicines dan schedules"]
    SaveTx --> RemCheck{"Ada jadwal dengan reminder_enabled = 1?"}

    RemCheck -->|"Tidak"| CancelNotif["Batalkan pengingat lama terkait ID jadwal"]
    CancelNotif --> UpdateUI["Perbarui state MedicineProvider dan ScheduleProvider"]

    RemCheck -->|"Ya"| PermCheck{"Izin notifikasi Android diberikan?"}
    PermCheck -->|"Ditolak"| InfoDenied["Tampilkan info bahwa obat tersimpan tanpa pengingat aktif"]
    InfoDenied --> UpdateUI

    PermCheck -->|"Diberikan"| ZonedSched["NotificationService menjadwalkan pengingat harian HH:mm (ID = schedule.id)"]
    ZonedSched --> UpdateUI
    UpdateUI --> WaitAlarm["Menunggu jam jadwal tiba di perangkat Android"]
    WaitAlarm --> ShowNotif["Notifikasi muncul berisi Nama Obat, Dosis, dan Aturan Pakai"]
    ShowNotif --> TapNotif["Pengguna mengetuk notifikasi dan aplikasi terbuka di Dashboard"]
    TapNotif --> EndN
```

---

## Bab 4 â€” ERD / Struktur Database (`medsync.db`)

### 4.1 Entity-Relationship Diagram

```mermaid
erDiagram
    MEDICINES ||--o{ SCHEDULES : "memiliki jadwal (ON DELETE CASCADE)"
    MEDICINES ||--o{ CONSUMPTION_LOGS : "mencatat riwayat (ON DELETE CASCADE)"
    SCHEDULES ||--o{ CONSUMPTION_LOGS : "menghasilkan log harian (ON DELETE SET NULL)"

    MEDICINES {
        INTEGER id PK
        TEXT name
        TEXT drug_category
        TEXT category
        TEXT usage_rule
        REAL dose
        REAL stock
        REAL min_stock
        TEXT expiry_date
    }

    SCHEDULES {
        INTEGER id PK
        INTEGER medicine_id FK
        TEXT time
        INTEGER reminder_enabled
    }

    CONSUMPTION_LOGS {
        INTEGER id PK
        INTEGER medicine_id FK
        INTEGER schedule_id FK
        TEXT log_type
        TEXT status
        REAL amount
        TEXT log_date
        TEXT log_time
    }
```

### 4.2 Kamus Data Tabel SQLite
| Tabel | Kolom | Tipe | Constraint & Deskripsi |
| :--- | :--- | :--- | :--- |
| **`medicines`** | `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` â€” Identitas unik obat |
| | `name` | `TEXT` | `NOT NULL` â€” Nama obat beserta kekuatan dosis |
| | `drug_category` | `TEXT` | `NOT NULL` â€” *Obat Bebas* / *Obat Bebas Terbatas* / *Obat Keras* |
| | `category` | `TEXT` | `NOT NULL` â€” *Tablet* / *Kapsul* / *Sirup* / *Obat Luar* |
| | `usage_rule` | `TEXT` | `NOT NULL` â€” *Sebelum makan* / *Sesudah makan* / *Saat makan* |
| | `dose` | `REAL` | `NOT NULL CHECK (dose > 0)` â€” Dosis per konsumsi |
| | `stock` | `REAL` | `NOT NULL CHECK (stock >= 0)` â€” Sisa stok saat ini |
| | `min_stock` | `REAL` | `NOT NULL CHECK (min_stock >= 0)` â€” Batas minimum stok |
| | `expiry_date` | `TEXT` | `NOT NULL` â€” Tanggal kedaluwarsa (`yyyy-MM-dd`) |
| **`schedules`** | `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` â€” Sekaligus menjadi ID notifikasi lokal |
| | `medicine_id` | `INTEGER` | `FOREIGN KEY -> medicines(id) ON DELETE CASCADE` |
| | `time` | `TEXT` | `NOT NULL` â€” Jam minum harian (`HH:mm`) |
| | `reminder_enabled` | `INTEGER` | `NOT NULL DEFAULT 1` â€” `1` = pengingat aktif, `0` = nonaktif |
| **`consumption_logs`** | `id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` â€” Identitas unik riwayat |
| | `medicine_id` | `INTEGER` | `FOREIGN KEY -> medicines(id) ON DELETE CASCADE` |
| | `schedule_id` | `INTEGER` | `FOREIGN KEY -> schedules(id) ON DELETE SET NULL` (`NULL` untuk *Restock*) |
| | `log_type` | `TEXT` | `NOT NULL` â€” *Konsumsi* / *Restock* |
| | `status` | `TEXT` | `NOT NULL DEFAULT ''` â€” *Sudah Diminum* / *Terlewat* |
| | `amount` | `REAL` | `NOT NULL DEFAULT 0` â€” Jumlah stok berkurang atau bertambah |
| | `log_date` | `TEXT` | `NOT NULL` â€” Tanggal pencatatan (`yyyy-MM-dd`) |
| | `log_time` | `TEXT` | `NOT NULL` â€” Jam pencatatan (`HH:mm`) |

> [!NOTE]
> `PRAGMA foreign_keys = ON` diaktifkan pada `onConfigure`. Status *Belum Diminum* bersifat implisit (jadwal tanpa pasangan log pada tanggal hari ini dianggap *Belum Diminum*), dan penggunaan `ON DELETE SET NULL` pada `schedule_id` memastikan histori konsumsi lama tidak hilang ketika jam jadwal diedit.

---

## Bab 5 â€” Screenshot Setiap Halaman Aplikasi (5 Halaman Utama + Variasi Fitur)

````carousel
![Halaman 1a: Dashboard Utama â€” Light Mode](report/screenshots/01_dashboard_light.png)
<!-- slide -->
![Halaman 1b: Dashboard Utama â€” Dark Mode](report/screenshots/02_dashboard_dark.png)
<!-- slide -->
![Halaman 2a: Tambah Obat & Jadwal â€” Form Valid](report/screenshots/03_add_medicine_filled.png)
<!-- slide -->
![Halaman 2b: Tambah Obat & Jadwal â€” Pesan Validasi Error](report/screenshots/04_add_medicine_validation.png)
<!-- slide -->
![Halaman 3a: Inventaris Obat â€” Daftar Lengkap 3 Golongan](report/screenshots/05_inventory_list.png)
<!-- slide -->
![Halaman 3b: Inventaris Obat â€” Pencarian Real-Time & Kombinasi Filter](report/screenshots/06_inventory_search_filter.png)
<!-- slide -->
![Halaman 4a: Edit Obat & Kartu Restock Cepat](report/screenshots/07_edit_restock.png)
<!-- slide -->
![Halaman 4b: AlertDialog Konfirmasi Hapus Permanen](report/screenshots/08_delete_dialog.png)
<!-- slide -->
![Halaman 5: Riwayat Konsumsi & Grafik Statistik Kepatuhan](report/screenshots/09_history_statistics.png)
````

---

## Bab 6 â€” Penjelasan Fitur CRUD & Tantangan Tambahan

| Operasi | Fitur di MedSync | Implementasi Teknis (`Provider` â†’ `Repository` â†’ `SQLite`) |
| :--- | :--- | :--- |
| **CREATE** | Tambah Obat & Multi-Jadwal (FR-02), Log Konsumsi & Restock (FR-06, FR-07) | Form tervalidasi memanggil `MedicineProvider.addMedicineWithSchedules()`. `MedicineRepository.insertMedicineWithSchedules()` menyimpan data ke tabel `medicines` dan `schedules` dalam satu `db.transaction()`. Jadwal dengan pengingat aktif langsung didaftarkan ke `NotificationService.scheduleDailyReminder()`. |
| **READ** | Dashboard Harian (FR-01), Inventaris + Search & Filter (FR-03, FR-08, FR-09), Riwayat & Grafik (FR-07, FR-10) | `ScheduleRepository.getDailySchedules()` melakukan `INNER JOIN medicines` dan `LEFT JOIN consumption_logs` terurut jam (`ASC`). Pencarian *real-time* (*case-insensitive*) dan kombinasi filter stok + golongan diproses secara reaktif di `MedicineProvider.filteredMedicines`. |
| **UPDATE** | Edit Obat & Jadwal (FR-04), Auto-Deduct & Rollback Stok (FR-06), Restock Cepat (FR-07) | `updateMedicineWithSchedules()` memperbarui detail obat, menyinkronkan jadwal tanpa menghapus log lama, dan memperbarui pengingat. `updateScheduleConsumptionStatus()` serta `restockMedicine()` mengubah nilai `stock` dan mencatat log dalam satu transaksi atomik serta melempar `InsufficientStockException` bila stok kurang dari dosis. |
| **DELETE** | Hapus Obat Permanen & Hapus Jadwal Satuan (FR-05) | Dilindungi `AlertDialog` konfirmasi. Saat dikonfirmasi, seluruh pengingat terkait dibatalkan terlebih dahulu melalui `NotificationService`, lalu penghapusan baris `medicines` memicu `ON DELETE CASCADE` pada jadwal dan riwayat terkait. |

### Ringkasan 5 Tantangan Tambahan (Bonus)
1. **State Management Provider (+3 Poin)**: `ThemeProvider`, `MedicineProvider`, dan `ScheduleProvider` (`ChangeNotifier`) via `MultiProvider`.
2. **Pencarian Real-Time (+2 Poin)**: Penyaringan instan pada `TextField` Inventaris tanpa tombol cari.
3. **Dark Mode (+2 Poin)**: Tema Material Design 3 Light & Dark dengan tombol pengalih pada Dashboard.
4. **Grafik Statistik (+2 Poin)**: `ComplianceBarChart` dan `StockDistributionBarChart` berbasis `Container`, `Row`, `Column`, dan `Expanded`.
5. **Notifikasi Lokal (+2 Poin)**: Pengingat jam minum harian via `flutter_local_notifications` dan `timezone`.

---

## Bab 7 â€” Hasil Pengujian Aplikasi

Verifikasi dilaksanakan menggunakan analisis statis `dart analyze` (`No issues found!`), pengujian otomatis `flutter test` berbasis `sqflite_common_ffi` (`All tests passed!`), serta kompilasi rilis `flutter build apk --release`.

| ID Uji | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :--- | :--- | :--- | :--- | :---: |
| **TC-01** | Membuka aplikasi MedSync | Dashboard tampil rapi (termasuk *empty state*) | Dashboard tampil responsif sesuai spesifikasi | **Lulus** |
| **TC-02** | Tambah obat & jadwal valid, pengingat aktif | Tersimpan di SQLite; muncul di Dashboard & Inventaris | Tersimpan di `medicines` & `schedules`, tampil di UI | **Lulus** |
| **TC-03** | Kosongkan nama, golongan, atau jam lalu simpan | Validasi muncul dan data tidak tersimpan | Pesan error tampil di setiap field kosong; DB aman | **Lulus** |
| **TC-04** | Input stok negatif, dosis `0`, non-angka, restock `<= 0` | Data ditolak dengan pesan kesalahan | Validator & `InsufficientStockException` menolak input | **Lulus** |
| **TC-05** | Tambah 3 obat berbeda golongan (Bebas, Terbatas, Keras) | Badge tampil Hijau, Biru, dan Merah huruf `K` | `DrugCategoryBadge` tampil konsisten di seluruh halaman | **Lulus** |
| **TC-06** | Edit golongan, stok, dosis, dan jam minum | Form terisi; data, badge, & pengingat diperbarui; log utuh | Perubahan tersimpan, pengingat ter-update, log lama utuh | **Lulus** |
| **TC-07** | Hapus obat: pilih *Batal*, lalu ulangi pilih *Hapus* | Utuh saat *Batal*; terhapus beserta jadwal/log saat *Hapus* | Batal aman; Hapus membatalkan pengingat & *cascade delete* | **Lulus** |
| **TC-08** | Ubah status jadwal menjadi *Sudah Diminum* | Stok berkurang sebesar dosis; log tercatat; progres naik | Stok terpotong atomik, log tercatat, grafik & `%` naik | **Lulus** |
| **TC-09** | Atur jadwal pengingat aktif beberapa menit ke depan | Notifikasi muncul tepat waktu berisi nama, dosis, aturan | `NotificationService` menjadwalkan alarm harian akurat | **Lulus** |
| **TC-10** | Ketik pencarian sambil memilih filter stok & golongan | Daftar tersaring *real-time* sesuai seluruh kriteria | Daftar langsung menyaring item secara instan | **Lulus** |
| **TC-11** | Tekan tombol *toggle* Dark Mode pada Dashboard | Tema berganti di semua halaman; teks & badge kontras | Light/Dark Mode beralih seketika dengan keterbacaan baik | **Lulus** |
| **TC-12** | Restock lalu tutup dan buka kembali aplikasi | Stok bertambah, log `Restock` tercatat, data persisten | Stok bertambah, log tampil, data tetap tersimpan di SQLite | **Lulus** |

---

## Bab 8 â€” Kesimpulan

1. Aplikasi **MedSync** berhasil dibangun menggunakan **Flutter (Dart)** dan **Material Design 3** (Light & Dark Mode) dengan memenuhi seluruh 12 spesifikasi fungsional utama serta 5 tantangan tambahan.
2. Penggunaan database lokal relasional **SQLite (`medsync.db`)** dengan `PRAGMA foreign_keys = ON` dan transaksi atomik pada proses konfirmasi konsumsi (*auto-deduct*) maupun *restock* terbukti menjaga konsistensi stok dan persistensi data tanpa risiko stok negatif.
3. Arsitektur 7-layer dengan state management **Provider (`ChangeNotifier`)** dan `NotificationService` menghasilkan kode yang bersih, teruji otomatis (`flutter test` lulus 100%, `dart analyze` `0 issues`), serta siap dikembangkan lebih lanjut ke fitur pemindaian *barcode* kemasan, cek interaksi obat, ekspor PDF, dan sinkronisasi *cloud*.

