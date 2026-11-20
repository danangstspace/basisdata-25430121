-- =====================================================================
-- p06_data_25430121.sql  -  Data sampel proyek (Milestone 6)
-- Proyek : Perpustakaan Pakde DS
-- Nama   : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis  : perpus_121
-- P = 4  -> maks 6 eksemplar/peminjaman (AB-02), denda Rp4.000/hari (AB-08),
--           transaksi utama minimal 10 x P = 40 peminjaman
-- Jalankan SETELAH p05_ddl_25430121.sql (tabel kosong, id mulai 1)
-- =====================================================================
-- Basis data tujuan dipilih oleh pemanggil (lihat install_uts_25430121.sql),
-- jadi skrip ini bisa dipasang ke perpus_121 maupun perpus_121_uji.
-- Jika dijalankan sendiri: USE perpus_121; lalu SOURCE berkas ini.

-- F.1.1 Petugas (5 baris): 3 aktif + 2 nonaktif (sudah berhenti, riwayatnya tetap ada)
INSERT INTO petugas (kode_petugas, nama_petugas, no_hp_petugas, status_petugas) VALUES
  ('PT-001', 'Yono', '081298765432', 'aktif'),
  ('PT-002', 'Sri Wahyuni', '081377120458', 'aktif'),
  ('PT-003', 'Bambang Kurniawan', '085266341907', 'aktif'),
  ('PT-004', 'Lestari Handayani', '082182553016', 'nonaktif'),
  ('PT-005', 'Wawan Setiadi', '081540978123', 'nonaktif');

-- F.1.2 Anggota (13 baris): 11 aktif + 2 nonaktif
INSERT INTO anggota (no_anggota, nama_anggota, alamat_anggota, no_hp_anggota,
                     tanggal_daftar_anggota, status_anggota) VALUES
  ('A-0101', 'Rahmat Hidayat', 'RT 01/RW 01 Desa Sukamaju', '081279340112', '2025-01-14', 'aktif'),
  ('A-0104', 'Siti Aminah', 'RT 02/RW 01 Desa Sukamaju', '085768221904', '2025-02-03', 'aktif'),
  ('A-0108', 'Suparman', 'RT 04/RW 02 Desa Sukamaju', NULL, '2024-04-22', 'nonaktif'),
  ('A-0110', 'Fajar Nugraha', 'RT 03/RW 01 Desa Sukamaju', '082371650048', '2025-03-21', 'aktif'),
  ('A-0112', 'Endang Susilowati', 'RT 01/RW 03 Desa Sukamaju', '081366905271', '2024-11-03', 'nonaktif'),
  ('A-0117', 'Wulan Sari', 'RT 05/RW 02 Desa Sukamaju', '089627714530', '2025-05-09', 'aktif'),
  ('A-0125', 'Sugeng', 'RT 02/RW 03 Desa Sukamaju', '081279015586', '2025-06-16', 'aktif'),
  ('A-0131', 'Yusuf Maulana', 'RT 03/RW 02 Desa Sukamaju', '085380462217', '2025-07-02', 'aktif'),
  ('A-0138', 'Ratna Kumalasari', 'RT 04/RW 01 Desa Sukamaju', '082269318840', '2025-08-19', 'aktif'),
  ('A-0142', 'Teguh Santoso', 'RT 01/RW 02 Desa Sukamaju', NULL, '2025-11-05', 'aktif'),
  ('A-0150', 'Nur Aisyah', 'RT 05/RW 03 Desa Sukamaju', '081958207663', '2026-01-12', 'aktif'),
  ('A-0156', 'Ilham Saputra', 'RT 02/RW 02 Desa Sukamaju', '087745102398', '2026-03-27', 'aktif'),
  ('A-0170', 'Rizky Firmansyah', 'RT 03/RW 03 Desa Sukamaju', '085609873314', '2026-08-20', 'aktif');

-- F.1.3 Buku (12 judul)
INSERT INTO buku (kode_buku, judul_buku, pengarang_buku, penerbit_buku, tahun_terbit_buku) VALUES
  ('BK-0101', 'Basis Data Dasar', 'Abdul Karim', 'Informatika Press', 2024),
  ('BK-0102', 'Pemrograman Dasar', 'Hendro Wibisono', 'Informatika Press', 2023),
  ('BK-0103', 'Algoritma dan Pemrograman', 'Lina Marlina', 'Penerbit Cakrawala', 2022),
  ('BK-0104', 'Budidaya Lele di Pekarangan', 'Slamet Riyadi', 'Agro Mandiri', 2021),
  ('BK-0105', 'Pertanian Organik untuk Pemula', 'Sumarni', 'Agro Mandiri', 2023),
  ('BK-0106', 'Kumpulan Cerita Rakyat Lampung', 'Tim Sastra Sai Bumi', 'Pustaka Ruwa Jurai', 2020),
  ('BK-0107', 'Matematika SMP Kelas VIII', 'Dwi Ratnasari', 'Penerbit Cakrawala', 2022),
  ('BK-0108', 'Bahasa Inggris Sehari-hari', 'Andi Pratama', 'Lingua Media', 2024),
  ('BK-0109', 'Kesehatan Ibu dan Anak', 'Maya Puspita', 'Sehat Sentosa', 2021),
  ('BK-0110', 'Sejarah Desa dan Kearifan Lokal', 'Paidi Suryono', 'Pustaka Ruwa Jurai', 2019),
  ('BK-0111', 'Kewirausahaan UMKM Desa', 'Yudi Hartono', 'Ekonomi Rakyat Press', 2025),
  ('BK-0112', 'Atlas Indonesia dan Dunia', 'Tim Geografi Nusantara', 'Peta Nusantara', 2023);

-- F.1.4 Eksemplar (23 salinan fisik). id_buku diambil dari kode_buku (INSERT ... SELECT),
-- jadi kita tidak menebak nilai id. Status awal 'tersedia', kecuali yang rusak.
-- Status 'dipinjam' diisi di F.2 setelah transaksi tercatat.
INSERT INTO eksemplar (kode_eksemplar, id_buku, kondisi_eksemplar, status_eksemplar,
                       tanggal_masuk_eksemplar, asal_perolehan_eksemplar)
SELECT x.kode, b.id_buku, x.kondisi, x.status_eks, x.tgl_masuk, x.asal
FROM (
        SELECT 'EX-0101' AS kode, 'BK-0102' AS kode_buku, 'baik' AS kondisi, 'tersedia' AS status_eks, '2024-02-12' AS tgl_masuk, 'Pengadaan' AS asal
  UNION ALL SELECT 'EX-0102', 'BK-0102', 'baik', 'tersedia', '2024-02-12', 'Pengadaan'
  UNION ALL SELECT 'EX-0145', 'BK-0101', 'baik', 'tersedia', '2024-08-05', 'Pengadaan'
  UNION ALL SELECT 'EX-0146', 'BK-0101', 'baik', 'tersedia', '2025-09-18', 'Sumbangan'
  UNION ALL SELECT 'EX-0202', 'BK-0103', 'baik', 'tersedia', '2023-03-06', 'Sumbangan'
  UNION ALL SELECT 'EX-0203', 'BK-0103', 'baik', 'tersedia', '2024-07-22', 'Pengadaan'
  UNION ALL SELECT 'EX-0210', 'BK-0104', 'baik', 'tersedia', '2022-05-30', 'Sumbangan'
  UNION ALL SELECT 'EX-0211', 'BK-0104', 'baik', 'tersedia', '2022-05-30', 'Sumbangan'
  UNION ALL SELECT 'EX-0212', 'BK-0104', 'baik', 'tersedia', '2025-01-09', 'Pengadaan'
  UNION ALL SELECT 'EX-0220', 'BK-0105', 'baik', 'tersedia', '2024-01-15', 'Pengadaan'
  UNION ALL SELECT 'EX-0221', 'BK-0105', 'baik', 'tersedia', '2026-01-15', 'Pengadaan'
  UNION ALL SELECT 'EX-0230', 'BK-0106', 'baik', 'tersedia', '2021-10-04', 'Sumbangan'
  UNION ALL SELECT 'EX-0231', 'BK-0106', 'baik', 'tersedia', '2023-06-19', 'Sumbangan'
  UNION ALL SELECT 'EX-0240', 'BK-0107', 'baik', 'tersedia', '2023-07-10', 'Pengadaan'
  UNION ALL SELECT 'EX-0241', 'BK-0107', 'baik', 'tersedia', '2023-07-10', 'Pengadaan'
  UNION ALL SELECT 'EX-0242', 'BK-0107', 'baik', 'tersedia', '2023-07-10', 'Pengadaan'
  UNION ALL SELECT 'EX-0250', 'BK-0108', 'baik', 'tersedia', '2025-02-24', 'Pengadaan'
  UNION ALL SELECT 'EX-0251', 'BK-0108', 'baik', 'tersedia', '2025-02-24', 'Sumbangan'
  UNION ALL SELECT 'EX-0260', 'BK-0109', 'baik', 'tersedia', '2022-11-07', 'Sumbangan'
  UNION ALL SELECT 'EX-0270', 'BK-0110', 'baik', 'tersedia', '2020-08-17', 'Sumbangan'
  UNION ALL SELECT 'EX-0271', 'BK-0110', 'rusak berat', 'tidak tersedia', '2020-08-17', 'Sumbangan'
  UNION ALL SELECT 'EX-0280', 'BK-0111', 'baik', 'tersedia', '2026-02-02', 'Pengadaan'
  UNION ALL SELECT 'EX-0290', 'BK-0112', 'rusak ringan', 'tidak tersedia', '2023-09-25', 'Sumbangan'
) AS x
JOIN buku b ON b.kode_buku = x.kode_buku
ORDER BY x.kode;

-- =====================================================================
-- BAGIAN F.2 - TRANSAKSI (tempel di BAWAH bagian F.1 pada p06_data_25430121.sql)
-- 40 peminjaman (6 Agu - 22 Okt 2026, 33 tanggal berbeda), 78 detail, 15 denda
-- Data dicatat sampai 24 Oktober 2026.
-- =====================================================================

-- F.2.1 Peminjaman (40 transaksi, Agustus-Oktober 2026)
-- id_anggota & id_petugas diambil dari kode alami (no_anggota, kode_petugas).
INSERT INTO peminjaman (no_peminjaman, tanggal_jam_peminjaman, id_anggota, id_petugas)
SELECT x.no_pmj, x.waktu, a.id_anggota, t.id_petugas
FROM (
        SELECT 'PMJ-260806-001' AS no_pmj, '2026-08-06 09:40:00' AS waktu, 'A-0110' AS no_ang, 'PT-004' AS kode_ptg
  UNION ALL SELECT 'PMJ-260807-001', '2026-08-07 09:40:00', 'A-0131', 'PT-005'
  UNION ALL SELECT 'PMJ-260807-002', '2026-08-07 15:45:00', 'A-0104', 'PT-004'
  UNION ALL SELECT 'PMJ-260808-001', '2026-08-08 12:50:00', 'A-0142', 'PT-005'
  UNION ALL SELECT 'PMJ-260810-001', '2026-08-10 13:10:00', 'A-0104', 'PT-005'
  UNION ALL SELECT 'PMJ-260815-001', '2026-08-15 11:30:00', 'A-0142', 'PT-004'
  UNION ALL SELECT 'PMJ-260819-001', '2026-08-19 10:30:00', 'A-0125', 'PT-005'
  UNION ALL SELECT 'PMJ-260821-001', '2026-08-21 10:05:00', 'A-0110', 'PT-002'
  UNION ALL SELECT 'PMJ-260821-002', '2026-08-21 15:45:00', 'A-0125', 'PT-002'
  UNION ALL SELECT 'PMJ-260826-001', '2026-08-26 13:45:00', 'A-0131', 'PT-005'
  UNION ALL SELECT 'PMJ-260827-001', '2026-08-27 14:30:00', 'A-0138', 'PT-004'
  UNION ALL SELECT 'PMJ-260831-001', '2026-08-31 11:05:00', 'A-0142', 'PT-002'
  UNION ALL SELECT 'PMJ-260904-001', '2026-09-04 08:05:00', 'A-0170', 'PT-001'
  UNION ALL SELECT 'PMJ-260905-001', '2026-09-05 14:10:00', 'A-0131', 'PT-003'
  UNION ALL SELECT 'PMJ-260907-001', '2026-09-07 15:35:00', 'A-0142', 'PT-005'
  UNION ALL SELECT 'PMJ-260909-001', '2026-09-09 13:55:00', 'A-0142', 'PT-003'
  UNION ALL SELECT 'PMJ-260911-001', '2026-09-11 13:10:00', 'A-0150', 'PT-001'
  UNION ALL SELECT 'PMJ-260912-001', '2026-09-12 12:40:00', 'A-0110', 'PT-003'
  UNION ALL SELECT 'PMJ-260914-001', '2026-09-14 13:50:00', 'A-0117', 'PT-002'
  UNION ALL SELECT 'PMJ-260915-001', '2026-09-15 15:25:00', 'A-0101', 'PT-001'
  UNION ALL SELECT 'PMJ-260915-002', '2026-09-15 15:55:00', 'A-0131', 'PT-003'
  UNION ALL SELECT 'PMJ-260916-001', '2026-09-16 15:15:00', 'A-0117', 'PT-002'
  UNION ALL SELECT 'PMJ-260917-001', '2026-09-17 13:50:00', 'A-0104', 'PT-001'
  UNION ALL SELECT 'PMJ-260918-001', '2026-09-18 14:50:00', 'A-0104', 'PT-002'
  UNION ALL SELECT 'PMJ-260924-001', '2026-09-24 09:55:00', 'A-0110', 'PT-001'
  UNION ALL SELECT 'PMJ-260925-001', '2026-09-25 15:50:00', 'A-0110', 'PT-002'
  UNION ALL SELECT 'PMJ-260926-001', '2026-09-26 09:40:00', 'A-0110', 'PT-003'
  UNION ALL SELECT 'PMJ-260930-001', '2026-09-30 10:40:00', 'A-0104', 'PT-003'
  UNION ALL SELECT 'PMJ-260930-002', '2026-09-30 12:15:00', 'A-0170', 'PT-002'
  UNION ALL SELECT 'PMJ-261001-001', '2026-10-01 10:35:00', 'A-0110', 'PT-003'
  UNION ALL SELECT 'PMJ-261003-001', '2026-10-03 09:40:00', 'A-0125', 'PT-001'
  UNION ALL SELECT 'PMJ-261003-002', '2026-10-03 09:40:00', 'A-0170', 'PT-002'
  UNION ALL SELECT 'PMJ-261005-001', '2026-10-05 14:30:00', 'A-0125', 'PT-001'
  UNION ALL SELECT 'PMJ-261009-001', '2026-10-09 09:35:00', 'A-0170', 'PT-002'
  UNION ALL SELECT 'PMJ-261010-001', '2026-10-10 15:40:00', 'A-0150', 'PT-003'
  UNION ALL SELECT 'PMJ-261016-001', '2026-10-16 12:40:00', 'A-0150', 'PT-001'
  UNION ALL SELECT 'PMJ-261021-001', '2026-10-21 12:05:00', 'A-0138', 'PT-001'
  UNION ALL SELECT 'PMJ-261021-002', '2026-10-21 15:25:00', 'A-0125', 'PT-001'
  UNION ALL SELECT 'PMJ-261022-001', '2026-10-22 10:50:00', 'A-0117', 'PT-001'
  UNION ALL SELECT 'PMJ-261022-002', '2026-10-22 15:15:00', 'A-0110', 'PT-003'
) AS x
JOIN anggota a ON a.no_anggota   = x.no_ang
JOIN petugas t ON t.kode_petugas = x.kode_ptg
ORDER BY x.no_pmj;

-- F.2.2 Detail peminjaman. Jatuh tempo = tanggal pinjam + 7 hari (AB-03),
-- + 7 hari lagi bila diperpanjang 1 kali (AB-04). tanggal_kembali NULL = masih dipinjam.
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tanggal_jatuh_tempo,
                               tanggal_kembali, jumlah_perpanjangan)
SELECT p.id_peminjaman, e.id_eksemplar, x.jatuh_tempo, x.kembali, x.perpanjangan
FROM (
        SELECT 'PMJ-260806-001' AS no_pmj, 'EX-0202' AS kode_eks, '2026-08-13' AS jatuh_tempo, '2026-08-08' AS kembali, 0 AS perpanjangan
  UNION ALL SELECT 'PMJ-260806-001', 'EX-0240', '2026-08-13', '2026-08-08', 0
  UNION ALL SELECT 'PMJ-260806-001', 'EX-0242', '2026-08-13', '2026-08-08', 0
  UNION ALL SELECT 'PMJ-260807-001', 'EX-0231', '2026-08-21', '2026-08-20', 1
  UNION ALL SELECT 'PMJ-260807-002', 'EX-0145', '2026-08-14', '2026-08-09', 0
  UNION ALL SELECT 'PMJ-260807-002', 'EX-0220', '2026-08-14', '2026-08-09', 0
  UNION ALL SELECT 'PMJ-260807-002', 'EX-0270', '2026-08-14', '2026-08-09', 0
  UNION ALL SELECT 'PMJ-260808-001', 'EX-0242', '2026-08-15', '2026-08-18', 0
  UNION ALL SELECT 'PMJ-260810-001', 'EX-0210', '2026-08-17', '2026-08-13', 0
  UNION ALL SELECT 'PMJ-260810-001', 'EX-0220', '2026-08-17', '2026-08-13', 0
  UNION ALL SELECT 'PMJ-260815-001', 'EX-0250', '2026-08-22', '2026-08-26', 0
  UNION ALL SELECT 'PMJ-260819-001', 'EX-0230', '2026-08-26', '2026-08-22', 0
  UNION ALL SELECT 'PMJ-260819-001', 'EX-0240', '2026-08-26', '2026-08-22', 0
  UNION ALL SELECT 'PMJ-260821-001', 'EX-0211', '2026-08-28', '2026-08-23', 0
  UNION ALL SELECT 'PMJ-260821-002', 'EX-0202', '2026-08-28', '2026-08-26', 0
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0250', '2026-09-09', '2026-09-12', 1
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0270', '2026-09-09', '2026-09-12', 1
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0280', '2026-09-09', '2026-09-12', 1
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0290', '2026-09-09', '2026-09-12', 1
  UNION ALL SELECT 'PMJ-260827-001', 'EX-0231', '2026-09-03', '2026-08-29', 0
  UNION ALL SELECT 'PMJ-260831-001', 'EX-0221', '2026-09-07', '2026-09-06', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0101', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0102', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0146', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0202', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0203', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260904-001', 'EX-0220', '2026-09-11', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260905-001', 'EX-0210', '2026-09-12', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260905-001', 'EX-0241', '2026-09-12', '2026-09-07', 0
  UNION ALL SELECT 'PMJ-260907-001', 'EX-0202', '2026-09-21', '2026-09-16', 1
  UNION ALL SELECT 'PMJ-260909-001', 'EX-0101', '2026-09-16', '2026-09-15', 0
  UNION ALL SELECT 'PMJ-260909-001', 'EX-0146', '2026-09-16', '2026-09-15', 0
  UNION ALL SELECT 'PMJ-260909-001', 'EX-0210', '2026-09-16', '2026-09-15', 0
  UNION ALL SELECT 'PMJ-260911-001', 'EX-0241', '2026-09-18', '2026-09-13', 0
  UNION ALL SELECT 'PMJ-260912-001', 'EX-0230', '2026-09-26', '2026-09-25', 1
  UNION ALL SELECT 'PMJ-260914-001', 'EX-0211', '2026-09-28', '2026-09-27', 1
  UNION ALL SELECT 'PMJ-260914-001', 'EX-0231', '2026-09-28', '2026-09-27', 1
  UNION ALL SELECT 'PMJ-260914-001', 'EX-0251', '2026-09-28', '2026-09-27', 1
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0146', '2026-09-22', '2026-09-27', 0
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0221', '2026-09-22', '2026-09-27', 0
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0280', '2026-09-22', '2026-09-27', 0
  UNION ALL SELECT 'PMJ-260915-002', 'EX-0102', '2026-09-22', '2026-09-18', 0
  UNION ALL SELECT 'PMJ-260916-001', 'EX-0101', '2026-09-23', '2026-09-21', 0
  UNION ALL SELECT 'PMJ-260916-001', 'EX-0242', '2026-09-23', '2026-09-21', 0
  UNION ALL SELECT 'PMJ-260917-001', 'EX-0210', '2026-09-24', '2026-09-20', 0
  UNION ALL SELECT 'PMJ-260917-001', 'EX-0241', '2026-09-24', '2026-09-20', 0
  UNION ALL SELECT 'PMJ-260917-001', 'EX-0290', '2026-09-24', '2026-09-20', 0
  UNION ALL SELECT 'PMJ-260918-001', 'EX-0240', '2026-09-25', '2026-09-25', 0
  UNION ALL SELECT 'PMJ-260918-001', 'EX-0250', '2026-09-25', '2026-09-25', 0
  UNION ALL SELECT 'PMJ-260918-001', 'EX-0270', '2026-09-25', '2026-09-25', 0
  UNION ALL SELECT 'PMJ-260924-001', 'EX-0101', '2026-10-01', '2026-09-30', 0
  UNION ALL SELECT 'PMJ-260924-001', 'EX-0145', '2026-10-01', '2026-09-30', 0
  UNION ALL SELECT 'PMJ-260924-001', 'EX-0220', '2026-10-01', '2026-09-30', 0
  UNION ALL SELECT 'PMJ-260924-001', 'EX-0242', '2026-10-01', '2026-09-30', 0
  UNION ALL SELECT 'PMJ-260925-001', 'EX-0102', '2026-10-02', '2026-09-27', 0
  UNION ALL SELECT 'PMJ-260925-001', 'EX-0203', '2026-10-02', '2026-09-27', 0
  UNION ALL SELECT 'PMJ-260926-001', 'EX-0230', '2026-10-10', '2026-10-05', 1
  UNION ALL SELECT 'PMJ-260926-001', 'EX-0270', '2026-10-10', '2026-10-05', 1
  UNION ALL SELECT 'PMJ-260930-001', 'EX-0101', '2026-10-07', '2026-10-03', 0
  UNION ALL SELECT 'PMJ-260930-001', 'EX-0202', '2026-10-07', '2026-10-03', 0
  UNION ALL SELECT 'PMJ-260930-001', 'EX-0203', '2026-10-07', '2026-10-03', 0
  UNION ALL SELECT 'PMJ-260930-002', 'EX-0280', '2026-10-07', '2026-10-10', 0
  UNION ALL SELECT 'PMJ-261001-001', 'EX-0212', '2026-10-08', '2026-10-13', 0
  UNION ALL SELECT 'PMJ-261001-001', 'EX-0241', '2026-10-08', '2026-10-13', 0
  UNION ALL SELECT 'PMJ-261003-001', 'EX-0102', '2026-10-10', NULL, 0
  UNION ALL SELECT 'PMJ-261003-002', 'EX-0260', '2026-10-10', NULL, 0
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0101', '2026-10-12', '2026-10-15', 0
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0145', '2026-10-12', '2026-10-15', 0
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0202', '2026-10-12', '2026-10-15', 0
  UNION ALL SELECT 'PMJ-261009-001', 'EX-0211', '2026-10-16', '2026-10-13', 0
  UNION ALL SELECT 'PMJ-261009-001', 'EX-0251', '2026-10-16', '2026-10-13', 0
  UNION ALL SELECT 'PMJ-261010-001', 'EX-0220', '2026-10-17', NULL, 0
  UNION ALL SELECT 'PMJ-261016-001', 'EX-0202', '2026-10-23', '2026-10-21', 0
  UNION ALL SELECT 'PMJ-261021-001', 'EX-0203', '2026-10-28', NULL, 0
  UNION ALL SELECT 'PMJ-261021-002', 'EX-0211', '2026-10-28', NULL, 0
  UNION ALL SELECT 'PMJ-261022-001', 'EX-0221', '2026-10-29', NULL, 0
  UNION ALL SELECT 'PMJ-261022-001', 'EX-0231', '2026-10-29', NULL, 0
  UNION ALL SELECT 'PMJ-261022-002', 'EX-0280', '2026-10-29', NULL, 0
) AS x
JOIN peminjaman p ON p.no_peminjaman  = x.no_pmj
JOIN eksemplar  e ON e.kode_eksemplar = x.kode_eks
ORDER BY x.no_pmj, x.kode_eks;

-- F.2.3 Denda untuk setiap eksemplar yang kembali terlambat (AB-08).
-- tarif_denda disimpan Rp4.000 (AB-09); jumlah_denda = tarif x hari terlambat, dihitung
-- dari tanggal yang tersimpan saat data dimasukkan, lalu hasilnya disimpan.
INSERT INTO denda (id_detail_peminjaman, id_petugas, tarif_denda, jumlah_denda,
                   status_denda, tanggal_bayar_denda)
SELECT dp.id_detail_peminjaman, t.id_petugas, x.tarif,
       x.tarif * DATEDIFF(dp.tanggal_kembali, dp.tanggal_jatuh_tempo),
       x.status_dnd, x.tgl_bayar
FROM (
        SELECT 'PMJ-260808-001' AS no_pmj, 'EX-0242' AS kode_eks, 'PT-001' AS kode_ptg, 4000 AS tarif, 'lunas' AS status_dnd, '2026-08-21' AS tgl_bayar
  UNION ALL SELECT 'PMJ-260815-001', 'EX-0250', 'PT-005', 4000, 'lunas', '2026-08-27'
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0250', 'PT-001', 4000, 'lunas', '2026-09-15'
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0270', 'PT-001', 4000, 'lunas', '2026-09-15'
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0280', 'PT-001', 4000, 'lunas', '2026-09-15'
  UNION ALL SELECT 'PMJ-260826-001', 'EX-0290', 'PT-001', 4000, 'lunas', '2026-09-15'
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0146', 'PT-002', 4000, 'belum lunas', NULL
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0221', 'PT-002', 4000, 'belum lunas', NULL
  UNION ALL SELECT 'PMJ-260915-001', 'EX-0280', 'PT-002', 4000, 'belum lunas', NULL
  UNION ALL SELECT 'PMJ-260930-002', 'EX-0280', 'PT-002', 4000, 'belum lunas', NULL
  UNION ALL SELECT 'PMJ-261001-001', 'EX-0212', 'PT-003', 4000, 'lunas', '2026-10-16'
  UNION ALL SELECT 'PMJ-261001-001', 'EX-0241', 'PT-003', 4000, 'lunas', '2026-10-16'
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0101', 'PT-001', 4000, 'lunas', '2026-10-16'
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0145', 'PT-001', 4000, 'lunas', '2026-10-16'
  UNION ALL SELECT 'PMJ-261005-001', 'EX-0202', 'PT-001', 4000, 'lunas', '2026-10-16'
) AS x
JOIN peminjaman        p  ON p.no_peminjaman  = x.no_pmj
JOIN eksemplar         e  ON e.kode_eksemplar = x.kode_eks
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
                         AND dp.id_eksemplar  = e.id_eksemplar
JOIN petugas           t  ON t.kode_petugas   = x.kode_ptg
ORDER BY dp.id_detail_peminjaman;

-- F.2.4 Sinkronkan status eksemplar dengan transaksi (isu kualitas data no. 1):
-- eksemplar yang tanggal_kembali-nya masih NULL sedang berada di tangan anggota.
UPDATE eksemplar
SET status_eksemplar = 'dipinjam'
WHERE id_eksemplar IN (SELECT id_eksemplar FROM detail_peminjaman
                       WHERE tanggal_kembali IS NULL);