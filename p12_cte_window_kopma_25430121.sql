-- ============================================================
-- p12_cte_window_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 12: CTE dan Window Function
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121 (akun mhs_121)
-- ============================================================

USE kopma_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu, VERSION() AS versi;

-- ------------------------------------------------------------
-- D.1 CTE dan RANK(): peringkat omzet barang per kategori
-- Harapan: 24 baris (8 ATK, 9 makanan, 7 minuman). Peringkat 1:
-- Stabilo (ATK), Roti Keju (makanan), Teh Botol 350 (minuman).
-- Peringkat kembar: Penghapus dan Pensil 2B (6); Kopi Hitam Sachet,
-- Kopi Susu Kaleng, Air Mineral 600 (3).
-- ------------------------------------------------------------
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang)
SELECT kategori_barang, nama_barang, omzet,
       RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
FROM omzet_barang
ORDER BY kategori_barang, peringkat;

-- ------------------------------------------------------------
-- D.1 (Titik Analisis 1): menyaring peringkat 1
-- Percobaan yang SALAH (ditulis sebagai komentar karena menghasilkan galat):
--   ... FROM omzet_barang WHERE peringkat = 1;
--   ERROR 1054 (42S22): Unknown column 'peringkat' in 'where clause'
-- Penyebab: WHERE dikerjakan sebelum SELECT, saat window function belum dihitung.
-- Versi BENAR dengan CTE kedua (hasil: 3 baris):
-- ------------------------------------------------------------
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang),
peringkat_barang AS (
  SELECT kategori_barang, nama_barang, omzet,
         RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
  FROM omzet_barang)
SELECT kategori_barang, nama_barang, omzet, peringkat
FROM peringkat_barang
WHERE peringkat = 1
ORDER BY kategori_barang;

-- ------------------------------------------------------------
-- D.2 CTE rekursif: tanggal 1-14 Oktober tanpa nota
-- Kueri A (versi buku). Harapan: 7 baris (3, 4, 6, 9, 10, 11, 14 Oktober).
-- ------------------------------------------------------------
WITH RECURSIVE kalender AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY
  FROM kalender
  WHERE tgl_kalender < '2026-10-14')
SELECT k.tgl_kalender, COUNT(p.id_penjualan) AS nota
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0;

-- Kueri B (Titik Analisis 2): membedakan tutup (Minggu) dari buka tanpa penjualan.
-- DAYOFWEEK() = 1 berarti Minggu. Harapan: 4 dan 11 Oktober berlabel tutup.
WITH RECURSIVE kalender AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY
  FROM kalender
  WHERE tgl_kalender < '2026-10-14')
SELECT k.tgl_kalender,
       DAYOFWEEK(k.tgl_kalender) AS no_hari,
       CASE WHEN DAYOFWEEK(k.tgl_kalender) = 1
            THEN 'tutup (Minggu)'
            ELSE 'buka, tanpa penjualan' END AS keterangan,
       COUNT(p.id_penjualan) AS nota
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0
ORDER BY k.tgl_kalender;

-- ------------------------------------------------------------
-- D.3 Total berjalan dan selisih dengan LAG: omzet harian 1-10 Oktober
-- Harapan: 5 baris (1, 2, 5, 7, 8 Oktober), kumulatif akhir 87000,
-- selisih baris pertama NULL.
-- LAG membandingkan dengan hari penjualan sebelumnya, bukan hari kalender.
-- ------------------------------------------------------------
WITH harian AS (
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-10-11'
  GROUP BY DATE(p.tgl_penjualan))
SELECT tanggal, omzet,
       SUM(omzet) OVER (ORDER BY tanggal) AS kumulatif,
       omzet - LAG(omzet) OVER (ORDER BY tanggal) AS selisih
FROM harian;
