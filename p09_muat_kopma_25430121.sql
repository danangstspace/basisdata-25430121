-- =====================================================================
-- p09_muat_kopma_25430121.sql - Memuat data Kopma dari dosen (Modul 9)
-- Nama : Danang Setiawan   NIM: 25430121   Kelas: A
--
-- Berkas data dosen kopma_dumy_OK.sql (ekspor phpMyAdmin) hanya berisi
-- CREATE TABLE tanpa DROP TABLE, sehingga gagal dimuat ke basis data yang
-- sudah berisi tabel Kopma dari P05/P06. Skrip ini mengosongkan tabel
-- Kopma lama lebih dulu, lalu memuat data dosen.
--
-- Cara pakai (dari folder repositori, akun mhs_121):
--   USE kopma_121;
--   SOURCE p09_muat_kopma_25430121.sql;
-- Data Kopma P05/P06 tetap bisa dipasang ulang dari p05_ddl_kopma dan
-- p06_data_kopma.
-- =====================================================================

SELECT DATABASE() AS basis_data_tujuan, CURRENT_USER() AS akun, NOW() AS waktu;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS detail_pembelian, detail_penjualan, pembelian, penjualan,
                     barang, pemasok, anggota, petugas, anggota_impor;
SET FOREIGN_KEY_CHECKS = 1;

SOURCE kopma_dumy_OK.sql;

-- Verifikasi: jumlah baris setiap tabel (harapan 30 kecuali detail)
SELECT 'petugas' AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota',          COUNT(*) FROM anggota
UNION ALL SELECT 'barang',           COUNT(*) FROM barang
UNION ALL SELECT 'pemasok',          COUNT(*) FROM pemasok
UNION ALL SELECT 'penjualan',        COUNT(*) FROM penjualan
UNION ALL SELECT 'detail_penjualan', COUNT(*) FROM detail_penjualan
UNION ALL SELECT 'pembelian',        COUNT(*) FROM pembelian
UNION ALL SELECT 'detail_pembelian', COUNT(*) FROM detail_pembelian
UNION ALL SELECT 'anggota_impor',    COUNT(*) FROM anggota_impor;
