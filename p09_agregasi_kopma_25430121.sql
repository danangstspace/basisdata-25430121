-- =====================================================================
-- p09_agregasi_kopma_25430121.sql - Agregasi data Kopma (Modul 9, D dan E)
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: kopma_121         Akun: mhs_121
-- Data      : kopma_dumy_OK.sql dari dosen, dimuat dengan
--             p09_muat_kopma_25430121.sql. Isinya 30 nota (1 September -
--             27 Oktober 2026), BUKAN 75 nota seperti contoh di buku, sehingga
--             semua harapan di bawah dihitung dari data dosen ini.
--
-- Blok [TA1] SENGAJA memicu ERROR 1055. Jalankan seluruh berkas dengan
--   mysql --force ... < p09_agregasi_kopma_25430121.sql
-- agar blok sesudahnya tetap dijalankan.
-- =====================================================================

-- [D1] Menyiapkan mode ONLY_FULL_GROUP_BY dan memeriksa data
-- Harapan: 30 nota, dari 2026-09-01 08:00 sampai 2026-10-27 09:13.
-- Hasil nyata: sesuai harapan (XAMPP, mhs_121, 02-12-2026 08:39): 30 nota,
--   2026-09-01 08:00:00 s.d. 2026-10-27 09:13:00. Gambar p09_kopma_d1.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT COUNT(*) AS nota,
       MIN(tgl_penjualan) AS awal,
       MAX(tgl_penjualan) AS akhir
FROM penjualan;


-- [D2] Total satu nota (pertanyaan tertunda dari Pertemuan 7)
-- Pertanyaan: berapa total nota PJ-2609-0001?
-- Harapan   : 1 baris; nota ini berisi 3 Penggaris 30 cm x Rp3.500,
--             jadi jumlah = Rp10.500.
-- Hasil nyata: sesuai harapan: PJ-2609-0001 | 10500.00.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;


-- [TA1] Titik Analisis 1: no_nota_penjualan dihapus dari GROUP BY
-- Harapan: DITOLAK dengan ERROR 1055 ... 'no_nota_penjualan' isn't in
--          GROUP BY, walaupun satu id_penjualan hanya punya satu nomor nota.
-- Hasil nyata: ERROR 1055 (42000): 'kopma_121.p.no_nota_penjualan' isn't in
--   GROUP BY. Gambar p09_kopma_ta1.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan;


-- [D3A] KI-01: omzet harian minggu pertama September dengan baris total
-- Harapan: hanya tanggal yang ada transaksinya antara 1-7 September:
--          1 Sep (1 nota), 2 Sep (2 nota), 4 Sep (1 nota), 7 Sep (1 nota),
--          ditambah baris ROLLUP (tanggal NULL) = 5 nota. Omzet total
--          = 10.500 + 22.000 + 37.000 + 14.000 + 11.500 = Rp95.000.
-- Hasil nyata: sesuai harapan: 2026-09-01 1 nota 10.500 | 09-02 2 nota 59.000
--   | 09-04 1 nota 14.000 | 09-07 1 nota 11.500 | NULL 5 nota 95.000.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;


-- [D3B] KI-01: omzet bulanan dengan baris total
-- Harapan: September 18 nota, Oktober 12 nota, total 30 nota (= COUNT(*)
--          penjualan). Buku menyebut 39 dan 36 nota karena memakai data
--          75 nota; data dosen berbeda.
-- Hasil nyata: sesuai harapan: 2026-09 18 nota Rp470.500 | 2026-10 12 nota
--   Rp243.500 | NULL 30 nota Rp714.000.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;


-- [TA2] Titik Analisis 2: COUNT(*) vs COUNT(DISTINCT) pada September
-- Harapan: COUNT(DISTINCT) = 18 nota, COUNT(*) = jumlah baris detail
--          September (lebih besar), karena setelah JOIN satu nota muncul
--          sebanyak jumlah baris barangnya.
-- Hasil nyata: COUNT(*) = 36, COUNT(DISTINCT) = 18, selisih 18 baris detail.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT COUNT(*) AS count_bintang,
       COUNT(DISTINCT p.id_penjualan) AS count_distinct_nota,
       COUNT(*) - COUNT(DISTINCT p.id_penjualan) AS selisih
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';


-- [D4A] HAVING: kasir yang melayani banyak nota
-- Ambang buku (> 20 nota) dibuat untuk data 75 nota. Pada data dosen
-- kasir terbanyak hanya melayani 8 nota, sehingga ambang > 20 menghasilkan
-- Empty set. Ambang diturunkan menjadi > 5.
-- Harapan: ambang > 20 -> Empty set; ambang > 5 -> K01, K02, K03
--          masing-masing 8 nota.
-- Hasil nyata: ambang > 20 -> Empty set; ambang > 5 -> K01 Dimas, K02 Sari,
--   K03 Rina masing-masing 8 nota.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20;

SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 5
ORDER BY nota DESC, pt.kode_petugas;


-- [D4B] HAVING: barang yang total qty terjualnya kurang dari 10
-- Harapan: hanya barang yang pernah terjual (ada di detail) dengan
--          SUM(qty) < 10; barang yang tidak pernah terjual tidak muncul
--          karena JOIN biasa.
-- Hasil nyata: 19 barang, dari ATK-005 Map Plastik (1) sampai ATK-004
--   Penghapus dan MKN-004 Wafer Cokelat (9).
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kode_barang, b.nama_barang,
       SUM(d.qty_detail_penjualan) AS total_qty
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10
ORDER BY total_qty, b.kode_barang;


-- [TA3] Titik Analisis 3: rata-rata belanja per nota untuk anggota saja
-- Syarat "anggota saja" (id_anggota IS NOT NULL) adalah syarat per BARIS,
-- jadi ditulis di WHERE: baris pembeli umum dibuang sebelum dikelompokkan.
-- Rata-rata per nota = total omzet / jumlah nota (bukan AVG per baris
-- detail, karena AVG(qty*harga) akan merata-ratakan baris barang).
-- Harapan: 24 nota anggota (30 nota - 6 nota pembeli umum).
-- Hasil nyata: 24 nota anggota, omzet Rp598.500, rata-rata per nota
--   Rp24.937,50; AVG per baris detail (salah) Rp11.970.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT COUNT(DISTINCT p.id_penjualan) AS nota_anggota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet_anggota,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             / COUNT(DISTINCT p.id_penjualan), 2) AS rata_per_nota,
       ROUND(AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 2)
             AS avg_per_baris_detail_salah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.id_anggota IS NOT NULL;


-- [E1] Latihan 1: total nota dengan diskon 5% untuk anggota aktif (AB-02)
-- Total bersih = total kotor x 0,95 jika anggota berstatus aktif; pembeli
-- umum (id_anggota NULL) dan anggota nonaktif tidak mendapat diskon.
-- Kembalian = bayar - total bersih. Ditampilkan nota dengan kembalian
-- lebih dari Rp4.000 (P = 4).
-- Harapan: hanya nota dengan kembalian > 4.000; tidak ada kembalian
--          negatif (bayar selalu >= total).
-- Hasil nyata: 12 nota; terbesar PJ-2609-0001 (anggota aktif, total bersih
--   9.975, bayar 20.000, kembalian 10.025), terkecil PJ-2609-0002 (4.100).
--   Tidak ada kembalian negatif.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT p.no_nota_penjualan,
       IFNULL(a.status_anggota, 'umum') AS pembeli,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_kotor,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
             * IF(a.status_anggota = 'aktif', 0.95, 1), 2) AS total_bersih,
       p.bayar_penjualan,
       ROUND(p.bayar_penjualan
             - SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan)
               * IF(a.status_anggota = 'aktif', 0.95, 1), 2) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a     ON a.id_anggota   = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.status_anggota, p.bayar_penjualan
HAVING kembalian > 4000
ORDER BY kembalian DESC, p.no_nota_penjualan;


-- [E2] Latihan 2: omzet per kategori per bulan dengan WITH ROLLUP
-- Arti NULL hasil ROLLUP (kedua kolom tidak pernah NULL pada data asli):
--   kategori terisi + bulan NULL -> subtotal satu kategori (semua bulan)
--   kategori NULL  + bulan NULL  -> total seluruh omzet
-- Harapan: total akhir = Rp714.000 (= jumlah omzet D3B).
-- Hasil nyata: ATK 209.500 + 94.000 = 303.500; makanan 186.000 + 89.500 =
--   275.500; minuman 75.000 + 60.000 = 135.000; total (NULL, NULL) 714.000.
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT b.kategori_barang,
       DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b           ON b.id_barang    = d.id_barang
GROUP BY b.kategori_barang, DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;
