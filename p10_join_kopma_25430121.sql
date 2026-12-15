-- ============================================================
-- p10_join_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 10: Menghubungkan Tabel dengan JOIN
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121 (akun mhs_121)
-- ============================================================

USE kopma_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu;

-- ------------------------------------------------------------
-- D.1 INNER JOIN: 5 barang terlaris Oktober 2026 (KI-02)
-- Jalur ERD: barang -> detail_penjualan -> penjualan
-- ------------------------------------------------------------
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang    b ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- ------------------------------------------------------------
-- D.2 JOIN tiga tabel: anggota dengan belanja terbesar (KI-04)
-- Jalur ERD: anggota -> penjualan -> detail_penjualan
-- ------------------------------------------------------------
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p        ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- ------------------------------------------------------------
-- D.3 LEFT JOIN: barang yang belum pernah terjual
-- Jalur ERD: barang -> detail_penjualan
-- ------------------------------------------------------------
-- Kueri A: COUNT(d.id_barang) mengabaikan NULL
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- Kueri B: percobaan COUNT(*) untuk Titik Analisis 2 (hasil: Empty set)
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;

-- ------------------------------------------------------------
-- D.4 Membuktikan perkalian Kartesius
-- Jalur ERD: penjualan -> detail_penjualan
-- ------------------------------------------------------------
SELECT COUNT(*) AS baris_penjualan FROM penjualan;
SELECT COUNT(*) AS baris_detail FROM detail_penjualan;

-- Tanpa syarat penggabungan (perkalian Kartesius, hasil 1800)
SELECT COUNT(*) AS tanpa_syarat FROM penjualan, detail_penjualan;

-- Dengan syarat penggabungan (hasil 60)
SELECT COUNT(*) AS dengan_syarat
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- ------------------------------------------------------------
-- E.1 Nota Oktober dengan nama kasir dan nama anggota
-- Jalur ERD: penjualan -> petugas ; penjualan -> anggota (LEFT)
-- ------------------------------------------------------------
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       pt.nama_petugas AS kasir,
       COALESCE(a.nama_anggota, 'Umum') AS anggota
FROM penjualan p
JOIN petugas pt     ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota  = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan;

-- ------------------------------------------------------------
-- E.2 Bukti AB-04: harga nota vs harga barang saat ini (Pulpen Gel 0.5)
-- Jalur ERD: detail_penjualan -> penjualan ; detail_penjualan -> barang
-- ------------------------------------------------------------
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       CASE WHEN p.tgl_penjualan < '2026-10-15'
            THEN 'sebelum 15 Okt' ELSE 'sesudah 15 Okt' END AS periode,
       d.harga_satuan_detail_penjualan,
       b.harga_jual_barang
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b    ON b.id_barang    = d.id_barang
WHERE b.kode_barang = 'ATK-001'
ORDER BY p.tgl_penjualan;
