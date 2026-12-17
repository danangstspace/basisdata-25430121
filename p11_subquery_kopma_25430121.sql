-- ============================================================
-- p11_subquery_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 11: Subquery dan Operasi Himpunan
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121 (akun mhs_121)
-- ============================================================

USE kopma_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu;

-- ------------------------------------------------------------
-- D.1 Subquery skalar: barang dengan harga di atas rata-rata
-- Subquery mengembalikan satu nilai (rata-rata harga).
-- Harapan: 9 baris, teratas Kertas HVS A4 (rim) Rp55.000.
-- ------------------------------------------------------------
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC;

-- ------------------------------------------------------------
-- D.2 NOT IN dibandingkan NOT EXISTS: anggota yang tidak pernah belanja
-- penjualan.id_anggota boleh NULL (pembeli umum, AB-02).
-- ------------------------------------------------------------
-- Diagnosis: jumlah nota pembeli umum (hasil: 6)
SELECT COUNT(*) AS nota_tanpa_anggota FROM penjualan WHERE id_anggota IS NULL;

-- Cara 1: NOT IN (hasil: Empty set, kena jebakan NULL)
SELECT no_anggota, nama_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- Cara 2: NOT EXISTS (hasil: 13 baris)
SELECT a.no_anggota, a.nama_anggota, a.status_anggota FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota);

-- Cara 1 diperbaiki: tetap NOT IN, NULL dibuang dari subquery (hasil: 13 baris)
SELECT no_anggota, nama_anggota FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan
                         WHERE id_anggota IS NOT NULL);

-- ------------------------------------------------------------
-- D.3 Tabel turunan: rata-rata total per nota
-- ------------------------------------------------------------
-- Kueri A: total per nota dihitung dulu di tabel turunan t (hasil: 23800)
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (SELECT d.id_penjualan,
             SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
      FROM detail_penjualan d
      GROUP BY d.id_penjualan) AS t;

-- Kueri B: pembanding yang salah, rata-rata per baris detail (hasil: 11900)
SELECT ROUND(AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 0) AS rata_baris_detail
FROM detail_penjualan d;

-- ------------------------------------------------------------
-- D.4 Operasi himpunan
-- ------------------------------------------------------------
-- INTERSECT: dibeli dari pemasok DAN pernah terjual (hasil: 19 baris)
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan;

-- EXCEPT: dibeli dari pemasok TAPI belum pernah terjual (hasil: 6 baris,
-- id_barang 2, 9, 19, 25, 28, 30; sama dengan LEFT JOIN di Pertemuan 10)
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan;

-- ------------------------------------------------------------
-- E.1 INTERSECT ditulis ulang dengan IN dan EXISTS (masing-masing 19 baris)
-- DISTINCT wajib: detail_pembelian memuat barang yang sama berkali-kali.
-- ------------------------------------------------------------
-- Versi IN
SELECT DISTINCT id_barang
FROM detail_pembelian
WHERE id_barang IN (SELECT id_barang FROM detail_penjualan)
ORDER BY id_barang;

-- Versi EXISTS
SELECT DISTINCT dpb.id_barang
FROM detail_pembelian dpb
WHERE EXISTS (SELECT 1 FROM detail_penjualan dpj
              WHERE dpj.id_barang = dpb.id_barang)
ORDER BY dpb.id_barang;

-- ------------------------------------------------------------
-- E.2 Kontak gabungan anggota dan pemasok dengan UNION ALL (hasil: 60 baris)
-- ------------------------------------------------------------
SELECT nama_anggota AS nama,
       no_hp_anggota AS telepon,
       'anggota' AS jenis
FROM anggota
UNION ALL
SELECT nama_pemasok, telepon_pemasok, 'pemasok'
FROM pemasok
ORDER BY nama;
