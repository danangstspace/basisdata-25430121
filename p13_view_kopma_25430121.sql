-- ============================================================
-- p13_view_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 13: View dan Perancangan Kueri per Peran
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121
-- Dijalankan sebagai: mhs_121 (pembuat view, DEFINER = mhs_121@localhost)
-- ============================================================

USE kopma_121;
SELECT CURRENT_USER() AS akun, NOW() AS waktu, VERSION() AS versi;

-- ------------------------------------------------------------
-- Rancangan view per peran (Tabel 13.1)
--   Kasir   : v_kasir_anggota, v_kasir_barang
--   Gudang  : v_barang_menipis
--   Ketua   : v_omzet_harian
-- Kolom yang disembunyikan dari kasir: no_hp_anggota, prodi_anggota,
-- tgl_daftar_anggota, dan stok_min_barang.
-- ------------------------------------------------------------

-- D.1 View kasir: anggota tanpa data pribadi
CREATE OR REPLACE VIEW v_kasir_anggota AS
  SELECT id_anggota, no_anggota, nim_anggota, nama_anggota, status_anggota
  FROM anggota;

-- D.1 View gudang: barang di bawah stok minimum.
-- WITH CHECK OPTION menolak perubahan yang membuat baris keluar dari view.
CREATE OR REPLACE VIEW v_barang_menipis AS
  SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
  FROM barang
  WHERE stok_barang < stok_min_barang
  WITH CHECK OPTION;

-- D.1 View kasir: barang tanpa stok minimum
CREATE OR REPLACE VIEW v_kasir_barang AS
  SELECT kode_barang, nama_barang, harga_jual_barang, stok_barang
  FROM barang;

-- D.1 View ketua: omzet dan jumlah nota per hari (kueri KI-01 Pertemuan 9,
-- tanpa WITH ROLLUP karena baris total tidak cocok untuk view)
CREATE OR REPLACE VIEW v_omzet_harian AS
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         COUNT(DISTINCT p.id_penjualan) AS nota,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY DATE(p.tgl_penjualan);

-- D.1 Memeriksa DEFINER (hasil: DEFINER=`mhs_121`@`localhost`)
SHOW CREATE VIEW v_kasir_anggota\G

-- Pemeriksaan isi view
-- Harapan: 7 barang menipis; 29 hari, 30 nota, omzet 714000.00
SELECT COUNT(*) AS barang_menipis FROM v_barang_menipis;
SELECT COUNT(*) AS hari, SUM(nota) AS nota, SUM(omzet) AS omzet FROM v_omzet_harian;

-- ------------------------------------------------------------
-- D.4 Uji WITH CHECK OPTION (ditulis sebagai komentar karena sengaja gagal)
-- Roti Cokelat (MKN-001) stok 6 dari minimum 10, jadi ada di v_barang_menipis.
-- Menaikkan stok menjadi 50 akan mengeluarkan barisnya dari view, sehingga:
--
--   UPDATE v_barang_menipis SET stok_barang = 50 WHERE kode_barang = 'MKN-001';
--   ERROR 1369 (44000): CHECK OPTION failed `kopma_121`.`v_barang_menipis`
--
-- Bukti data tidak berubah (hasil: stok 6, minimum 10):
-- ------------------------------------------------------------
SELECT kode_barang, stok_barang, stok_min_barang
FROM barang
WHERE kode_barang = 'MKN-001';
