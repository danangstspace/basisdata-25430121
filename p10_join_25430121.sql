-- =====================================================================
-- p10_join_25430121.sql - Kueri relasional proyek (Milestone 10)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121        Akun: dev_121
-- Data sampel p06 (P = 4): 40 peminjaman, 78 detail, 15 denda, 23 eksemplar,
-- 13 anggota, dicatat 6 Agustus - 22 Oktober 2026.
-- Tanggal acuan laporan: 24-10-2026 (sama dengan p09).
--
-- Semua kueri dijalankan dengan ONLY_FULL_GROUP_BY aktif (baris di bawah).
-- Jalur ERD merujuk ERD konseptual proyek (p03_erd_25430121.png).
-- Cara memeriksa harapan: angka dicocokkan dengan hasil p09 dan dengan
-- cek silang di bagian paling bawah.
-- =====================================================================

USE perpus_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu, @@SESSION.sql_mode AS mode_sesi;


-- J01 | KI-01 (eksemplar dan judul buku yang sedang dipinjam)
-- Jalur ERD : peminjaman -> detail_peminjaman -> eksemplar -> buku
-- Jenis     : INNER JOIN 4 tabel
-- Pertanyaan: Eksemplar apa dan judul buku apa yang saat ini belum
--             dikembalikan, pada peminjaman nomor berapa?
-- Catatan   : "sedang dipinjam" berarti tanggal_kembali IS NULL. Syarat ini
--             di WHERE karena semua tabel memakai INNER JOIN.
-- Harapan   : 8 baris (= baris detail_peminjaman dengan tanggal_kembali
--             NULL; sama dengan kolom masih_dipinjam di p09 R05).
-- Hasil nyata: 8 baris, sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   Jatuh tempo paling awal 10-10-2026 (PMJ-261003-001 EX-0102 Pemrograman
--   Dasar; PMJ-261003-002 EX-0260 Kesehatan Ibu dan Anak), paling akhir 29-10-2026.
SELECT p.no_peminjaman,
       e.kode_eksemplar,
       b.judul_buku,
       dp.tanggal_jatuh_tempo
FROM detail_peminjaman dp
JOIN peminjaman p ON p.id_peminjaman = dp.id_peminjaman
JOIN eksemplar  e ON e.id_eksemplar  = dp.id_eksemplar
JOIN buku       b ON b.id_buku       = e.id_buku
WHERE dp.tanggal_kembali IS NULL
ORDER BY dp.tanggal_jatuh_tempo, p.no_peminjaman, e.kode_eksemplar;


-- J02 | KI-02 (peminjaman lewat jatuh tempo yang belum dikembalikan)
-- Jalur ERD : anggota -> peminjaman -> detail_peminjaman -> eksemplar
-- Jenis     : INNER JOIN 4 tabel
-- Pertanyaan: Anggota mana yang belum mengembalikan eksemplar padahal sudah
--             lewat jatuh tempo, dan sudah terlambat berapa hari?
-- Catatan   : hari_terlambat adalah atribut turunan di ERD, dihitung saat
--             kueri dijalankan dengan DATEDIFF terhadap tanggal acuan
--             24-10-2026 (bukan CURDATE(), supaya hasil tidak berubah-ubah).
-- Harapan   : paling banyak 8 baris, semuanya juga muncul di J01; semua
--             hari_terlambat > 0.
-- Hasil nyata: 3 baris, sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   A-0125 Sugeng 14 hari (PMJ-261003-001, EX-0102) | A-0170 Rizky Firmansyah
--   14 hari (PMJ-261003-002, EX-0260) | A-0150 Nur Aisyah 7 hari (PMJ-261010-001,
--   EX-0220). Lima eksemplar lain di J01 jatuh temponya 28-29 Oktober, belum
--   lewat pada tanggal acuan.
SELECT a.no_anggota,
       a.nama_anggota,
       p.no_peminjaman,
       e.kode_eksemplar,
       dp.tanggal_jatuh_tempo,
       DATEDIFF('2026-10-24', dp.tanggal_jatuh_tempo) AS hari_terlambat
FROM anggota a
JOIN peminjaman p         ON p.id_anggota    = a.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
WHERE dp.tanggal_kembali IS NULL
  AND dp.tanggal_jatuh_tempo < '2026-10-24'
ORDER BY hari_terlambat DESC, a.no_anggota, p.no_peminjaman, e.kode_eksemplar;


-- J03 | KI-03 (riwayat peminjaman seorang anggota, 12 bulan terakhir)
-- Jalur ERD : anggota -> peminjaman -> detail_peminjaman -> eksemplar -> buku
-- Jenis     : INNER JOIN 5 tabel (satu jalur penuh dari ERD)
-- Pertanyaan: Buku apa saja yang dipinjam anggota A-0110 sejak 24-10-2025
--             sampai 24-10-2026, kapan dipinjam, dan kapan dikembalikan?
-- Catatan   : anggota A-0110 dipilih karena paling banyak meminjam di p09 R05.
--             tanggal_kembali NULL berarti eksemplar belum dikembalikan.
-- Harapan   : 16 baris (= kolom eksemplar anggota A-0110 di p09 R05, dari
--             8 transaksi).
-- Hasil nyata: 16 baris dari 8 transaksi, sesuai harapan (XAMPP, dev_121,
--   16-12-2026). 15 eksemplar sudah kembali; satu belum (PMJ-261022-002, EX-0280
--   Kewirausahaan UMKM Desa, tanggal_kembali NULL).
SELECT a.no_anggota,
       a.nama_anggota,
       p.no_peminjaman,
       DATE(p.tanggal_jam_peminjaman) AS tanggal_pinjam,
       e.kode_eksemplar,
       b.judul_buku,
       dp.tanggal_kembali
FROM anggota a
JOIN peminjaman p         ON p.id_anggota     = a.id_anggota
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
JOIN buku b               ON b.id_buku        = e.id_buku
WHERE a.no_anggota = 'A-0110'
  AND p.tanggal_jam_peminjaman >= '2025-10-24'
  AND p.tanggal_jam_peminjaman <  '2026-10-25'
ORDER BY p.tanggal_jam_peminjaman, p.no_peminjaman, e.kode_eksemplar;


-- J04 | LEFT JOIN: anggota yang belum pernah meminjam (data tanpa pasangan)
-- Jalur ERD : anggota -> peminjaman (garis "melakukan", sisi peminjaman 0..N)
-- Jenis     : LEFT JOIN + GROUP BY + HAVING
-- Pertanyaan: Anggota mana yang terdaftar tetapi tidak punya satu pun
--             peminjaman?
-- Catatan   : syarat "tidak punya pasangan" berlaku pada hitungan kelompok,
--             jadi ditulis di HAVING. COUNT(p.id_peminjaman) mengabaikan
--             NULL; COUNT(*) akan menghitung 1 dan membuat hasil kosong.
-- Harapan   : 3 baris: A-0108, A-0112, A-0156 (sama dengan tiga anggota tanpa
--             pinjaman di p09 R05), semua jumlah_peminjaman = 0.
-- Hasil nyata: 3 baris, sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   A-0108 Suparman (nonaktif), A-0112 Endang Susilowati (nonaktif),
--   A-0156 Ilham Saputra (aktif); semua jumlah_peminjaman = 0.
SELECT a.no_anggota,
       a.nama_anggota,
       a.status_anggota,
       COUNT(p.id_peminjaman) AS jumlah_peminjaman
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, a.status_anggota
HAVING COUNT(p.id_peminjaman) = 0
ORDER BY a.no_anggota;


-- J05 | LEFT JOIN: eksemplar yang belum pernah dipinjam (data tanpa pasangan)
-- Jalur ERD : buku -> eksemplar -> detail_peminjaman
-- Jenis     : JOIN 3 tabel (INNER lalu LEFT) + GROUP BY + HAVING
-- Pertanyaan: Eksemplar mana (beserta judul bukunya) yang belum pernah
--             tercatat di detail peminjaman mana pun?
-- Catatan   : buku-eksemplar memakai INNER JOIN karena setiap eksemplar wajib
--             punya buku (id_buku NOT NULL). Eksemplar-detail memakai LEFT JOIN
--             karena eksemplar boleh belum pernah dipinjam.
-- Harapan   : jumlah baris = 23 - (jumlah eksemplar berbeda di
--             detail_peminjaman, lihat cek silang di bawah); semua
--             kali_dipinjam = 0.
-- Hasil nyata: 1 baris, sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   EX-0271 Sejarah Desa dan Kearifan Lokal, rusak berat, tidak tersedia,
--   kali_dipinjam 0. Cek: 23 eksemplar - 22 pernah dipinjam = 1.
SELECT e.kode_eksemplar,
       b.judul_buku,
       e.kondisi_eksemplar,
       e.status_eksemplar,
       COUNT(dp.id_detail_peminjaman) AS kali_dipinjam
FROM eksemplar e
JOIN buku b                    ON b.id_buku       = e.id_buku
LEFT JOIN detail_peminjaman dp ON dp.id_eksemplar = e.id_eksemplar
GROUP BY e.id_eksemplar, e.kode_eksemplar, b.judul_buku,
         e.kondisi_eksemplar, e.status_eksemplar
HAVING COUNT(dp.id_detail_peminjaman) = 0
ORDER BY e.kode_eksemplar;


-- J06 | JOIN dengan agregasi: beban penanganan denda per petugas (AB-11)
-- Jalur ERD : petugas -> denda (garis "menangani")
-- Jenis     : LEFT JOIN + COUNT + SUM
-- Pertanyaan: Berapa kasus denda dan berapa total denda yang ditangani
--             setiap petugas, termasuk petugas yang belum menangani denda?
-- Catatan   : bukan KI; dipakai untuk memeriksa AB-11. LEFT JOIN menjaga
--             petugas tanpa denda tetap tampil dengan 0; IFNULL mengganti
--             NULL hasil SUM menjadi 0.
-- Harapan   : 5 baris (= COUNT(*) petugas); jumlah kasus_denda = 15
--             (= COUNT(*) denda); jumlah total_denda = Rp224.000
--             (= SUM(jumlah_denda), sama dengan p09 R02).
-- Hasil nyata: 5 baris, sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   PT-001 Yono 8 kasus Rp96.000 | PT-002 Sri Wahyuni 4, Rp72.000 |
--   PT-003 Bambang Kurniawan 2, Rp40.000 | PT-005 Wawan Setiadi 1, Rp16.000 |
--   PT-004 Lestari Handayani 0, Rp0. Jumlah: 15 kasus, Rp224.000.
SELECT pt.kode_petugas,
       pt.nama_petugas,
       COUNT(dn.id_denda) AS kasus_denda,
       IFNULL(SUM(dn.jumlah_denda), 0) AS total_denda
FROM petugas pt
LEFT JOIN denda dn ON dn.id_petugas = pt.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
ORDER BY total_denda DESC, pt.kode_petugas;


-- J07 | Perbandingan INNER JOIN dan LEFT JOIN pada pasangan anggota-peminjaman
-- Jalur ERD : anggota -> peminjaman
-- Jenis     : pembuktian untuk bagian analisis laporan
-- Pertanyaan: Berapa baris dan berapa anggota yang tampil jika memakai INNER
--             JOIN dibandingkan LEFT JOIN?
-- Catatan   : setiap peminjaman punya tepat satu anggota, jadi baris INNER =
--             jumlah peminjaman. LEFT JOIN menambah satu baris untuk setiap
--             anggota tanpa peminjaman.
-- Harapan   : baris_inner = 40, baris_left = 43 (40 + 3 anggota tanpa
--             pinjaman, cocok dengan J04), anggota_tampil_inner = 10
--             (13 - 3).
-- Hasil nyata: sesuai harapan (XAMPP, dev_121, 16-12-2026).
--   baris_inner 40, baris_left 43, anggota_tampil_inner 10.
SELECT
  (SELECT COUNT(*)
     FROM anggota a
     JOIN peminjaman p ON p.id_anggota = a.id_anggota)            AS baris_inner,
  (SELECT COUNT(*)
     FROM anggota a
     LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota)       AS baris_left,
  (SELECT COUNT(DISTINCT a.id_anggota)
     FROM anggota a
     JOIN peminjaman p ON p.id_anggota = a.id_anggota)            AS anggota_tampil_inner;


-- Cek silang: acuan harapan J01-J07
SELECT (SELECT COUNT(*) FROM peminjaman)                          AS peminjaman,
       (SELECT COUNT(*) FROM detail_peminjaman
         WHERE tanggal_kembali IS NULL)                           AS masih_dipinjam,
       (SELECT COUNT(*) FROM anggota)                             AS anggota,
       (SELECT COUNT(*) FROM petugas)                             AS petugas,
       (SELECT COUNT(*) FROM eksemplar)                           AS eksemplar,
       (SELECT COUNT(DISTINCT id_eksemplar)
          FROM detail_peminjaman)                                 AS eksemplar_pernah_dipinjam,
       (SELECT COUNT(*) FROM denda)                               AS denda,
       (SELECT SUM(jumlah_denda) FROM denda)                      AS total_denda;
