-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 02 Des 2026 pada 00.20
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `kopma_dumy`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `anggota`
--

CREATE TABLE `anggota` (
  `id_anggota` int(11) NOT NULL,
  `no_anggota` char(6) NOT NULL,
  `nim_anggota` char(10) NOT NULL,
  `nama_anggota` varchar(100) NOT NULL,
  `prodi_anggota` varchar(60) NOT NULL,
  `no_hp_anggota` varchar(15) DEFAULT NULL,
  `status_anggota` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  `tgl_daftar_anggota` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `anggota`
--

INSERT INTO `anggota` (`id_anggota`, `no_anggota`, `nim_anggota`, `nama_anggota`, `prodi_anggota`, `no_hp_anggota`, `status_anggota`, `tgl_daftar_anggota`) VALUES
(1, 'A-0501', '2201010501', 'Ahmad F.', 'Sistem Informasi', '081200000501', 'aktif', '2022-08-21'),
(2, 'A-0502', '2301010502', 'Bunga L.', 'Teknik Informatika', '081200000502', 'aktif', '2023-08-24'),
(3, 'A-0503', '2401010503', 'Candra W.', 'Pendidikan Matematika', NULL, 'aktif', '2024-08-27'),
(4, 'A-0504', '2501010504', 'Desi R.', 'Ilmu Komputer', '081200000504', 'nonaktif', '2025-08-30'),
(5, 'A-0505', '2601010505', 'Fajar H.', 'Sistem Informasi', '081200000505', 'aktif', '2026-09-02'),
(6, 'A-0506', '2101010506', 'Gita S.', 'Teknik Informatika', '081200000506', 'nonaktif', '2021-09-05'),
(7, 'A-0507', '2201010507', 'Hendra P.', 'Pendidikan Matematika', '081200000507', 'aktif', '2022-08-19'),
(8, 'A-0508', '2301010508', 'Intan M.', 'Ilmu Komputer', '081200000508', 'aktif', '2023-08-22'),
(9, 'A-0509', '2401010509', 'Jaka T.', 'Sistem Informasi', NULL, 'aktif', '2024-08-25'),
(10, 'A-0510', '2501010510', 'Kartika A.', 'Teknik Informatika', '081200000510', 'aktif', '2025-08-28'),
(11, 'A-0511', '2601010511', 'Lukman H.', 'Pendidikan Matematika', '081200000511', 'nonaktif', '2026-08-31'),
(12, 'A-0512', '2101010512', 'Mega P.', 'Ilmu Komputer', '081200000512', 'nonaktif', '2021-09-03'),
(13, 'A-0513', '2201010513', 'Nurul A.', 'Sistem Informasi', '081200000513', 'aktif', '2022-09-06'),
(14, 'A-0514', '2301010514', 'Oscar D.', 'Teknik Informatika', '081200000514', 'aktif', '2023-08-20'),
(15, 'A-0515', '2401010515', 'Putri K.', 'Pendidikan Matematika', '081200000515', 'aktif', '2024-08-23'),
(16, 'A-0516', '2501010516', 'Qori A.', 'Ilmu Komputer', NULL, 'aktif', '2025-08-26'),
(17, 'A-0517', '2601010517', 'Rizky M.', 'Sistem Informasi', '081200000517', 'aktif', '2026-08-29'),
(18, 'A-0518', '2101010518', 'Salsa N.', 'Teknik Informatika', '081200000518', 'nonaktif', '2021-09-01'),
(19, 'A-0519', '2201010519', 'Taufik R.', 'Pendidikan Matematika', '081200000519', 'nonaktif', '2022-09-04'),
(20, 'A-0520', '2301010520', 'Ulfa Z.', 'Ilmu Komputer', '081200000520', 'aktif', '2023-08-18'),
(21, 'A-0521', '2401010521', 'Vino G.', 'Sistem Informasi', '081200000521', 'aktif', '2024-08-21'),
(22, 'A-0522', '2501010522', 'Wulan S.', 'Teknik Informatika', NULL, 'aktif', '2025-08-24'),
(23, 'A-0523', '2601010523', 'Yoga P.', 'Pendidikan Matematika', '081200000523', 'aktif', '2026-08-27'),
(24, 'A-0524', '2101010524', 'Zahra F.', 'Ilmu Komputer', '081200000524', 'nonaktif', '2021-08-30'),
(25, 'A-0525', '2201010525', 'Agus S.', 'Sistem Informasi', '081200000525', 'aktif', '2022-09-02'),
(26, 'A-0526', '2301010526', 'Bima A.', 'Teknik Informatika', '081200000526', 'aktif', '2023-09-05'),
(27, 'A-0527', '2401010527', 'Clara V.', 'Pendidikan Matematika', '081200000527', 'nonaktif', '2024-08-19'),
(28, 'A-0528', '2501010528', 'Dodi K.', 'Ilmu Komputer', '081200000528', 'aktif', '2025-08-22'),
(29, 'A-0529', '2601010529', 'Elsa M.', 'Sistem Informasi', NULL, 'aktif', '2026-08-25'),
(30, 'A-0530', '2101010530', 'Farhan Y.', 'Teknik Informatika', '081200000530', 'nonaktif', '2021-08-28');

-- --------------------------------------------------------

--
-- Struktur dari tabel `anggota_impor`
--

CREATE TABLE `anggota_impor` (
  `baris` int(11) NOT NULL,
  `nim` varchar(20) DEFAULT NULL,
  `nama` varchar(100) DEFAULT NULL,
  `prodi` varchar(60) DEFAULT NULL,
  `no_hp` varchar(20) DEFAULT NULL,
  `tgl_daftar` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `anggota_impor`
--

INSERT INTO `anggota_impor` (`baris`, `nim`, `nama`, `prodi`, `no_hp`, `tgl_daftar`) VALUES
(1, '2601010531', '  nadia putri ', 'Ilmu Komputer', '0812-3456-0531', '01/09/2026'),
(2, '26010 10532', 'OKTA RAMADHAN', 'ilkom', '081234560532', '01/09/2026'),
(3, '2601010533', 'Putra Aji', 'Sistem Informasi', '+6281234560533', '02/09/2026'),
(4, '2601010533', 'Putra Aji', 'SI', '081234560533', '02/09/2026'),
(5, '2601010534', 'rara s.', 'Teknik Informatika', '-', '02/09/2026'),
(6, '2201010501', 'Ahmad Fauzi', 'Ilmu Komputer', '081200000501', '03/09/2026'),
(7, '2601010535', '', 'Ilmu Komputer', '081234560535', '03/09/2026'),
(8, '2601010536', 'Sinta Dewi', 'Pend. Matematika', '81234560536', '31/09/2026'),
(9, '2601-010537', 'Tomi H.', 'TI', '0812 3456 0537', '04/09/2026'),
(10, '2601010538', 'Umi K.', 'Ilmu  Komputer', NULL, '04/09/2026'),
(11, '2601010539', 'VIKA ANGGRAINI', 'IK', '081234560539', '05/09/2026'),
(12, '2601010540', 'wahyu pratama', 'sistem informasi', '6281234560540', '05/09/2026'),
(13, '260101054', 'Yusuf A.', 'Teknik Informatika', '081234560541', '07/09/2026'),
(14, '2601010542', 'Zainal M.', 'Pendidikan Matematika', '081234560542', '07/09/2026'),
(15, '2301010514', 'Nurul Aini', 'Teknik Informatika', '081234560543', '08/09/2026'),
(16, '2601010544', '  ', 'SI', '081234560544', '08/09/2026'),
(17, '2601010545', 'Bagas  Saputra', 'ti', '0812-3456-0545', '09/09/2026'),
(18, '2601010546', 'Cici P.', 'Informatika', '081234560546', '09/09/2026'),
(19, '2601010547', 'Dian Lestari', 'Ilmu Komputer', '081234560547', '2026-09-10'),
(20, '2601010548', 'Eka Saputri', 'Pend. Matematika', '+62 812 3456 0548', '10/09/2026'),
(21, '2601010549', 'fikri hidayat', 'ILMU KOMPUTER', '081234560549', '11/09/2026'),
(22, '2601010549', 'Fikri Hidayat', 'Ilmu Komputer', '081234560549', '11/09/2026'),
(23, '2601010550', 'Gina Marlina', 'Sistem Informasi', '08123456', '11/09/2026'),
(24, '2601010551', 'Hadi Kurnia', 'Teknik Informatika', '081234560551', '30/02/2026'),
(25, '2601010552', 'Ika Wulandari', 'IK', '081234560552', '12/09/2026'),
(26, '2601010553', 'Joko Susilo', 'Ilmu Komputer', '081234560553', '12/09/2026'),
(27, 'A2601010554', 'Kurnia S.', 'SI', '081234560554', '14/09/2026'),
(28, '2601010555', 'Lia Amelia', 'Pendidikan  Matematika', '081234560555', '14/09/2026'),
(29, '2601010556', 'Mira Oktavia', 'TI', '081234560556', '15/09/2026'),
(30, '2601010557', 'Nanda Prasetyo', 'Sistem Informasi', '081234560557', '15/09/2026');

-- --------------------------------------------------------

--
-- Struktur dari tabel `barang`
--

CREATE TABLE `barang` (
  `id_barang` int(11) NOT NULL,
  `kode_barang` varchar(10) NOT NULL,
  `nama_barang` varchar(100) NOT NULL,
  `kategori_barang` enum('ATK','makanan','minuman') NOT NULL,
  `harga_jual_barang` decimal(12,2) NOT NULL,
  `stok_barang` int(11) NOT NULL DEFAULT 0,
  `stok_min_barang` int(11) NOT NULL DEFAULT 5
) ;

--
-- Dumping data untuk tabel `barang`
--

INSERT INTO `barang` (`id_barang`, `kode_barang`, `nama_barang`, `kategori_barang`, `harga_jual_barang`, `stok_barang`, `stok_min_barang`) VALUES
(1, 'ATK-001', 'Pulpen Gel 0.5', 'ATK', 4500.00, 57, 20),
(2, 'ATK-002', 'Buku Tulis 58', 'ATK', 6500.00, 94, 20),
(3, 'ATK-003', 'Pensil 2B', 'ATK', 3000.00, 31, 20),
(4, 'ATK-004', 'Penghapus', 'ATK', 2000.00, 68, 20),
(5, 'ATK-005', 'Map Plastik', 'ATK', 2500.00, 8, 15),
(6, 'ATK-006', 'Penggaris 30 cm', 'ATK', 3500.00, 42, 20),
(7, 'ATK-007', 'Spidol Papan', 'ATK', 9000.00, 79, 20),
(8, 'ATK-008', 'Stabilo', 'ATK', 7500.00, 116, 20),
(9, 'ATK-009', 'Kertas HVS A4 (rim)', 'ATK', 55000.00, 2, 3),
(10, 'ATK-010', 'Sticky Notes', 'ATK', 6000.00, 90, 20),
(11, 'MKN-001', 'Roti Cokelat', 'makanan', 5000.00, 6, 10),
(12, 'MKN-002', 'Keripik Singkong', 'makanan', 7000.00, 64, 10),
(13, 'MKN-003', 'Biskuit Kelapa', 'makanan', 6000.00, 101, 10),
(14, 'MKN-004', 'Wafer Cokelat', 'makanan', 3500.00, 0, 10),
(15, 'MKN-005', 'Mi Instan Goreng', 'makanan', 3500.00, 75, 10),
(16, 'MKN-006', 'Kacang Atom', 'makanan', 5000.00, 112, 10),
(17, 'MKN-007', 'Roti Keju', 'makanan', 6000.00, 3, 8),
(18, 'MKN-008', 'Donat Gula', 'makanan', 4000.00, 86, 10),
(19, 'MKN-009', 'Pisang Sale', 'makanan', 8000.00, 23, 10),
(20, 'MKN-010', 'Permen Mint', 'makanan', 1000.00, 60, 10),
(21, 'MNM-001', 'Air Mineral 600', 'minuman', 4000.00, 97, 10),
(22, 'MNM-002', 'Teh Botol 350', 'minuman', 5000.00, 34, 10),
(23, 'MNM-003', 'Kopi Susu Kaleng', 'minuman', 8000.00, 4, 10),
(24, 'MNM-004', 'Susu UHT Cokelat', 'minuman', 6000.00, 108, 10),
(25, 'MNM-005', 'Jus Jeruk Kotak', 'minuman', 5500.00, 45, 10),
(26, 'MNM-006', 'Minuman Isotonik', 'minuman', 7000.00, 82, 10),
(27, 'MNM-007', 'Teh Gelas', 'minuman', 1500.00, 119, 10),
(28, 'MNM-008', 'Air Mineral 1500', 'minuman', 7000.00, 56, 10),
(29, 'MNM-009', 'Kopi Hitam Sachet', 'minuman', 2000.00, 93, 10),
(30, 'MNM-010', 'Yogurt Botol', 'minuman', 9000.00, 0, 6);

-- --------------------------------------------------------

--
-- Struktur dari tabel `detail_pembelian`
--

CREATE TABLE `detail_pembelian` (
  `id_pembelian` int(11) NOT NULL,
  `id_barang` int(11) NOT NULL,
  `qty_detail_pembelian` int(11) NOT NULL,
  `harga_beli_detail_pembelian` decimal(12,2) NOT NULL
) ;

--
-- Dumping data untuk tabel `detail_pembelian`
--

INSERT INTO `detail_pembelian` (`id_pembelian`, `id_barang`, `qty_detail_pembelian`, `harga_beli_detail_pembelian`) VALUES
(1, 5, 12, 1800.00),
(1, 15, 36, 2500.00),
(2, 11, 60, 3600.00),
(2, 14, 30, 2500.00),
(3, 1, 36, 3200.00),
(4, 10, 12, 4300.00),
(4, 23, 42, 5800.00),
(4, 24, 12, 4300.00),
(5, 21, 36, 2900.00),
(6, 1, 48, 3200.00),
(6, 11, 48, 3600.00),
(7, 13, 12, 4300.00),
(7, 24, 48, 4300.00),
(8, 3, 48, 2200.00),
(8, 28, 42, 5000.00),
(9, 26, 42, 5000.00),
(10, 17, 12, 4300.00),
(10, 20, 30, 700.00),
(10, 23, 48, 5800.00),
(11, 24, 54, 4300.00),
(12, 1, 24, 3200.00),
(12, 30, 12, 6500.00),
(13, 25, 42, 4000.00),
(14, 4, 24, 1400.00),
(14, 8, 48, 5400.00),
(15, 20, 12, 700.00),
(16, 4, 60, 1400.00),
(16, 30, 60, 6500.00),
(17, 6, 54, 2500.00),
(18, 8, 36, 5400.00),
(18, 14, 36, 2500.00),
(19, 3, 18, 2200.00),
(20, 2, 18, 4700.00),
(20, 23, 30, 5800.00),
(21, 12, 54, 5000.00),
(22, 12, 18, 5000.00),
(22, 19, 42, 5800.00),
(23, 9, 54, 39600.00),
(24, 1, 12, 3200.00),
(24, 12, 60, 5000.00),
(25, 15, 54, 2500.00),
(26, 15, 42, 2500.00),
(26, 18, 36, 2900.00),
(27, 19, 60, 5800.00),
(28, 20, 12, 700.00),
(28, 26, 42, 5000.00),
(29, 8, 30, 5400.00),
(30, 6, 36, 2500.00),
(30, 25, 24, 4000.00);

-- --------------------------------------------------------

--
-- Struktur dari tabel `detail_penjualan`
--

CREATE TABLE `detail_penjualan` (
  `id_penjualan` int(11) NOT NULL,
  `id_barang` int(11) NOT NULL,
  `qty_detail_penjualan` smallint(6) NOT NULL,
  `harga_satuan_detail_penjualan` decimal(12,2) NOT NULL
) ;

--
-- Dumping data untuk tabel `detail_penjualan`
--

INSERT INTO `detail_penjualan` (`id_penjualan`, `id_barang`, `qty_detail_penjualan`, `harga_satuan_detail_penjualan`) VALUES
(1, 6, 3, 3500.00),
(2, 1, 2, 4000.00),
(2, 26, 2, 7000.00),
(3, 1, 1, 4000.00),
(3, 8, 4, 7500.00),
(3, 20, 3, 1000.00),
(4, 12, 2, 7000.00),
(5, 3, 3, 3000.00),
(5, 5, 1, 2500.00),
(6, 11, 4, 5000.00),
(6, 13, 2, 6000.00),
(6, 24, 4, 6000.00),
(7, 16, 3, 5000.00),
(8, 4, 2, 2000.00),
(8, 15, 4, 3500.00),
(9, 6, 3, 3500.00),
(9, 14, 3, 3500.00),
(9, 17, 2, 6000.00),
(10, 1, 4, 4000.00),
(11, 7, 3, 9000.00),
(11, 17, 4, 6000.00),
(12, 3, 3, 3000.00),
(12, 4, 4, 2000.00),
(12, 8, 3, 7500.00),
(13, 13, 4, 6000.00),
(14, 22, 4, 5000.00),
(14, 29, 3, 2000.00),
(15, 10, 3, 6000.00),
(15, 16, 4, 5000.00),
(15, 27, 2, 1500.00),
(16, 29, 1, 2000.00),
(17, 7, 3, 9000.00),
(17, 14, 4, 3500.00),
(18, 6, 1, 3500.00),
(18, 14, 1, 3500.00),
(18, 24, 1, 6000.00),
(19, 20, 3, 1000.00),
(20, 6, 1, 3500.00),
(20, 20, 4, 1000.00),
(21, 8, 3, 7500.00),
(21, 21, 2, 4000.00),
(21, 29, 4, 2000.00),
(22, 1, 2, 4000.00),
(23, 15, 4, 3500.00),
(23, 23, 2, 8000.00),
(24, 7, 1, 9000.00),
(24, 15, 4, 3500.00),
(24, 18, 3, 4000.00),
(25, 22, 4, 5000.00),
(26, 1, 1, 4500.00),
(26, 14, 1, 3500.00),
(27, 10, 1, 6000.00),
(27, 11, 2, 5000.00),
(27, 21, 2, 4000.00),
(28, 1, 1, 4500.00),
(29, 16, 1, 5000.00),
(29, 17, 2, 6000.00),
(30, 4, 3, 2000.00),
(30, 8, 4, 7500.00),
(30, 17, 2, 6000.00);

-- --------------------------------------------------------

--
-- Struktur dari tabel `pemasok`
--

CREATE TABLE `pemasok` (
  `id_pemasok` int(11) NOT NULL,
  `nama_pemasok` varchar(100) NOT NULL,
  `telepon_pemasok` varchar(15) DEFAULT NULL,
  `alamat_pemasok` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `pemasok`
--

INSERT INTO `pemasok` (`id_pemasok`, `nama_pemasok`, `telepon_pemasok`, `alamat_pemasok`) VALUES
(1, 'UD Sumber ATK', '0725700013', 'Jl. Imam Bonjol No. 8, Bandar Lampung'),
(2, 'PT Segar', '0725700026', 'Jl. Sudirman No. 15, Pringsewu'),
(3, 'Toko Minum Sehat', '0725700039', 'Jl. Diponegoro No. 22, Lampung Tengah'),
(4, 'CV Maju Jaya', '0725700052', 'Jl. Hasanudin No. 29, Lampung Timur'),
(5, 'UD Berkah Abadi', '0725700065', 'Jl. Ahmad Yani No. 36, Pesawaran'),
(6, 'PT Sinar Terang', '0725700078', 'Jl. Imam Bonjol No. 43, Metro'),
(7, 'Toko Lestari', NULL, 'Jl. Sudirman No. 50, Bandar Lampung'),
(8, 'CV Makmur', '0725700104', 'Jl. Diponegoro No. 57, Pringsewu'),
(9, 'UD Cahaya Ilmu', '0725700117', 'Jl. Hasanudin No. 64, Lampung Tengah'),
(10, 'PT Rasa Nusantara', '0725700130', 'Jl. Ahmad Yani No. 71, Lampung Timur'),
(11, 'Toko Tirta Murni', '0725700143', 'Jl. Imam Bonjol No. 78, Pesawaran'),
(12, 'CV Karya Mandiri', '0725700156', NULL),
(13, 'UD Sentosa', '0725700169', 'Jl. Diponegoro No. 2, Bandar Lampung'),
(14, 'PT Mitra Kampus', '0725700182', 'Jl. Hasanudin No. 9, Pringsewu'),
(15, 'Toko Bintang Timur', '0725700195', 'Jl. Ahmad Yani No. 16, Lampung Tengah'),
(16, 'CV Sejahtera', '0725700208', 'Jl. Imam Bonjol No. 23, Lampung Timur'),
(17, 'UD Pelita', '0725700221', 'Jl. Sudirman No. 30, Pesawaran'),
(18, 'PT Harapan Baru', NULL, 'Jl. Diponegoro No. 37, Metro'),
(19, 'Toko Tunas Muda', '0725700247', 'Jl. Hasanudin No. 44, Bandar Lampung'),
(20, 'CV Indah Snack', '0725700260', 'Jl. Ahmad Yani No. 51, Pringsewu'),
(21, 'UD Surya Kencana', '0725700273', 'Jl. Imam Bonjol No. 58, Lampung Tengah'),
(22, 'PT Nusa Indah', '0725700286', 'Jl. Sudirman No. 65, Lampung Timur'),
(23, 'Toko Pena Emas', '0725700299', 'Jl. Diponegoro No. 72, Pesawaran'),
(24, 'CV Rejeki Lancar', '0725700312', 'Jl. Hasanudin No. 79, Metro'),
(25, 'UD Bumi Agung', '0725700325', NULL),
(26, 'PT Sari Roti Lokal', NULL, 'Jl. Imam Bonjol No. 3, Pringsewu'),
(27, 'Toko Agro Lampung', '0725700351', 'Jl. Sudirman No. 10, Lampung Tengah'),
(28, 'CV Kopi Way Kanan', '0725700364', 'Jl. Diponegoro No. 17, Lampung Timur'),
(29, 'UD Mega Grosir', '0725700377', 'Jl. Hasanudin No. 24, Pesawaran'),
(30, 'PT Anugerah', '0725700390', 'Jl. Ahmad Yani No. 31, Metro');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pembelian`
--

CREATE TABLE `pembelian` (
  `id_pembelian` int(11) NOT NULL,
  `no_faktur_pembelian` varchar(20) NOT NULL,
  `tgl_pembelian` date NOT NULL,
  `id_pemasok` int(11) NOT NULL,
  `status_pembelian` enum('dipesan','diterima') NOT NULL DEFAULT 'dipesan'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `pembelian`
--

INSERT INTO `pembelian` (`id_pembelian`, `no_faktur_pembelian`, `tgl_pembelian`, `id_pemasok`, `status_pembelian`) VALUES
(1, 'F-2609-001', '2026-09-01', 1, 'diterima'),
(2, 'F-2609-002', '2026-09-03', 2, 'diterima'),
(3, 'F-2609-003', '2026-09-05', 3, 'diterima'),
(4, 'F-2609-004', '2026-09-07', 4, 'diterima'),
(5, 'F-2609-005', '2026-09-09', 5, 'diterima'),
(6, 'F-2609-006', '2026-09-11', 6, 'diterima'),
(7, 'F-2609-007', '2026-09-13', 8, 'diterima'),
(8, 'F-2609-008', '2026-09-15', 9, 'diterima'),
(9, 'F-2609-009', '2026-09-17', 10, 'diterima'),
(10, 'F-2609-010', '2026-09-19', 11, 'diterima'),
(11, 'F-2609-011', '2026-09-21', 13, 'diterima'),
(12, 'F-2609-012', '2026-09-23', 14, 'diterima'),
(13, 'F-2609-013', '2026-09-25', 15, 'diterima'),
(14, 'F-2609-014', '2026-09-27', 17, 'diterima'),
(15, 'F-2609-015', '2026-09-29', 19, 'diterima'),
(16, 'F-2610-016', '2026-10-01', 20, 'diterima'),
(17, 'F-2610-017', '2026-10-03', 21, 'diterima'),
(18, 'F-2610-018', '2026-10-05', 23, 'diterima'),
(19, 'F-2610-019', '2026-10-07', 24, 'diterima'),
(20, 'F-2610-020', '2026-10-09', 28, 'diterima'),
(21, 'F-2610-021', '2026-10-11', 1, 'diterima'),
(22, 'F-2610-022', '2026-10-13', 2, 'diterima'),
(23, 'F-2610-023', '2026-10-15', 3, 'diterima'),
(24, 'F-2610-024', '2026-10-17', 4, 'diterima'),
(25, 'F-2610-025', '2026-10-19', 5, 'diterima'),
(26, 'F-2610-026', '2026-10-21', 6, 'dipesan'),
(27, 'F-2610-027', '2026-10-23', 8, 'dipesan'),
(28, 'F-2610-028', '2026-10-25', 9, 'dipesan'),
(29, 'F-2610-029', '2026-10-27', 10, 'dipesan'),
(30, 'F-2610-030', '2026-10-29', 11, 'dipesan');

-- --------------------------------------------------------

--
-- Struktur dari tabel `penjualan`
--

CREATE TABLE `penjualan` (
  `id_penjualan` int(11) NOT NULL,
  `no_nota_penjualan` char(12) NOT NULL,
  `tgl_penjualan` datetime NOT NULL,
  `id_petugas` smallint(6) NOT NULL,
  `id_anggota` int(11) DEFAULT NULL,
  `bayar_penjualan` decimal(12,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `penjualan`
--

INSERT INTO `penjualan` (`id_penjualan`, `no_nota_penjualan`, `tgl_penjualan`, `id_petugas`, `id_anggota`, `bayar_penjualan`) VALUES
(1, 'PJ-2609-0001', '2026-09-01 08:00:00', 1, 1, 20000.00),
(2, 'PJ-2609-0002', '2026-09-02 13:17:00', 2, 2, 25000.00),
(3, 'PJ-2609-0003', '2026-09-02 10:34:00', 3, 5, 40000.00),
(4, 'PJ-2609-0004', '2026-09-04 15:51:00', 1, NULL, 14000.00),
(5, 'PJ-2609-0005', '2026-09-07 12:08:00', 2, 6, 20000.00),
(6, 'PJ-2609-0006', '2026-09-08 09:25:00', 3, 8, 60000.00),
(7, 'PJ-2609-0007', '2026-09-09 14:42:00', 4, 1, 15000.00),
(8, 'PJ-2609-0008', '2026-09-11 11:59:00', 1, 10, 20000.00),
(9, 'PJ-2609-0009', '2026-09-14 08:16:00', 2, 12, 40000.00),
(10, 'PJ-2609-0010', '2026-09-15 13:33:00', 3, NULL, 20000.00),
(11, 'PJ-2609-0011', '2026-09-16 10:50:00', 5, 13, 51000.00),
(12, 'PJ-2609-0012', '2026-09-18 15:07:00', 1, 2, 40000.00),
(13, 'PJ-2609-0013', '2026-09-21 12:24:00', 6, 14, 30000.00),
(14, 'PJ-2609-0014', '2026-09-23 09:41:00', 2, 15, 30000.00),
(15, 'PJ-2609-0015', '2026-09-25 14:58:00', 3, NULL, 45000.00),
(16, 'PJ-2609-0016', '2026-09-28 11:15:00', 1, 17, 5000.00),
(17, 'PJ-2609-0017', '2026-09-29 08:32:00', 2, 18, 50000.00),
(18, 'PJ-2609-0018', '2026-09-30 13:49:00', 4, 20, 13000.00),
(19, 'PJ-2610-0001', '2026-10-01 10:06:00', 3, 1, 5000.00),
(20, 'PJ-2610-0002', '2026-10-02 15:23:00', 1, NULL, 10000.00),
(21, 'PJ-2610-0003', '2026-10-05 12:40:00', 2, 21, 45000.00),
(22, 'PJ-2610-0004', '2026-10-07 09:57:00', 3, 5, 10000.00),
(23, 'PJ-2610-0005', '2026-10-08 14:14:00', 1, 23, 30000.00),
(24, 'PJ-2610-0006', '2026-10-12 11:31:00', 6, 24, 35000.00),
(25, 'PJ-2610-0007', '2026-10-13 08:48:00', 2, NULL, 20000.00),
(26, 'PJ-2610-0008', '2026-10-15 13:05:00', 3, 2, 10000.00),
(27, 'PJ-2610-0009', '2026-10-16 10:22:00', 1, 26, 25000.00),
(28, 'PJ-2610-0010', '2026-10-20 15:39:00', 2, 8, 5000.00),
(29, 'PJ-2610-0011', '2026-10-22 12:56:00', 5, NULL, 25000.00),
(30, 'PJ-2610-0012', '2026-10-27 09:13:00', 3, 1, 50000.00);

-- --------------------------------------------------------

--
-- Struktur dari tabel `petugas`
--

CREATE TABLE `petugas` (
  `id_petugas` smallint(6) NOT NULL,
  `kode_petugas` char(3) NOT NULL,
  `nama_petugas` varchar(100) NOT NULL,
  `peran_petugas` enum('kasir','gudang','ketua') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `petugas`
--

INSERT INTO `petugas` (`id_petugas`, `kode_petugas`, `nama_petugas`, `peran_petugas`) VALUES
(1, 'K01', 'Dimas', 'kasir'),
(2, 'K02', 'Sari', 'kasir'),
(3, 'K03', 'Rina', 'kasir'),
(4, 'K04', 'Andi', 'kasir'),
(5, 'K05', 'Bella', 'kasir'),
(6, 'K06', 'Cahyo', 'kasir'),
(7, 'K07', 'Dina', 'kasir'),
(8, 'K08', 'Erik', 'kasir'),
(9, 'K09', 'Fani', 'kasir'),
(10, 'K10', 'Galih', 'kasir'),
(11, 'K11', 'Hesti', 'kasir'),
(12, 'K12', 'Irfan', 'kasir'),
(13, 'K13', 'Jihan', 'kasir'),
(14, 'K14', 'Kevin', 'kasir'),
(15, 'K15', 'Laras', 'kasir'),
(16, 'K16', 'Miko', 'kasir'),
(17, 'K17', 'Nanda', 'kasir'),
(18, 'K18', 'Oki', 'kasir'),
(19, 'K19', 'Puspa', 'kasir'),
(20, 'K20', 'Raka', 'kasir'),
(21, 'G01', 'Joko', 'gudang'),
(22, 'G02', 'Tari', 'gudang'),
(23, 'G03', 'Udin', 'gudang'),
(24, 'G04', 'Vina', 'gudang'),
(25, 'G05', 'Wawan', 'gudang'),
(26, 'G06', 'Yuli', 'gudang'),
(27, 'G07', 'Zaki', 'gudang'),
(28, 'G08', 'Bayu', 'gudang'),
(29, 'P01', 'Ketua Kopma', 'ketua'),
(30, 'P02', 'Wakil Ketua', 'ketua');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `anggota`
--
ALTER TABLE `anggota`
  ADD PRIMARY KEY (`id_anggota`),
  ADD UNIQUE KEY `uq_anggota_no` (`no_anggota`),
  ADD UNIQUE KEY `uq_anggota_nim` (`nim_anggota`);

--
-- Indeks untuk tabel `anggota_impor`
--
ALTER TABLE `anggota_impor`
  ADD PRIMARY KEY (`baris`);

--
-- Indeks untuk tabel `barang`
--
ALTER TABLE `barang`
  ADD PRIMARY KEY (`id_barang`),
  ADD UNIQUE KEY `uq_barang_kode` (`kode_barang`);

--
-- Indeks untuk tabel `detail_pembelian`
--
ALTER TABLE `detail_pembelian`
  ADD PRIMARY KEY (`id_pembelian`,`id_barang`),
  ADD KEY `fk_dbeli_barang` (`id_barang`);

--
-- Indeks untuk tabel `detail_penjualan`
--
ALTER TABLE `detail_penjualan`
  ADD PRIMARY KEY (`id_penjualan`,`id_barang`),
  ADD KEY `fk_detail_barang` (`id_barang`);

--
-- Indeks untuk tabel `pemasok`
--
ALTER TABLE `pemasok`
  ADD PRIMARY KEY (`id_pemasok`);

--
-- Indeks untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  ADD PRIMARY KEY (`id_pembelian`),
  ADD KEY `fk_pembelian_pemasok` (`id_pemasok`);

--
-- Indeks untuk tabel `penjualan`
--
ALTER TABLE `penjualan`
  ADD PRIMARY KEY (`id_penjualan`),
  ADD UNIQUE KEY `uq_penjualan_nota` (`no_nota_penjualan`),
  ADD KEY `fk_penjualan_petugas` (`id_petugas`),
  ADD KEY `fk_penjualan_anggota` (`id_anggota`);

--
-- Indeks untuk tabel `petugas`
--
ALTER TABLE `petugas`
  ADD PRIMARY KEY (`id_petugas`),
  ADD UNIQUE KEY `uq_petugas_kode` (`kode_petugas`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `anggota`
--
ALTER TABLE `anggota`
  MODIFY `id_anggota` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `anggota_impor`
--
ALTER TABLE `anggota_impor`
  MODIFY `baris` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `barang`
--
ALTER TABLE `barang`
  MODIFY `id_barang` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `pemasok`
--
ALTER TABLE `pemasok`
  MODIFY `id_pemasok` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  MODIFY `id_pembelian` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `penjualan`
--
ALTER TABLE `penjualan`
  MODIFY `id_penjualan` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `petugas`
--
ALTER TABLE `petugas`
  MODIFY `id_petugas` smallint(6) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `detail_pembelian`
--
ALTER TABLE `detail_pembelian`
  ADD CONSTRAINT `fk_dbeli_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`),
  ADD CONSTRAINT `fk_dbeli_pembelian` FOREIGN KEY (`id_pembelian`) REFERENCES `pembelian` (`id_pembelian`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `detail_penjualan`
--
ALTER TABLE `detail_penjualan`
  ADD CONSTRAINT `fk_detail_barang` FOREIGN KEY (`id_barang`) REFERENCES `barang` (`id_barang`),
  ADD CONSTRAINT `fk_detail_penjualan` FOREIGN KEY (`id_penjualan`) REFERENCES `penjualan` (`id_penjualan`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `pembelian`
--
ALTER TABLE `pembelian`
  ADD CONSTRAINT `fk_pembelian_pemasok` FOREIGN KEY (`id_pemasok`) REFERENCES `pemasok` (`id_pemasok`);

--
-- Ketidakleluasaan untuk tabel `penjualan`
--
ALTER TABLE `penjualan`
  ADD CONSTRAINT `fk_penjualan_anggota` FOREIGN KEY (`id_anggota`) REFERENCES `anggota` (`id_anggota`),
  ADD CONSTRAINT `fk_penjualan_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `petugas` (`id_petugas`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
