-- =====================================================================
-- install_uts_25430121.sql - Instalasi bersih proyek (UTS Proyek Tahap 1)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
--
-- Membangun seluruh basis data proyek dari nol: DDL (Milestone 5) lalu
-- data sampel (Milestone 6), berurutan, dengan satu perintah SOURCE.
--
-- Cara pakai (jalankan dari folder repositori agar SOURCE menemukan berkas):
--
--   1) Uji instalasi bersih pada basis data baru (akun root/admin):
--        CREATE DATABASE perpus_121_uji
--          CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
--        GRANT ALL PRIVILEGES ON perpus_121_uji.* TO 'dev_121'@'localhost';
--      lalu masuk sebagai dev_121:
--        USE perpus_121_uji;
--        SOURCE install_uts_25430121.sql;
--
--   2) Pasang ulang basis data proyek utama:
--        USE perpus_121;
--        SOURCE install_uts_25430121.sql;
--
-- Basis data tujuan sengaja TIDAK ditulis di skrip ini maupun di p05/p06,
-- supaya skrip yang sama bisa dipasang ke basis data mana pun. Jika belum
-- ada USE, perintah pertama akan gagal dengan "No database selected" dan
-- tidak ada tabel yang tersentuh.
-- =====================================================================

-- Tampilkan ke basis data mana instalasi dilakukan
SELECT DATABASE() AS basis_data_tujuan, CURRENT_USER() AS akun, NOW() AS waktu;

-- Milestone 5: skema (menghapus tabel lama lalu membuat ulang 7 tabel)
SOURCE p05_ddl_25430121.sql;

-- Milestone 6: data sampel berbasis parameter P = 4
SOURCE p06_data_25430121.sql;

-- ---------------------------------------------------------------------
-- Verifikasi instalasi: jumlah baris setiap tabel
-- Harapan: petugas 5, anggota 13, buku 12, eksemplar 23,
--          peminjaman 40, detail_peminjaman 78, denda 15
-- Hasil uji (20-11-2026, basis data kosong perpus_121_uji, MariaDB 10.4.32,
-- sql_mode XAMPP): sesuai harapan, 24 constraint terpasang
-- (7 PK, 7 UNIQUE, 7 FK, 3 CHECK); dipasang ulang dua kali tanpa galat.
-- ---------------------------------------------------------------------
SELECT 'petugas'           AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota',           COUNT(*) FROM anggota
UNION ALL SELECT 'buku',              COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar',         COUNT(*) FROM eksemplar
UNION ALL SELECT 'peminjaman',        COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'denda',             COUNT(*) FROM denda;

-- Ringkasan constraint yang terpasang
-- Harapan: CHECK 3, FOREIGN KEY 7, PRIMARY KEY 7, UNIQUE 7 (total 24)
-- Rincian per tabel: SHOW CREATE TABLE <nama_tabel>;
SELECT CONSTRAINT_TYPE AS jenis_constraint,
       COUNT(*) AS jumlah,
       GROUP_CONCAT(DISTINCT TABLE_NAME ORDER BY TABLE_NAME SEPARATOR ', ') AS tabel
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = DATABASE()
GROUP BY CONSTRAINT_TYPE
ORDER BY CONSTRAINT_TYPE;
