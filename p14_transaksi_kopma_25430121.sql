-- ============================================================
-- p14_transaksi_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 14: Transaksi dan Integritas Data
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121 (akun mhs_121), mesin InnoDB
--
-- CATATAN PENTING
--   * Skenario bertanda [PERMANEN] sudah dijalankan SEKALI (21-24 Des 2026) dan
--     ditulis sebagai komentar beserta hasilnya. Jangan dijalankan ulang:
--     keduanya mengubah data secara permanen.
--   * Skenario bertanda [GALAT] atau [DUA JENDELA] sengaja ditulis sebagai
--     komentar karena menghasilkan galat atau butuh dua sesi.
--   * Skenario D.1 bagian A juga ditulis sebagai komentar (nomor nota yang
--     dipakainya sudah disimpan oleh D.1 bagian B).
--   * Skenario yang tidak diberi tanda (D.2 bagian A dan D.4 bagian 1) aman
--     dijalankan ulang: selalu berakhir ROLLBACK atau dibersihkan kembali.
--   * P = 4 (NIM 25430121), jadi batas item per nota = P + 2 = 6.
-- ============================================================

USE kopma_121;
SELECT CURRENT_USER() AS akun, NOW() AS waktu, @@autocommit AS autocommit;

-- Kondisi sesudah semua langkah D: stok MKN-001 = 4, stok ATK-001 = 58,
-- nota = 31, detail penjualan = 61.

-- ------------------------------------------------------------
-- D.1 bagian A [DIJALANKAN SEKALI]: penjualan 10 Roti Cokelat dibatalkan
-- Ditulis sebagai komentar karena nomor nota PJ-2611-0900 kemudian dipakai
-- dan disimpan permanen oleh bagian B, sehingga menjalankannya lagi
-- menghasilkan ERROR 1062 (nomor nota ganda).
-- Syarat stok ditulis di dalam UPDATE (AND stok_barang >= 10), lalu
-- ROW_COUNT() = 0 menjadi dasar keputusan ROLLBACK.
-- Hasil: baris_stok_berubah 0; nota dan detail sementara ada (1 dan 1) tetapi
-- setelah ROLLBACK nota_uji 0 dan stok tetap 6.
--
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 50000);
--   SET @id := LAST_INSERT_ID();
--   INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
--   SELECT @id, id_barang, 10, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
--   UPDATE barang SET stok_barang = stok_barang - 10
--   WHERE kode_barang = 'MKN-001' AND stok_barang >= 10;
--   SELECT ROW_COUNT() AS baris_stok_berubah;      -- 0
--   SELECT @@in_transaction AS dalam_transaksi;    -- 1
--   ROLLBACK;
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- D.1 bagian B [PERMANEN]: penjualan 2 Roti Cokelat disimpan (stok 6 -> 4)
-- Hasil: baris_stok_berubah 1, id_nota 32, setelah COMMIT nota PJ-2611-0900
-- tersimpan (qty 2, harga 5000) dan stok MKN-001 = 4.
--
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 50000);
--   SET @id := LAST_INSERT_ID();
--   INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
--   SELECT @id, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
--   UPDATE barang SET stok_barang = stok_barang - 2
--   WHERE kode_barang = 'MKN-001' AND stok_barang >= 2;
--   SELECT ROW_COUNT() AS baris_stok_berubah;      -- 1
--   COMMIT;
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- D.2 bagian A: UPDATE stok tanpa constraint (tidak ada CHECK di skema saya)
-- Hasil: tidak ada galat; stok sementara -6, setelah ROLLBACK kembali 4.
-- ------------------------------------------------------------
START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang - 10 WHERE kode_barang = 'MKN-001';
SELECT ROW_COUNT() AS baris_berubah, @@in_transaction AS dalam_transaksi;
SELECT kode_barang, stok_barang FROM barang WHERE kode_barang = 'MKN-001';
ROLLBACK;
SELECT kode_barang, stok_barang, @@in_transaction AS dalam_transaksi
FROM barang WHERE kode_barang = 'MKN-001';

-- ------------------------------------------------------------
-- D.2 bagian B [GALAT]: galat di tengah transaksi tidak menutup transaksi
--
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0901', '2026-11-01 10:00:00', 3, 4, 10000);
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0901', '2026-11-01 10:05:00', 3, 4, 20000);
--   -> ERROR 1062 (23000): Duplicate entry 'PJ-2611-0901' for key 'uq_penjualan_nota'
--   SELECT @@in_transaction;     -- 1 (transaksi masih terbuka)
--   SELECT COUNT(*) FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901';  -- 1
--   ROLLBACK;
--   SELECT COUNT(*) FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901';  -- 0
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- D.3 [DUA JENDELA]: simulasi listrik padam
-- Jendela 1 (kasir):
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0902', '2026-11-01 11:00:00', 3, 4, 10000);
--   SET @id := LAST_INSERT_ID();
--   INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
--   SELECT @id, id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-001';
--   SELECT @@in_transaction;     -- 1; nota 32, detail 62 (hanya terlihat di jendela ini)
--   (jendela ini ditutup tanpa COMMIT)
-- Jendela 2 (pemeriksa), sebelum dan sesudah jendela 1 ditutup:
--   SELECT COUNT(*) FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';  -- 0
--   nota 31, detail 61; setelah ditutup tetap 0 / 31 / 61 dan stok ATK-001 57.
-- Kesimpulan: perubahan yang belum di-COMMIT tidak terlihat sesi lain (isolasi)
-- dan dibatalkan otomatis saat klien terputus (atomisitas).
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- D.4 bagian 1: DDL di tengah transaksi menyebabkan commit implisit
-- Hasil: dalam_transaksi 1 sebelum CREATE TABLE dan 0 sesudahnya; nota uji
-- tetap ada setelah ROLLBACK (1); setelah pembersihan nota_uji 0, tabel_uji 0,
-- nota kembali 31.
-- ------------------------------------------------------------
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0903', '2026-11-01 12:00:00', 3, 4, 10000);
SELECT @@in_transaction AS dalam_transaksi_sebelum_ddl;

CREATE TABLE uji_commit (x INT);
SELECT @@in_transaction AS dalam_transaksi_sesudah_ddl;

ROLLBACK;
SELECT COUNT(*) AS nota_uji_masih_ada FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0903';

-- pembersihan
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0903';
DROP TABLE uji_commit;
SELECT (SELECT COUNT(*) FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0903') AS nota_uji,
       (SELECT COUNT(*) FROM information_schema.tables
         WHERE table_schema = 'kopma_121' AND table_name = 'uji_commit') AS tabel_uji,
       (SELECT COUNT(*) FROM penjualan) AS nota;

-- ------------------------------------------------------------
-- D.4 bagian 2 [PERMANEN]: SAVEPOINT (stok ATK-001 57 -> 58)
-- Hasil: stok_awal 57; stok_sebelum_rollback_to 158; stok_sesudah_rollback_to 58
-- dengan dalam_transaksi 1; stok_akhir 58 dengan dalam_transaksi 0.
--
--   START TRANSACTION;
--   UPDATE barang SET stok_barang = stok_barang + 1 WHERE kode_barang = 'ATK-001';
--   SAVEPOINT setelah_satu;
--   UPDATE barang SET stok_barang = stok_barang + 100 WHERE kode_barang = 'ATK-001';
--   ROLLBACK TO SAVEPOINT setelah_satu;
--   COMMIT;
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- E.1 bagian A: penerimaan barang batal jika status bukan 'dipesan'
-- Uji pada id_pembelian = 1 (status sudah 'diterima').
-- Hasil: baris_pembelian_berubah 0, dalam_transaksi 1, lalu ROLLBACK.
-- ------------------------------------------------------------
START TRANSACTION;
UPDATE pembelian
SET status_pembelian = 'diterima'
WHERE id_pembelian = 1 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS baris_pembelian_berubah, @@in_transaction AS dalam_transaksi;
ROLLBACK;

-- ------------------------------------------------------------
-- E.1 bagian B [PERMANEN]: penerimaan barang status 'dipesan' -> 'diterima'
-- Uji pada id_pembelian = 26 (F-2610-026). Ditulis sebagai komentar karena
-- mengubah status menjadi 'diterima' dan menambah stok secara permanen.
--
--   START TRANSACTION;
--   UPDATE pembelian
--   SET status_pembelian = 'diterima'
--   WHERE id_pembelian = 26 AND status_pembelian = 'dipesan';
--   SELECT ROW_COUNT() AS baris_pembelian_berubah, @@in_transaction AS dalam_transaksi;
--   UPDATE barang b
--   JOIN detail_pembelian dp ON dp.id_barang = b.id_barang
--   SET b.stok_barang = b.stok_barang + dp.qty_detail_pembelian
--   WHERE dp.id_pembelian = 26;
--   COMMIT;
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- E.2 bagian A [PERMANEN]: nota tiga barang dengan batas P + 2 = 6
-- Ditulis sebagai komentar karena menyimpan nota PJ-2611-0904 dan mengurangi
-- stok tiga barang secara permanen (jumlah_item = 3 <= 6 -> COMMIT).
--
--   START TRANSACTION;
--   INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
--   VALUES ('PJ-2611-0904', '2026-11-01 13:00:00', 3, 4, 20000);
--   SET @id := LAST_INSERT_ID();
--   INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
--   SELECT @id, id_barang, 1, harga_jual_barang
--   FROM barang WHERE kode_barang IN ('ATK-001', 'ATK-002', 'MNM-001');
--   SELECT COUNT(*) AS jumlah_item,
--          IF(COUNT(*) <= 6, 'AMAN', 'MELEBIHI BATAS') AS status_batas,
--          @@in_transaction AS dalam_transaksi
--   FROM detail_penjualan WHERE id_penjualan = @id;
--   UPDATE barang b
--   JOIN detail_penjualan d ON d.id_barang = b.id_barang
--   SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
--   WHERE d.id_penjualan = @id AND b.stok_barang >= d.qty_detail_penjualan;
--   SELECT ROW_COUNT() AS baris_stok_berubah;      -- 3
--   COMMIT;
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- E.2 bagian B: nota melebihi batas item P + 2 = 6 dibatalkan (7 > 6)
-- Hasil: jumlah_item 7, status_batas 'MELEBIHI BATAS', dalam_transaksi 1,
-- setelah ROLLBACK nota_batal_masih_ada = 0.
-- ------------------------------------------------------------
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0905', '2026-11-01 13:15:00', 3, 4, 50000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 1, harga_jual_barang
FROM barang ORDER BY id_barang LIMIT 7;
SELECT COUNT(*) AS jumlah_item,
       IF(COUNT(*) <= 6, 'AMAN', 'MELEBIHI BATAS') AS status_batas,
       @@in_transaction AS dalam_transaksi
FROM detail_penjualan WHERE id_penjualan = @id;
ROLLBACK;
SELECT COUNT(*) AS nota_batal_masih_ada FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0905';
