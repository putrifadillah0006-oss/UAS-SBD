CREATE DATABASE IF NOT EXISTS db_uas_202512028
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_uas_202512028;

-- 1. Tabel pelanggan
CREATE TABLE pelanggan (
    id_pelanggan INT NOT NULL AUTO_INCREMENT,
    no_hp VARCHAR(20) NOT NULL,
    nama_pelanggan VARCHAR(100) NOT NULL,
    alamat VARCHAR(200) DEFAULT NULL,
    terdaftar_pada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_pelanggan),
    UNIQUE KEY uq_pelanggan_no_hp (no_hp)
) ENGINE=InnoDB;

-- 2. Tabel kasir (tanpa ENUM, pakai VARCHAR + CHECK dan TINYINT(1) untuk status)
CREATE TABLE kasir (
    id_kasir INT NOT NULL AUTO_INCREMENT,
    kode_kasir VARCHAR(20) NOT NULL,
    nama_kasir VARCHAR(100) NOT NULL,
    shift VARCHAR(20) NOT NULL DEFAULT 'Pagi',
    status_aktif TINYINT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (id_kasir),
    UNIQUE KEY uq_kasir_kode (kode_kasir),
    CONSTRAINT chk_kasir_shift CHECK (shift IN ('Pagi', 'Siang', 'Malam')),
    CONSTRAINT chk_kasir_status CHECK (status_aktif IN (0, 1))
) ENGINE=InnoDB;

-- 3. Tabel produk
CREATE TABLE produk (
    id_produk INT NOT NULL AUTO_INCREMENT,
    sku VARCHAR(30) NOT NULL,
    nama_produk VARCHAR(120) NOT NULL,
    kategori VARCHAR(60) NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    PRIMARY KEY (id_produk),
    UNIQUE KEY uq_produk_sku (sku),
    CONSTRAINT chk_produk_harga CHECK (harga_satuan >= 0),
    CONSTRAINT chk_produk_stok CHECK (stok >= 0)
) ENGINE=InnoDB;

-- 4. Tabel penjualan (tanpa ENUM untuk metode_bayar)
CREATE TABLE penjualan (
    id_penjualan INT NOT NULL AUTO_INCREMENT,
    no_nota VARCHAR(30) NOT NULL,
    tanggal_transaksi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metode_bayar VARCHAR(45) NOT NULL DEFAULT 'Tunai',
    total_bayar DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    pelanggan_id_pelanggan INT NOT NULL,
    kasir_id_kasir INT NOT NULL,
    PRIMARY KEY (id_penjualan),
    UNIQUE KEY uq_penjualan_no_nota (no_nota),
    CONSTRAINT chk_penjualan_metode CHECK (metode_bayar IN ('Tunai', 'QRIS', 'Transfer', 'Debit')),
    CONSTRAINT chk_penjualan_total CHECK (total_bayar >= 0),
    CONSTRAINT fk_penjualan_pelanggan
        FOREIGN KEY (pelanggan_id_pelanggan) REFERENCES pelanggan (id_pelanggan)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_penjualan_kasir
        FOREIGN KEY (kasir_id_kasir) REFERENCES kasir (id_kasir)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. Tabel detail_penjualan (junction table M:N penjualan <-> produk)
CREATE TABLE detail_penjualan (
    id_detail INT NOT NULL AUTO_INCREMENT,
    qty INT NOT NULL,
    harga_saat_transaksi DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    penjualan_id_penjualan INT NOT NULL,
    produk_id_produk INT NOT NULL,
    PRIMARY KEY (id_detail),
    CONSTRAINT chk_detail_qty CHECK (qty > 0),
    CONSTRAINT chk_detail_harga CHECK (harga_saat_transaksi >= 0),
    CONSTRAINT chk_detail_subtotal CHECK (subtotal >= 0),
    CONSTRAINT fk_detail_penjualan
        FOREIGN KEY (penjualan_id_penjualan) REFERENCES penjualan (id_penjualan)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_detail_produk
        FOREIGN KEY (produk_id_produk) REFERENCES produk (id_produk)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Data dummy
INSERT INTO pelanggan (id_pelanggan, no_hp, nama_pelanggan, alamat, terdaftar_pada) VALUES
(1, '081255010001', 'Rina Marlina', 'Jl. Ahmad Yani No. 12', '2026-11-01 08:30:00'),
(2, '081255010002', 'Budi Santoso', 'Jl. Kapten Pierre Tendean No. 5', '2026-11-05 09:15:00'),
(3, '081255010003', 'Sari Wulandari', 'Jl. Suryanata No. 88', '2026-11-10 13:00:00'),
(4, '081255010004', 'Dedi Kurniawan', 'Jl. Brigjen Katamso No. 19', '2026-11-14 10:20:00'),
(5, '081255010005', 'Nadia Putri', 'Jl. Pattimura No. 41', '2026-11-18 15:45:00'),
(6, '081255010006', 'Hendra Wijaya', 'Jl. MT Haryono No. 7', '2026-11-22 11:10:00');

INSERT INTO kasir (id_kasir, kode_kasir, nama_kasir, shift, status_aktif) VALUES
(1, 'KSR-01', 'Aulia Rahman', 'Pagi', 1),
(2, 'KSR-02', 'Dimas Pratama', 'Siang', 1),
(3, 'KSR-03', 'Mega Lestari', 'Malam', 1),
(4, 'KSR-04', 'Rizky Hidayat', 'Pagi', 1),
(5, 'KSR-05', 'Intan Permata', 'Siang', 0);

INSERT INTO produk (id_produk, sku, nama_produk, kategori, harga_satuan, stok) VALUES
(1, 'ATK-BKT-38', 'Buku Tulis Sidu 38 Lembar (Pak isi 10)', 'Buku & Kertas', 38000.00, 45),
(2, 'ATK-PLN-05', 'Pulpen Joyko BP-263 Hitam 0.5 mm (Box isi 12)', 'Alat Tulis', 24000.00, 30),
(3, 'ATK-PSL-2B', 'Pensil 2B Faber-Castell Kayu (Lusin)', 'Alat Tulis', 42000.00, 25),
(4, 'ATK-PGR-30', 'Penggaris Besi Butterfly 30 cm', 'Perlengkapan', 12000.00, 50),
(5, 'ATK-HVS-A4', 'Kertas HVS Sidu A4 75 gsm (Rim)', 'Buku & Kertas', 54000.00, 20),
(6, 'ATK-HPS-01', 'Penghapus Karet Joyko Putih (Box isi 20)', 'Alat Tulis', 28000.00, 18),
(7, 'ATK-SPK-02', 'Spidol Whiteboard Snowman Hitam (Lusin)', 'Alat Tulis', 85000.00, 12),
(8, 'ATK-MAP-04', 'Map Ordner Plastik Folio (Pak isi 12)', 'Perlengkapan', 60000.00, 15);

INSERT INTO penjualan (id_penjualan, no_nota, tanggal_transaksi, metode_bayar, total_bayar, pelanggan_id_pelanggan, kasir_id_kasir) VALUES
(1, 'INV-001', '2026-12-20 09:15:00', 'QRIS', 86000.00, 1, 1),
(2, 'INV-002', '2026-12-20 10:40:00', 'Tunai', 66000.00, 2, 1),
(3, 'INV-003', '2026-12-20 14:10:00', 'Transfer', 130000.00, 3, 2),
(4, 'INV-004', '2026-12-21 09:50:00', 'Tunai', 112000.00, 4, 4),
(5, 'INV-005', '2026-12-21 15:20:00', 'QRIS', 145000.00, 5, 2),
(6, 'INV-006', '2026-12-22 10:05:00', 'Debit', 180000.00, 1, 1),
(7, 'INV-007', '2026-12-22 19:30:00', 'Transfer', 96000.00, 6, 3);

INSERT INTO detail_penjualan (id_detail, qty, harga_saat_transaksi, subtotal, penjualan_id_penjualan, produk_id_produk) VALUES
(1, 1, 38000.00, 38000.00, 1, 1),
(2, 2, 24000.00, 48000.00, 1, 2),
(3, 1, 42000.00, 42000.00, 2, 3),
(4, 2, 12000.00, 24000.00, 2, 4),
(5, 2, 38000.00, 76000.00, 3, 1),
(6, 1, 54000.00, 54000.00, 3, 5),
(7, 2, 54000.00, 108000.00, 4, 5),
(8, 1, 4000.00, 4000.00, 4, 4),
(9, 1, 85000.00, 85000.00, 5, 7),
(10, 1, 60000.00, 60000.00, 5, 8),
(11, 3, 60000.00, 180000.00, 6, 8),
(12, 4, 24000.00, 96000.00, 7, 2);
