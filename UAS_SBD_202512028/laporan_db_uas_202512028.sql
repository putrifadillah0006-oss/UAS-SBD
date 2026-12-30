USE db_uas_202512028;

-- Q1 (Ketik manual saat demo): Multi-table JOIN 5 tabel
SELECT
    p.no_nota,
    p.tanggal_transaksi,
    pl.nama_pelanggan,
    k.nama_kasir,
    pr.sku,
    pr.nama_produk,
    dp.qty,
    dp.harga_saat_transaksi,
    dp.subtotal
FROM penjualan p
JOIN pelanggan pl ON p.pelanggan_id_pelanggan = pl.id_pelanggan
JOIN kasir k ON p.kasir_id_kasir = k.id_kasir
JOIN detail_penjualan dp ON p.id_penjualan = dp.penjualan_id_penjualan
JOIN produk pr ON dp.produk_id_produk = pr.id_produk
ORDER BY p.tanggal_transaksi DESC, p.no_nota;

-- Q2: Fungsi Agregasi + GROUP BY + HAVING
SELECT
    metode_bayar,
    COUNT(id_penjualan) AS jumlah_transaksi,
    SUM(total_bayar) AS total_omzet,
    AVG(total_bayar) AS rata_rata_nota,
    MIN(total_bayar) AS nota_terkecil,
    MAX(total_bayar) AS nota_terbesar
FROM penjualan
GROUP BY metode_bayar
HAVING SUM(total_bayar) >= 100000
ORDER BY total_omzet DESC;

-- Q3: VIEW rekap kasir dengan LEFT JOIN (kasir tanpa transaksi tetap muncul 0)
CREATE OR REPLACE VIEW v_rekap_kasir AS
SELECT
    k.kode_kasir,
    k.nama_kasir,
    k.shift,
    k.status_aktif,
    COUNT(p.id_penjualan) AS total_nota,
    COALESCE(SUM(p.total_bayar), 0) AS total_penjualan
FROM kasir k
LEFT JOIN penjualan p ON k.id_kasir = p.kasir_id_kasir
GROUP BY k.id_kasir, k.kode_kasir, k.nama_kasir, k.shift, k.status_aktif;

SELECT * FROM v_rekap_kasir ORDER BY total_penjualan DESC;

-- Q4: SUBQUERY (produk yang pernah terjual dengan subtotal di atas rata-rata)
SELECT
    sku,
    nama_produk,
    harga_satuan,
    stok
FROM produk
WHERE id_produk IN (
    SELECT DISTINCT produk_id_produk
    FROM detail_penjualan
    WHERE subtotal > (SELECT AVG(subtotal) FROM detail_penjualan)
)
ORDER BY harga_satuan DESC;

-- Q5: Filter tanggal (WHERE) + ORDER BY
SELECT
    pl.nama_pelanggan,
    pl.no_hp,
    COUNT(p.id_penjualan) AS jumlah_nota,
    COALESCE(SUM(p.total_bayar), 0) AS total_belanja
FROM pelanggan pl
JOIN penjualan p ON pl.id_pelanggan = p.pelanggan_id_pelanggan
WHERE p.tanggal_transaksi >= '2026-12-20 00:00:00'
GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.no_hp
ORDER BY total_belanja DESC;
