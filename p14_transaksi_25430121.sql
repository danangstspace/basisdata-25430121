-- =====================================================================
-- p14_transaksi_25430121.sql  -  Transaksi Bisnis Utama (Milestone 14)
-- Proyek : Perpustakaan Pakde DS
-- Nama   : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis  : perpus_121 (akun dev_121), mesin InnoDB
-- P = 4  -> batas maksimal item per peminjaman = P + 2 = 6 (AB-02)
--
-- PELUNASAN UTANG DESAIN (Pertemuan 5-6):
--   * AB-01 : Anggota wajib berstatus 'aktif' (syarat di INSERT peminjaman)
--   * AB-02 : Maksimal P + 2 = 6 eksemplar per peminjaman (cek COUNT(*) <= 6)
--   * AB-06 : Eksemplar wajib 'tersedia' dan 'baik' (syarat di UPDATE eksemplar)
--   * AB-07 : Satu eksemplar tidak boleh dipinjam aktif ganda (syarat status_eksemplar)
--   * AB-12 : Anggota tidak boleh punya denda 'belum lunas' (NOT EXISTS di INSERT)
--   * AB-13 : Minimal 1 eksemplar per peminjaman (kepala + detail satu transaksi, COUNT(*) >= 1)
-- =====================================================================

USE perpus_121;
SELECT CURRENT_USER() AS akun, NOW() AS waktu, @@autocommit AS autocommit;

-- ---------------------------------------------------------------------
-- SKENARIO 1 [PERMANEN - DIJALANKAN SEKALI]: Peminjaman valid -> COMMIT
-- Anggota A-0125 (Sugeng, aktif, tanpa denda belum lunas), petugas PT-002,
-- meminjam 2 eksemplar tersedia & baik (EX-0101, EX-0145).
-- Ditulis sebagai komentar karena sudah dijalankan sekali dan menyimpan
-- PMJ-261226-001 secara permanen (menjalankan ulang akan memicu ERROR 1062).
-- Hasil nyata: kepala_tersimpan = 1, jumlah_item = 2 ('VALID'),
-- eksemplar_diubah = 2, dalam_transaksi = 1 sebelum COMMIT dan 0 sesudahnya;
-- EX-0101 dan EX-0145 berstatus 'dipinjam' dengan jatuh tempo 2027-01-02.
--
--   START TRANSACTION;
--   INSERT INTO peminjaman (no_peminjaman, tanggal_jam_peminjaman, id_anggota, id_petugas)
--   SELECT 'PMJ-261226-001', '2026-12-26 10:00:00', a.id_anggota, pt.id_petugas
--   FROM anggota a
--   JOIN petugas pt ON pt.kode_petugas = 'PT-002' AND pt.status_petugas = 'aktif'
--   WHERE a.no_anggota = 'A-0125'
--     AND a.status_anggota = 'aktif'
--     AND NOT EXISTS (
--         SELECT 1
--         FROM peminjaman p2
--         JOIN detail_peminjaman dp2 ON dp2.id_peminjaman = p2.id_peminjaman
--         JOIN denda d2 ON d2.id_detail_peminjaman = dp2.id_detail_peminjaman
--         WHERE p2.id_anggota = a.id_anggota AND d2.status_denda = 'belum lunas'
--     );
--   SELECT ROW_COUNT() AS kepala_tersimpan, @@in_transaction AS dalam_transaksi;
--   SET @id_pmj := LAST_INSERT_ID();
--   INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tanggal_jatuh_tempo)
--   SELECT @id_pmj, e.id_eksemplar, DATE_ADD('2026-12-26', INTERVAL 7 DAY)
--   FROM eksemplar e
--   WHERE e.kode_eksemplar IN ('EX-0101', 'EX-0145')
--     AND e.status_eksemplar = 'tersedia'
--     AND e.kondisi_eksemplar = 'baik';
--   SELECT COUNT(*) AS jumlah_item,
--          IF(COUNT(*) BETWEEN 1 AND 6, 'VALID', 'BATAL') AS status_batas
--   FROM detail_peminjaman WHERE id_peminjaman = @id_pmj;
--   UPDATE eksemplar e
--   JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
--   SET e.status_eksemplar = 'dipinjam'
--   WHERE dp.id_peminjaman = @id_pmj
--     AND e.status_eksemplar = 'tersedia'
--     AND e.kondisi_eksemplar = 'baik';
--   SELECT ROW_COUNT() AS eksemplar_diubah, @@in_transaction AS dalam_transaksi;
--   COMMIT;
-- ---------------------------------------------------------------------

-- ---------------------------------------------------------------------
-- SKENARIO 2A: Melanggar AB-02 (melebihi batas P + 2 = 6 item) -> ROLLBACK
-- Meminjam 7 eksemplar sekaligus (melunasi utang desain UJ-11 Modul 6).
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO peminjaman (no_peminjaman, tanggal_jam_peminjaman, id_anggota, id_petugas)
SELECT 'PMJ-261226-002', '2026-12-26 10:15:00', a.id_anggota, pt.id_petugas
FROM anggota a
JOIN petugas pt ON pt.kode_petugas = 'PT-002' AND pt.status_petugas = 'aktif'
WHERE a.no_anggota = 'A-0104' AND a.status_anggota = 'aktif';

SET @id_pmj2 := LAST_INSERT_ID();

INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tanggal_jatuh_tempo)
SELECT @id_pmj2, e.id_eksemplar, DATE_ADD('2026-12-26', INTERVAL 7 DAY)
FROM eksemplar e
WHERE e.kode_eksemplar IN ('EX-0146','EX-0202','EX-0210','EX-0212','EX-0230','EX-0240','EX-0241')
  AND e.status_eksemplar = 'tersedia'
  AND e.kondisi_eksemplar = 'baik';

SELECT COUNT(*) AS jumlah_item,
       IF(COUNT(*) BETWEEN 1 AND 6, 'VALID', 'MELEBIHI BATAS (ROLLBACK)') AS status_batas,
       @@in_transaction AS dalam_transaksi
FROM detail_peminjaman
WHERE id_peminjaman = @id_pmj2;

ROLLBACK;

SELECT COUNT(*) AS peminjaman_batal_masih_ada
FROM peminjaman WHERE no_peminjaman = 'PMJ-261226-002';

-- ---------------------------------------------------------------------
-- SKENARIO 2B: Melanggar AB-06 / AB-07 (eksemplar sedang dipinjam) -> ROLLBACK
-- Mencoba meminjam EX-0102 yang berstatus 'dipinjam'.
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO peminjaman (no_peminjaman, tanggal_jam_peminjaman, id_anggota, id_petugas)
SELECT 'PMJ-261226-003', '2026-12-26 10:30:00', a.id_anggota, pt.id_petugas
FROM anggota a
JOIN petugas pt ON pt.kode_petugas = 'PT-001' AND pt.status_petugas = 'aktif'
WHERE a.no_anggota = 'A-0156' AND a.status_anggota = 'aktif';

SET @id_pmj3 := LAST_INSERT_ID();

INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tanggal_jatuh_tempo)
SELECT @id_pmj3, e.id_eksemplar, DATE_ADD('2026-12-26', INTERVAL 7 DAY)
FROM eksemplar e
WHERE e.kode_eksemplar = 'EX-0102';

UPDATE eksemplar e
JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
SET e.status_eksemplar = 'dipinjam'
WHERE dp.id_peminjaman = @id_pmj3
  AND e.status_eksemplar = 'tersedia'
  AND e.kondisi_eksemplar = 'baik';

SELECT ROW_COUNT() AS eksemplar_diubah, @@in_transaction AS dalam_transaksi;
-- Karena eksemplar_diubah = 0 (EX-0102 tidak tersedia), transaksi dibatalkan:
ROLLBACK;

SELECT COUNT(*) AS peminjaman_ex_dipinjam_masih_ada
FROM peminjaman WHERE no_peminjaman = 'PMJ-261226-003';

-- ---------------------------------------------------------------------
-- SKENARIO 2C: Melanggar AB-12 (anggota punya denda 'belum lunas') -> ROLLBACK
-- Anggota A-0101 (Rahmat Hidayat) masih memiliki denda belum lunas.
-- ---------------------------------------------------------------------
START TRANSACTION;

INSERT INTO peminjaman (no_peminjaman, tanggal_jam_peminjaman, id_anggota, id_petugas)
SELECT 'PMJ-261226-004', '2026-12-26 10:45:00', a.id_anggota, pt.id_petugas
FROM anggota a
JOIN petugas pt ON pt.kode_petugas = 'PT-001' AND pt.status_petugas = 'aktif'
WHERE a.no_anggota = 'A-0101'
  AND a.status_anggota = 'aktif'
  AND NOT EXISTS (
      SELECT 1
      FROM peminjaman p2
      JOIN detail_peminjaman dp2 ON dp2.id_peminjaman = p2.id_peminjaman
      JOIN denda d2 ON d2.id_detail_peminjaman = dp2.id_detail_peminjaman
      WHERE p2.id_anggota = a.id_anggota AND d2.status_denda = 'belum lunas'
  );

SELECT ROW_COUNT() AS kepala_tersimpan, @@in_transaction AS dalam_transaksi;
-- Karena kepala_tersimpan = 0 (A-0101 punya denda belum lunas), batalkan:
ROLLBACK;
