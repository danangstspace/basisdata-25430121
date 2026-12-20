-- ============================================================
-- p13_role_kopma_25430121.sql
-- Praktikum Basis Data - Pertemuan 13: View dan Perancangan Kueri per Peran
-- Nama  : Danang Setiawan
-- NIM   : 25430121
-- Basis data: kopma_121
-- Dijalankan sebagai: root (membuat role dan akun butuh hak administrasi global;
-- sebagai mhs_121 akan muncul ERROR 1227).
--
-- PERINGATAN: password TIDAK ditulis di berkas ini. Ganti
-- GANTI_PASSWORD_KASIR dan GANTI_PASSWORD_KETUA dengan password latihan
-- sendiri saat menjalankan perintah secara manual, dan jangan menyimpannya
-- di berkas yang di-commit.
-- ============================================================

-- D.2 Role kasir: hak hanya ke view, bukan ke tabel dasar
CREATE ROLE IF NOT EXISTS r_kasir_121;
GRANT SELECT ON kopma_121.v_kasir_anggota TO r_kasir_121;
GRANT SELECT ON kopma_121.v_kasir_barang TO r_kasir_121;

-- D.2 Akun kasir, role dijadikan bawaan
CREATE USER IF NOT EXISTS 'kasir_121'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_KASIR';
GRANT r_kasir_121 TO 'kasir_121'@'localhost';
SET DEFAULT ROLE r_kasir_121 FOR 'kasir_121'@'localhost';

-- Pemeriksaan hak (hasil: role hanya punya SELECT pada dua view kasir)
SHOW GRANTS FOR r_kasir_121;
SHOW GRANTS FOR 'kasir_121'@'localhost';

-- ------------------------------------------------------------
-- D.3 Pembuktian pembatasan, dijalankan SEBAGAI kasir_121
-- (login: mysql -u kasir_121 -p kopma_121). Ditulis sebagai komentar karena
-- sebagian perintahnya sengaja menghasilkan galat.
--
--   SELECT CURRENT_USER() AS akun, CURRENT_ROLE() AS peran;
--     -> kasir_121@localhost, r_kasir_121
--   SELECT no_hp_anggota FROM anggota LIMIT 1;
--     -> ERROR 1142: SELECT command denied ... for table `kopma_121`.`anggota`
--   SELECT no_hp_anggota FROM v_kasir_anggota LIMIT 1;
--     -> ERROR 1054: Unknown column 'no_hp_anggota' in 'field list'
--   SELECT no_anggota, nama_anggota, status_anggota FROM v_kasir_anggota LIMIT 2;
--     -> 2 baris (A-0501, A-0502)
--   SELECT * FROM v_kasir_barang LIMIT 2;
--     -> 2 baris (ATK-001, ATK-002)
--   SELECT * FROM v_barang_menipis LIMIT 1;
--     -> ERROR 1142 (view milik peran gudang, bukan kasir)
-- ------------------------------------------------------------

-- ============================================================
-- E.1 Role dan akun ketua: hanya membaca v_omzet_harian dan v_barang_menipis
-- Dijalankan sebagai root.
-- ============================================================
CREATE ROLE IF NOT EXISTS r_ketua_121;
GRANT SELECT ON kopma_121.v_omzet_harian TO r_ketua_121;
GRANT SELECT ON kopma_121.v_barang_menipis TO r_ketua_121;

CREATE USER IF NOT EXISTS 'ketua_121'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_KETUA';
GRANT r_ketua_121 TO 'ketua_121'@'localhost';
SET DEFAULT ROLE r_ketua_121 FOR 'ketua_121'@'localhost';

SHOW GRANTS FOR r_ketua_121;
SHOW GRANTS FOR 'ketua_121'@'localhost';

-- Pembuktian SEBAGAI ketua_121 (login: mysql -u ketua_121 -p kopma_121),
-- ditulis sebagai komentar karena sebagian perintah sengaja menghasilkan galat:
--
--   SELECT CURRENT_USER() AS akun, CURRENT_ROLE() AS peran;
--     -> ketua_121@localhost, r_ketua_121
--   SELECT * FROM v_omzet_harian LIMIT 2;
--     -> 2 baris (2026-09-01 1 nota 10500; 2026-09-02 2 nota 59000)
--   SELECT COUNT(*) AS barang_menipis FROM v_barang_menipis;
--     -> 7
--   SELECT * FROM v_kasir_anggota LIMIT 1;
--     -> ERROR 1142 (view milik peran kasir)
--   SELECT * FROM penjualan LIMIT 1;
--     -> ERROR 1142 (tabel dasar)

-- ============================================================
-- E.2 Kasir berhenti bekerja: cabut role dan kunci akun
-- Dijalankan sebagai root. REVOKE mencabut hak, ACCOUNT LOCK menolak login.
-- ============================================================
REVOKE r_kasir_121 FROM 'kasir_121'@'localhost';
ALTER USER 'kasir_121'@'localhost' ACCOUNT LOCK;

SHOW GRANTS FOR 'kasir_121'@'localhost';
SHOW CREATE USER 'kasir_121'@'localhost'\G

-- Bukti: mencoba login sebagai kasir_121 (mysql -u kasir_121 -p kopma_121)
--   -> ERROR 4151 (HY000): Access denied, this account is locked
--
-- Pemulihan bila diperlukan:
--   ALTER USER 'kasir_121'@'localhost' ACCOUNT UNLOCK;
--   GRANT r_kasir_121 TO 'kasir_121'@'localhost';
