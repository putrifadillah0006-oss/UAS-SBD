USE db_uas_202512028;

-- Uji 1: Pelanggaran UNIQUE (no_hp pelanggan sudah ada)
INSERT INTO pelanggan (no_hp, nama_pelanggan, alamat)
VALUES ('081255010001', 'Duplikat Rina', 'Jl. Uji Coba');

-- Uji 2: Pelanggaran CHECK pada detail_penjualan (qty tidak boleh <= 0)
INSERT INTO detail_penjualan (qty, harga_saat_transaksi, subtotal, penjualan_id_penjualan, produk_id_produk)
VALUES (0, 38000.00, 0.00, 1, 1);

-- Uji 3: Pelanggaran CHECK pada produk (stok tidak boleh negatif)
INSERT INTO produk (sku, nama_produk, kategori, harga_satuan, stok)
VALUES ('ATK-TEST-01', 'Produk Uji', 'Alat Tulis', 10000.00, -5);

-- Uji 4: Pelanggaran FOREIGN KEY ON DELETE RESTRICT (pelanggan masih punya transaksi)
DELETE FROM pelanggan WHERE id_pelanggan = 1;
