# Sistem Basis Data — Toko Peralatan Sekolah (`db_uas_202512028`)

Repositori ini berisi skrip DDL, data dummy, diagram ERD, kueri pelaporan (`Q1`–`Q5`), serta skrip pengujian *constraint* untuk proyek Ujian Akhir Semester (UAS) mata kuliah **Sistem Basis Data** di **Sekolah Tinggi Teknologi Bontang (STITEK Bontang)**[cite: 1, 2, 3, 4].

## Identitas Mahasiswa & Proyek
- **Nama:** Siti Fadillah Yulisa Putri
- **NIM:** `202512028`
- **Program Studi:** Teknik Informatika — STITEK Bontang (Semester 3)
- **Nama Database:** `db_uas_202512028` (`utf8mb4_unicode_ci`, engine `InnoDB`)[cite: 1]

## Struktur Repositori
- `db_uas_202512028.sql` — Pembuatan database, 5 tabel relasional beserta *constraint* (`PK`, `UNIQUE`, `CHECK`, `FK`), dan data dummy[cite: 1].
- `erd database.png` — Diagram *Entity-Relationship* (ERD) hasil perancangan di MySQL Workbench[cite: 2].
- `laporan_db_uas_202512028.sql` — Kueri laporan (`Q1`–`Q5`) termasuk `JOIN`, agregasi, `VIEW`, *subquery*, dan filter tanggal[cite: 3].
- `uji_constraint.sql` — Skenario uji pelanggaran integritas data (`UNIQUE`, `CHECK`, dan `FOREIGN KEY RESTRICT`)[cite: 4].

## Arsitektur Database & ERD
Database terdiri dari 5 tabel utama dengan relasi *one-to-many* dan *many-to-many* (melalui tabel *junction* `detail_penjualan`)[cite: 1, 2]:

| Tabel | Fungsi Utama | Relasi / Catatan Kunci |
| :--- | :--- | :--- |
| `pelanggan` | Data pelanggan toko | `UNIQUE` pada `no_hp`[cite: 1] |
| `kasir` | Data kasir & shift kerja | `UNIQUE` pada `kode_kasir`, `CHECK` pada `shift` (`Pagi`, `Siang`, `Malam`) & `status_aktif` (`0`, `1`)[cite: 1] |
| `produk` | Katalog ATK & stok | `UNIQUE` pada `sku`, `CHECK` pada `harga_satuan >= 0` & `stok >= 0`[cite: 1] |
| `penjualan` | Header transaksi/nota | `UNIQUE` pada `no_nota`, `CHECK` pada `metode_bayar` (`Tunai`, `QRIS`, `Transfer`, `Debit`), FK ke `pelanggan` & `kasir` (`ON DELETE RESTRICT`)[cite: 1] |
| `detail_penjualan` | Rincian item per transaksi | FK ke `penjualan` (`ON DELETE CASCADE`) & `produk` (`ON DELETE RESTRICT`), `CHECK` pada `qty > 0`[cite: 1] |

![ERD Database](erd%20database.png)

## Cara Menjalankan di MySQL (CMD / Laragon)
1. Pastikan layanan MySQL aktif (misalnya melalui Laragon) lalu buka terminal / MySQL Command Line Client.
2. Import skema dan data dummy:
   ```bash
   mysql -u root -p < db_uas_202512028.sql
