-- =====================================================================
-- p13_role_25430121.sql - Role dan akun per peran proyek (Milestone 13)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121
-- Dijalankan sebagai: root (membuat role dan akun butuh hak administrasi).
--
-- PERINGATAN: password TIDAK ditulis di berkas ini. Ganti GANTI_PASSWORD_*
-- dengan password latihan sendiri saat menjalankan perintah secara manual,
-- dan jangan menyimpannya di berkas yang di-commit.
--
-- Hak diberikan HANYA pada view, tidak pada tabel dasar.
-- =====================================================================

-- Petugas sirkulasi
CREATE ROLE IF NOT EXISTS r_petugas_121;
GRANT SELECT ON perpus_121.v_petugas_anggota         TO r_petugas_121;
GRANT SELECT ON perpus_121.v_petugas_belum_kembali   TO r_petugas_121;
GRANT SELECT ON perpus_121.v_petugas_tunggakan_denda TO r_petugas_121;
CREATE USER IF NOT EXISTS 'u_petugas_121'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_PETUGAS';
GRANT r_petugas_121 TO 'u_petugas_121'@'localhost';
SET DEFAULT ROLE r_petugas_121 FOR 'u_petugas_121'@'localhost';

-- Petugas koleksi (boleh mengubah kondisi dan status eksemplar hanya lewat
-- v_eksemplar_rusak, yang dijaga WITH CHECK OPTION)
CREATE ROLE IF NOT EXISTS r_koleksi_121;
GRANT SELECT ON perpus_121.v_koleksi_buku    TO r_koleksi_121;
GRANT SELECT ON perpus_121.v_eksemplar_rusak TO r_koleksi_121;
GRANT UPDATE (kondisi_eksemplar, status_eksemplar)
  ON perpus_121.v_eksemplar_rusak TO r_koleksi_121;
CREATE USER IF NOT EXISTS 'u_koleksi_121'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_KOLEKSI';
GRANT r_koleksi_121 TO 'u_koleksi_121'@'localhost';
SET DEFAULT ROLE r_koleksi_121 FOR 'u_koleksi_121'@'localhost';

-- Kepala perpustakaan (satu-satunya peran yang melihat nomor HP)
CREATE ROLE IF NOT EXISTS r_kepala_121;
GRANT SELECT ON perpus_121.v_kepala_anggota        TO r_kepala_121;
GRANT SELECT ON perpus_121.v_kepala_petugas        TO r_kepala_121;
GRANT SELECT ON perpus_121.v_kepala_pinjam_bulanan TO r_kepala_121;
CREATE USER IF NOT EXISTS 'u_kepala_121'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_KEPALA';
GRANT r_kepala_121 TO 'u_kepala_121'@'localhost';
SET DEFAULT ROLE r_kepala_121 FOR 'u_kepala_121'@'localhost';

-- Pemeriksaan hak
SHOW GRANTS FOR r_petugas_121;
SHOW GRANTS FOR r_koleksi_121;
SHOW GRANTS FOR r_kepala_121;
SHOW GRANTS FOR 'u_petugas_121'@'localhost';
SHOW GRANTS FOR 'u_koleksi_121'@'localhost';
SHOW GRANTS FOR 'u_kepala_121'@'localhost';

-- =====================================================================
-- Bukti per peran (dijalankan sebagai tiap akun, perintah yang sengaja gagal
-- ditulis sebagai komentar). Hasil nyata di XAMPP, 20-12-2026.
--
-- u_petugas_121 (mysql -u u_petugas_121 -p perpus_121):
--   SELECT CURRENT_ROLE();                          -> r_petugas_121
--   SELECT no_hp_anggota FROM anggota LIMIT 1;      -> ERROR 1142 (tabel dasar)
--   SELECT no_hp_anggota FROM v_petugas_anggota;    -> ERROR 1054 (kolom tidak ada)
--   SELECT ... FROM v_petugas_anggota LIMIT 2;      -> A-0101, A-0104
--   SELECT * FROM v_petugas_tunggakan_denda;        -> A-0101 (3 kasus, 60000),
--                                                      A-0170 (1 kasus, 12000)
--   SELECT * FROM v_kepala_anggota LIMIT 1;         -> ERROR 1142 (view peran lain)
--
-- u_koleksi_121:
--   SELECT * FROM v_eksemplar_rusak;                -> EX-0271 (rusak berat),
--                                                      EX-0290 (rusak ringan)
--   SELECT * FROM eksemplar LIMIT 1;                -> ERROR 1142 (tabel dasar)
--   UPDATE v_eksemplar_rusak SET kondisi_eksemplar = 'baik'
--     WHERE kode_eksemplar = 'EX-0271';             -> ERROR 1369 (CHECK OPTION)
--   (EX-0271 tetap rusak berat)
--   SELECT * FROM v_petugas_anggota LIMIT 1;        -> ERROR 1142 (view peran lain)
--
-- u_kepala_121:
--   SELECT no_anggota, no_hp_anggota FROM v_kepala_anggota LIMIT 3;
--                                                   -> nomor HP terlihat (A-0108 NULL)
--   SELECT kode_petugas, no_hp_petugas FROM v_kepala_petugas;  -> 5 petugas
--   SELECT * FROM v_kepala_pinjam_bulanan;          -> 12/21, 17/41, 11/16
--   SELECT * FROM anggota LIMIT 1;                  -> ERROR 1142 (tabel dasar)
-- =====================================================================
