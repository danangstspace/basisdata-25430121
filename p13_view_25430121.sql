-- =====================================================================
-- p13_view_25430121.sql - View per peran proyek (Milestone 13)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121
-- Dijalankan sebagai: dev_121 (pembuat view, DEFINER = dev_121@localhost)
--
-- Peran (dari pelaku di p02_kebutuhan_data_25430121.md):
--   petugas sirkulasi : PB-01 s.d. PB-05 dan PB-10 (anggota, pinjam, denda)
--   petugas koleksi   : PB-06 (buku dan kondisi eksemplar)
--   kepala perpustakaan: PB-07 s.d. PB-09 (anggota, petugas, laporan bulanan)
-- Data pribadi menurut kamus data: no_hp_anggota ("Data pribadi, akses
-- terbatas") dan no_hp_petugas. Kedua kolom itu HANYA ada di view kepala.
-- =====================================================================

USE perpus_121;
SELECT CURRENT_USER() AS akun, NOW() AS waktu, VERSION() AS versi;

-- ---------------------------------------------------------------------
-- Peran petugas sirkulasi
-- ---------------------------------------------------------------------

-- Anggota tanpa nomor HP (no_hp_anggota disembunyikan)
CREATE OR REPLACE VIEW v_petugas_anggota AS
  SELECT id_anggota, no_anggota, nama_anggota, alamat_anggota,
         tanggal_daftar_anggota, status_anggota
  FROM anggota;

-- KI-01: eksemplar yang sedang dipinjam saat ini
CREATE OR REPLACE VIEW v_petugas_belum_kembali AS
  SELECT p.no_peminjaman, a.no_anggota, a.nama_anggota,
         e.kode_eksemplar, b.judul_buku, dp.tanggal_jatuh_tempo
  FROM detail_peminjaman dp
  JOIN peminjaman p ON p.id_peminjaman = dp.id_peminjaman
  JOIN anggota a    ON a.id_anggota    = p.id_anggota
  JOIN eksemplar e  ON e.id_eksemplar  = dp.id_eksemplar
  JOIN buku b       ON b.id_buku       = e.id_buku
  WHERE dp.tanggal_kembali IS NULL;

-- KI-06: anggota dengan denda belum lunas (hanya nilai ringkasan)
CREATE OR REPLACE VIEW v_petugas_tunggakan_denda AS
  SELECT a.no_anggota, a.nama_anggota,
         COUNT(*) AS kasus_denda,
         SUM(dn.jumlah_denda) AS tunggakan
  FROM denda dn
  JOIN detail_peminjaman dp ON dp.id_detail_peminjaman = dn.id_detail_peminjaman
  JOIN peminjaman p         ON p.id_peminjaman         = dp.id_peminjaman
  JOIN anggota a            ON a.id_anggota            = p.id_anggota
  WHERE dn.status_denda = 'belum lunas'
  GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota;

-- ---------------------------------------------------------------------
-- Peran petugas koleksi
-- ---------------------------------------------------------------------

-- Daftar buku (katalog)
CREATE OR REPLACE VIEW v_koleksi_buku AS
  SELECT id_buku, kode_buku, judul_buku, pengarang_buku,
         penerbit_buku, tahun_terbit_buku
  FROM buku;

-- KI-07: eksemplar rusak. WITH CHECK OPTION menolak perubahan kondisi menjadi
-- 'baik' lewat view ini, karena barisnya akan keluar dari view.
CREATE OR REPLACE VIEW v_eksemplar_rusak AS
  SELECT kode_eksemplar, id_buku, kondisi_eksemplar, status_eksemplar
  FROM eksemplar
  WHERE kondisi_eksemplar IN ('rusak ringan', 'rusak berat')
  WITH CHECK OPTION;

-- ---------------------------------------------------------------------
-- Peran kepala perpustakaan
-- ---------------------------------------------------------------------

-- Anggota lengkap, termasuk no_hp_anggota (satu-satunya view yang memuatnya)
CREATE OR REPLACE VIEW v_kepala_anggota AS
  SELECT id_anggota, no_anggota, nama_anggota, alamat_anggota,
         no_hp_anggota, tanggal_daftar_anggota, status_anggota
  FROM anggota;

-- Data petugas, termasuk no_hp_petugas
CREATE OR REPLACE VIEW v_kepala_petugas AS
  SELECT id_petugas, kode_petugas, nama_petugas, no_hp_petugas, status_petugas
  FROM petugas;

-- KI-05 (bagian peminjaman) untuk laporan bulanan: transaksi dan eksemplar per bulan
CREATE OR REPLACE VIEW v_kepala_pinjam_bulanan AS
  SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
         COUNT(DISTINCT p.id_peminjaman) AS transaksi,
         COUNT(*) AS eksemplar
  FROM peminjaman p
  JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
  GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m');

-- ---------------------------------------------------------------------
-- Pemeriksaan isi view
-- Harapan: 13 anggota; 8 belum kembali; tunggakan 2 anggota (A-0101 60000,
-- A-0170 12000); 12 buku; 2 eksemplar rusak; 13 anggota dan 5 petugas
-- di view kepala; 3 bulan (12/21, 17/41, 11/16).
-- Hasil nyata: sesuai harapan (XAMPP, dev_121, 20-12-2026):
--   petugas_anggota 13, belum_kembali 8, penunggak 2, buku 12, eksemplar_rusak 2,
--   kepala_anggota 13, kepala_petugas 5, bulan 3.
-- ---------------------------------------------------------------------
SELECT (SELECT COUNT(*) FROM v_petugas_anggota)         AS petugas_anggota,
       (SELECT COUNT(*) FROM v_petugas_belum_kembali)   AS belum_kembali,
       (SELECT COUNT(*) FROM v_petugas_tunggakan_denda) AS penunggak,
       (SELECT COUNT(*) FROM v_koleksi_buku)            AS buku,
       (SELECT COUNT(*) FROM v_eksemplar_rusak)         AS eksemplar_rusak,
       (SELECT COUNT(*) FROM v_kepala_anggota)          AS kepala_anggota,
       (SELECT COUNT(*) FROM v_kepala_petugas)          AS kepala_petugas,
       (SELECT COUNT(*) FROM v_kepala_pinjam_bulanan)   AS bulan;

-- ---------------------------------------------------------------------
-- Uji WITH CHECK OPTION (ditulis sebagai komentar karena sengaja gagal).
-- EX-0271 rusak berat, jadi ada di v_eksemplar_rusak. Mengubah kondisinya
-- menjadi 'baik' lewat view akan mengeluarkan barisnya, sehingga:
--
--   UPDATE v_eksemplar_rusak SET kondisi_eksemplar = 'baik'
--   WHERE kode_eksemplar = 'EX-0271';
--   ERROR 1369 (44000): CHECK OPTION failed `perpus_121`.`v_eksemplar_rusak`
--
-- Bukti data tidak berubah (hasil: EX-0271 tetap rusak berat, tidak tersedia):
-- ---------------------------------------------------------------------
SELECT kode_eksemplar, kondisi_eksemplar, status_eksemplar
FROM eksemplar
WHERE kode_eksemplar = 'EX-0271';
