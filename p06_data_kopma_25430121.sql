-- =====================================================================
-- Praktikum Basis Data - Modul 6 (DML): Data Sampel Kopma
-- Nama  : Danang Setiawan
-- NIM   : 25430121   Kelas: A
-- Basis : kopma_121
-- Jalankan SETELAH p05_ddl_kopma_25430121.sql (tabel kosong, id mulai 1)
-- =====================================================================

-- D.1.1 Petugas (5 baris) -- induk, tanpa FK
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('K01','Dimas','kasir'),
  ('K02','Sari','kasir'),
  ('K03','Rina','kasir'),
  ('G01','Joko','gudang'),
  ('P01','Ketua Kopma','ketua');

-- D.1.2 Barang (4 baris) -- harga DECIMAL, stok & stok_min ikut aturan AB
INSERT INTO barang (kode_barang, nama_barang, kategori_barang,
                    harga_jual_barang, stok_barang, stok_min_barang) VALUES
  ('ATK-001','Pulpen Gel 0.5','ATK',     4000,120,20),
  ('ATK-002','Buku Tulis 58','ATK',      6500, 80,20),
  ('MNM-001','Air Mineral 600','minuman',4000, 48,24),
  ('MKN-001','Roti Cokelat','makanan',   5000,  6,10);

-- D.1.3 Anggota (3 baris, satu nonaktif) -- untuk UJ-01/UJ-02 dan Latihan E.1
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota,
                     no_hp_anggota, status_anggota, tgl_daftar_anggota) VALUES
  ('AG0001','2541010001','Putri Maharani','Ilmu Komputer','081234500001','aktif',   '2024-08-15'),
  ('AG0002','2541010002','Bagus Nugroho', 'Manajemen',    '081234500002','aktif',   '2025-01-20'),
  ('AG0003','2341010045','Dewi Lestari',  'Akuntansi',    NULL,          'nonaktif','2023-09-10');

-- D.1.4 Pemasok (2 baris)
INSERT INTO pemasok (nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
  ('CV Sinar Pena','081234567001','Jl. Merdeka No. 10, Metro'),
  ('PT Boga Rasa', '081234567002','Jl. Soekarno No. 22, Metro');

-- D.2.3 Kepala nota contoh Modul 2 (buku D.2 langkah 3)
-- id_petugas 3 = Rina (K03, kasir); id_anggota 1 = Putri Maharani (aktif)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas,
                       id_anggota, bayar_penjualan)
VALUES ('PJ-2609-0142', '2026-09-24 10:15:00', 3, 1, 30000);

-- Detail baris 1: harga disalin dari barang saat transaksi (AB-04)
INSERT INTO detail_penjualan (id_penjualan, id_barang,
                              qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 3, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-001';

-- D.2.4 Lengkapi dua barang lain pada nota yang sama
INSERT INTO detail_penjualan (id_penjualan, id_barang,
                              qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-002';

INSERT INTO detail_penjualan (id_penjualan, id_barang,
                              qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT 1, id_barang, 1, harga_jual_barang FROM barang WHERE kode_barang = 'MNM-001';

-- D.2.4 Kurangi stok sesuai qty (WHERE memakai kolom kunci id_barang)
UPDATE barang SET stok_barang = stok_barang - 3 WHERE id_barang = 1;  -- ATK-001
UPDATE barang SET stok_barang = stok_barang - 2 WHERE id_barang = 2;  -- ATK-002
UPDATE barang SET stok_barang = stok_barang - 1 WHERE id_barang = 3;  -- MNM-001