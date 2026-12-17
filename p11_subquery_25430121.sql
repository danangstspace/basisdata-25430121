-- =====================================================================
-- p11_subquery_25430121.sql - Kueri analitis proyek (Milestone 11)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121        Akun: dev_121
-- Data sampel p06 (P = 4): 40 peminjaman, 78 detail, 15 denda, 23 eksemplar,
-- 13 anggota, dicatat 6 Agustus - 22 Oktober 2026.
--
-- Semua kueri dijalankan dengan ONLY_FULL_GROUP_BY aktif (baris di bawah).
-- Jalur ERD merujuk ERD konseptual proyek (p03_erd_25430121.png).
-- Variasi yang diminta buku: skalar (P01), NOT EXISTS (P02), tabel turunan
-- (P04), dua operasi himpunan (P05 INTERSECT dan P06 EXCEPT), uji jebakan
-- NOT IN (P03), dan pembanding versi JOIN (P07).
-- =====================================================================

USE perpus_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu, @@SESSION.sql_mode AS mode_sesi;


-- P01 | Subquery skalar: denda di atas rata-rata
-- Jalur ERD : denda (satu tabel)
-- Pertanyaan: Denda mana yang nilainya di atas rata-rata semua denda?
-- Catatan   : subquery dalam kurung mengembalikan satu nilai (AVG), jadi
--             boleh dipakai dengan operator >. Pendukung KI-05 dan KI-06.
-- Harapan   : minimal 1 baris; semua jumlah_denda lebih besar dari
--             rata-rata (rata-rata 14.933, nilai antara 12.000 dan 20.000).
-- Hasil nyata: 6 baris, sesuai harapan (XAMPP, dev_121, 17-12-2026).
--   Denda id 7, 8, 9, 11, 12 masing-masing Rp20.000 dan id 2 Rp16.000; sembilan
--   denda lainnya di bawah rata-rata.
SELECT dn.id_denda,
       dn.jumlah_denda,
       dn.status_denda
FROM denda dn
WHERE dn.jumlah_denda > (SELECT AVG(jumlah_denda) FROM denda)
ORDER BY dn.jumlah_denda DESC, dn.id_denda;


-- P02 | NOT EXISTS: anggota yang belum pernah meminjam
-- Jalur ERD : anggota -> peminjaman
-- Pertanyaan: Anggota mana yang terdaftar tetapi tidak punya satu pun
--             peminjaman?
-- Catatan   : subquery berkorelasi: untuk setiap anggota, cek apakah ada
--             peminjaman miliknya. Nilai NULL tidak mengganggu.
-- Harapan   : 3 baris: A-0108, A-0112, A-0156 (sama dengan J04 di p10).
-- Hasil nyata: 3 baris, sesuai harapan (XAMPP, dev_121, 17-12-2026).
--   A-0108 Suparman (nonaktif), A-0112 Endang Susilowati (nonaktif),
--   A-0156 Ilham Saputra (aktif).
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (SELECT 1
                  FROM peminjaman p
                  WHERE p.id_anggota = a.id_anggota)
ORDER BY a.no_anggota;


-- P03 | Uji jebakan NOT IN terhadap NULL pada data proyek
-- Jalur ERD : (a) anggota -> peminjaman ; (b)-(e) petugas dan anggota
-- Catatan   : peminjaman.id_anggota NOT NULL (aman untuk NOT IN), tetapi
--             anggota.no_hp_anggota boleh NULL dan memang ada 2 anggota
--             tanpa nomor HP (A-0108 dan A-0142). Kasus uji (b)-(e) bertanya:
--             petugas mana yang nomor HP-nya tidak dipakai anggota mana pun?
--             Tidak ada nomor yang sama, jadi jawaban benar = kelima petugas.

-- (a) Pembanding aman: kolom NOT NULL, NOT IN setara NOT EXISTS
-- Harapan: 3 baris (A-0108, A-0112, A-0156).
-- Hasil nyata: 3 baris, sesuai harapan, sama dengan P02.
SELECT no_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM peminjaman)
ORDER BY no_anggota;

-- (b) Diagnosis: jumlah anggota tanpa nomor HP
-- Harapan: 2.
-- Hasil nyata: 2, sesuai harapan (A-0108 dan A-0142 tanpa nomor HP).
SELECT COUNT(*) AS anggota_tanpa_hp FROM anggota WHERE no_hp_anggota IS NULL;

-- (c) NOT IN pada kolom yang mengandung NULL (kena jebakan)
-- Harapan: Empty set (0 baris), tanpa galat.
-- Hasil nyata: Empty set, sesuai harapan. Satu NULL di daftar subquery membuat
--   NOT IN tidak pernah TRUE, padahal kelima petugas seharusnya muncul.
SELECT kode_petugas, nama_petugas
FROM petugas
WHERE no_hp_petugas NOT IN (SELECT no_hp_anggota FROM anggota);

-- (d) NOT EXISTS (benar)
-- Harapan: 5 baris (PT-001 sampai PT-005).
-- Hasil nyata: 5 baris (PT-001 sampai PT-005), sesuai harapan.
SELECT pt.kode_petugas, pt.nama_petugas
FROM petugas pt
WHERE NOT EXISTS (SELECT 1
                  FROM anggota a
                  WHERE a.no_hp_anggota = pt.no_hp_petugas)
ORDER BY pt.kode_petugas;

-- (e) NOT IN diperbaiki: NULL dibuang dari subquery
-- Harapan: 5 baris, sama dengan (d).
-- Hasil nyata: 5 baris, sama dengan (d), sesuai harapan.
SELECT kode_petugas, nama_petugas
FROM petugas
WHERE no_hp_petugas NOT IN (SELECT no_hp_anggota
                            FROM anggota
                            WHERE no_hp_anggota IS NOT NULL)
ORDER BY kode_petugas;


-- P04 | Tabel turunan: rata-rata eksemplar per peminjaman
-- Jalur ERD : peminjaman -> detail_peminjaman
-- Pertanyaan: Berapa rata-rata dan maksimum eksemplar per peminjaman?
-- Catatan   : jumlah eksemplar per peminjaman dihitung dulu di tabel turunan
--             t (satu baris per peminjaman), baru dirata-ratakan. AVG langsung
--             pada detail_peminjaman akan merata-ratakan baris detail, bukan
--             peminjaman. Mendukung KI-05 dan AB-02 (maksimum 6 per transaksi).
-- Harapan   : jumlah_peminjaman = 40, rata-rata 1,95 (= 78 / 40, sama dengan
--             p09 R01), maksimum tidak lebih dari 6.
-- Hasil nyata: 40 peminjaman, rata-rata 1,95, maksimum 6, sesuai harapan
--   (maksimum 6 tidak melanggar AB-02).
SELECT COUNT(*) AS jumlah_peminjaman,
       ROUND(AVG(t.jumlah), 2) AS rata_eks_per_peminjaman,
       MAX(t.jumlah) AS maks_eks
FROM (SELECT dp.id_peminjaman, COUNT(*) AS jumlah
      FROM detail_peminjaman dp
      GROUP BY dp.id_peminjaman) AS t;


-- P05 | Operasi himpunan INTERSECT: eksemplar yang dipinjam di Agustus dan Oktober
-- Jalur ERD : peminjaman -> detail_peminjaman -> eksemplar
-- Pertanyaan: Eksemplar mana yang dipinjam pada bulan Agustus dan juga pada
--             bulan Oktober 2026?
-- Catatan   : kedua sisi memilih satu kolom yang sama (kode_eksemplar).
--             INTERSECT menghapus duplikat otomatis.
-- Harapan   : hanya eksemplar yang muncul di kedua bulan; jumlah baris tidak
--             lebih banyak dari eksemplar berbeda yang dipinjam di Agustus.
-- Hasil nyata: 7 baris (XAMPP, dev_121, 17-12-2026): EX-0145, EX-0202, EX-0211,
--   EX-0220, EX-0221, EX-0231, EX-0280.
SELECT e.kode_eksemplar
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
WHERE p.tanggal_jam_peminjaman >= '2026-08-01'
  AND p.tanggal_jam_peminjaman <  '2026-09-01'
INTERSECT
SELECT e.kode_eksemplar
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
WHERE p.tanggal_jam_peminjaman >= '2026-10-01'
  AND p.tanggal_jam_peminjaman <  '2026-11-01';


-- P06 | Operasi himpunan EXCEPT: eksemplar yang belum pernah dipinjam
-- Jalur ERD : eksemplar -> detail_peminjaman
-- Pertanyaan: Eksemplar mana yang ada di koleksi tetapi tidak pernah dipinjam?
-- Catatan   : hasilnya harus sama dengan J05 di p10 (versi LEFT JOIN).
-- Harapan   : 1 baris: EX-0271 (23 eksemplar - 22 yang pernah dipinjam).
-- Hasil nyata: 1 baris, EX-0271, sesuai harapan; sama dengan J05 di p10.
SELECT kode_eksemplar
FROM eksemplar
EXCEPT
SELECT e.kode_eksemplar
FROM detail_peminjaman dp
JOIN eksemplar e ON e.id_eksemplar = dp.id_eksemplar;


-- P07 | Pembanding versi JOIN untuk kebutuhan P02 (anggota belum pernah meminjam)
-- Jalur ERD : anggota -> peminjaman
-- Catatan   : kebutuhan sama dengan P02, dikerjakan dengan LEFT JOIN + HAVING
--             (seperti J04 di p10). Hasil harus sama dengan P02 dan P03(a).
-- Harapan   : 3 baris: A-0108, A-0112, A-0156.
-- Hasil nyata: 3 baris, sesuai harapan, sama dengan P02 dan P03(a).
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
LEFT JOIN peminjaman p ON p.id_anggota = a.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, a.status_anggota
HAVING COUNT(p.id_peminjaman) = 0
ORDER BY a.no_anggota;


-- Cek silang: acuan harapan P01-P07
SELECT (SELECT COUNT(*) FROM peminjaman)                          AS peminjaman,
       (SELECT COUNT(*) FROM detail_peminjaman)                   AS detail,
       (SELECT COUNT(*) FROM anggota)                             AS anggota,
       (SELECT COUNT(*) FROM petugas)                             AS petugas,
       (SELECT COUNT(*) FROM eksemplar)                           AS eksemplar,
       (SELECT COUNT(DISTINCT id_eksemplar)
          FROM detail_peminjaman)                                 AS eksemplar_pernah_dipinjam,
       (SELECT COUNT(*) FROM denda)                               AS denda,
       (SELECT ROUND(AVG(jumlah_denda), 2) FROM denda)            AS rata_denda;
