-- =====================================================================
-- p12_cte_window_25430121.sql - Laporan peringkat dan tren (Milestone 12)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121        Akun: dev_121
-- Data sampel p06 (P = 4): 40 peminjaman, 78 detail, 15 denda, 23 eksemplar,
-- 13 anggota, dicatat 6 Agustus - 22 Oktober 2026. Tanggal acuan: 24-10-2026.
--
-- Semua kueri dijalankan dengan ONLY_FULL_GROUP_BY aktif (baris di bawah).
-- Setiap laporan ditulis dengan CTE bernama yang menjelaskan maknanya.
-- Jalur ERD merujuk ERD konseptual proyek (p03_erd_25430121.png).
-- Laporan: peringkat per kelompok (W01), total berjalan (W02), perubahan
-- antarperiode dengan LAG (W03), CTE rekursif (W04), ROW_NUMBER (W05).
-- =====================================================================

USE perpus_121;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu, VERSION() AS versi;


-- W01 | KI-04: sepuluh buku paling sering dipinjam per bulan (RANK)
-- Jalur ERD : peminjaman -> detail_peminjaman -> eksemplar -> buku
-- Pertanyaan: Buku apa saja yang masuk 10 besar peminjaman setiap bulan?
-- Catatan   : p09 R03 hanya bisa memakai ambang HAVING >= 3 karena peringkat
--             per kelompok butuh window function. Sekarang peringkat dihitung
--             per bulan dengan RANK() OVER (PARTITION BY bulan ...).
--             RANK dipilih supaya buku dengan jumlah pinjam sama mendapat
--             peringkat sama dan tidak ada yang tersisih secara acak.
-- Harapan   : tiap bulan (2026-08, 2026-09, 2026-10) punya peringkat mulai
--             dari 1; peringkat tertinggi per bulan sesuai p09 R03
--             (Agustus BK-0107 4 kali, September BK-0102 8 kali).
-- Hasil nyata: 30 baris, sesuai harapan (XAMPP, dev_121, 19-12-2026).
--   Tiap bulan 10 baris. Peringkat 1: Agustus BK-0107 (4 kali), September BK-0102
--   Pemrograman Dasar (8 kali), Oktober BK-0103 dan BK-0104 (3 kali, kembar).
--   BK-0112 di September (peringkat 11) tidak tampil karena batas 10 besar.
WITH pinjam_buku_bulanan AS (
  SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
         b.kode_buku, b.judul_buku,
         COUNT(*) AS kali_dipinjam
  FROM peminjaman p
  JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
  JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
  JOIN buku b               ON b.id_buku        = e.id_buku
  GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m'),
           b.id_buku, b.kode_buku, b.judul_buku),
peringkat_buku AS (
  SELECT bulan, kode_buku, judul_buku, kali_dipinjam,
         RANK() OVER (PARTITION BY bulan ORDER BY kali_dipinjam DESC) AS peringkat
  FROM pinjam_buku_bulanan)
SELECT bulan, peringkat, kode_buku, judul_buku, kali_dipinjam
FROM peringkat_buku
WHERE peringkat <= 10
ORDER BY bulan, peringkat, kode_buku;


-- W01b | Perbandingan ROW_NUMBER, RANK, DENSE_RANK (bulan 2026-09)
-- Jalur ERD : sama dengan W01
-- Pertanyaan: Apa bedanya ketiga fungsi peringkat pada jumlah pinjam yang sama?
-- Catatan   : ROW_NUMBER diberi pemutus nilai kembar (kode_buku) agar nomornya
--             pasti. RANK dan DENSE_RANK tanpa pemutus supaya kembarannya terlihat.
-- Harapan   : buku dengan kali_dipinjam sama punya peringkat_rank dan
--             peringkat_padat sama, tetapi nomor_baris tetap berbeda; setelah
--             kelompok kembar, peringkat_rank melompat, peringkat_padat tidak.
-- Hasil nyata: 11 baris, sesuai harapan. nomor_baris 1-11; peringkat_rank
--   1, 2, 2, 4, 4, 6, 6, 8, 8, 8, 11; peringkat_padat 1, 2, 2, 3, 3, 4, 4, 5, 5, 5, 6.
WITH pinjam_buku_bulanan AS (
  SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
         b.kode_buku, b.judul_buku,
         COUNT(*) AS kali_dipinjam
  FROM peminjaman p
  JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
  JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
  JOIN buku b               ON b.id_buku        = e.id_buku
  GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m'),
           b.id_buku, b.kode_buku, b.judul_buku)
SELECT bulan, kode_buku, judul_buku, kali_dipinjam,
       ROW_NUMBER() OVER (PARTITION BY bulan
                          ORDER BY kali_dipinjam DESC, kode_buku) AS nomor_baris,
       RANK()       OVER (PARTITION BY bulan
                          ORDER BY kali_dipinjam DESC) AS peringkat_rank,
       DENSE_RANK() OVER (PARTITION BY bulan
                          ORDER BY kali_dipinjam DESC) AS peringkat_padat
FROM pinjam_buku_bulanan
WHERE bulan = '2026-09'
ORDER BY nomor_baris;


-- W02 | KI-05 (bagian 1): total berjalan peminjaman per bulan
-- Jalur ERD : peminjaman -> detail_peminjaman
-- Pertanyaan: Berapa transaksi dan eksemplar yang dipinjam tiap bulan, dan
--             berapa totalnya sampai bulan itu?
-- Catatan   : SUM(...) OVER (ORDER BY bulan) menjumlahkan dari bulan pertama
--             sampai baris sekarang tanpa meringkas baris.
-- Harapan   : 3 bulan. Transaksi 12, 17, 11 dengan kumulatif 12, 29, 40;
--             eksemplar 21, 41, 16 dengan kumulatif 21, 62, 78
--             (sama dengan p09 R01; total 40 transaksi dan 78 eksemplar).
-- Hasil nyata: sesuai harapan. Transaksi 12, 17, 11 (kumulatif 12, 29, 40);
--   eksemplar 21, 41, 16 (kumulatif 21, 62, 78).
WITH pinjam_bulanan AS (
  SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
         COUNT(DISTINCT p.id_peminjaman) AS transaksi,
         COUNT(*) AS eksemplar
  FROM peminjaman p
  JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
  GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m'))
SELECT bulan, transaksi,
       SUM(transaksi) OVER (ORDER BY bulan) AS transaksi_kumulatif,
       eksemplar,
       SUM(eksemplar) OVER (ORDER BY bulan) AS eksemplar_kumulatif
FROM pinjam_bulanan
ORDER BY bulan;


-- W03 | KI-05 (bagian 2): perubahan total denda antarbulan dengan LAG
-- Jalur ERD : denda -> detail_peminjaman
-- Pertanyaan: Berapa total denda tiap bulan pengembalian, dan naik atau turun
--             berapa dibanding bulan sebelumnya?
-- Catatan   : bulan dikelompokkan menurut tanggal_kembali (seperti p09 R02).
--             LAG mengambil bulan sebelumnya di hasil CTE, dan baris pertama
--             selisihnya NULL karena tidak punya pembanding.
-- Harapan   : 2026-08: 2 kasus Rp28.000, selisih NULL | 2026-09: 7 kasus
--             Rp108.000, selisih +80.000 | 2026-10: 6 kasus Rp88.000,
--             selisih -20.000 (total 15 kasus Rp224.000, sama dengan p09 R02).
-- Hasil nyata: sesuai harapan. 2026-08: 2 kasus Rp28.000 | 2026-09: 7 kasus
--   Rp108.000, selisih +80.000 | 2026-10: 6 kasus Rp88.000, selisih -20.000.
WITH denda_bulanan AS (
  SELECT DATE_FORMAT(dp.tanggal_kembali, '%Y-%m') AS bulan_kembali,
         COUNT(*) AS kasus,
         SUM(dn.jumlah_denda) AS total_denda
  FROM denda dn
  JOIN detail_peminjaman dp ON dp.id_detail_peminjaman = dn.id_detail_peminjaman
  GROUP BY DATE_FORMAT(dp.tanggal_kembali, '%Y-%m'))
SELECT bulan_kembali, kasus, total_denda,
       LAG(total_denda) OVER (ORDER BY bulan_kembali) AS denda_bulan_lalu,
       total_denda - LAG(total_denda) OVER (ORDER BY bulan_kembali) AS selisih
FROM denda_bulanan
ORDER BY bulan_kembali;


-- W04 | CTE rekursif: tanggal tanpa peminjaman 1-24 Oktober 2026
-- Jalur ERD : peminjaman (dibandingkan dengan deret tanggal kalender)
-- Pertanyaan: Pada tanggal berapa saja di Oktober tidak ada peminjaman?
-- Catatan   : tabel peminjaman hanya berisi tanggal yang ada transaksinya,
--             jadi deret tanggal dibangkitkan dulu (CTE rekursif), lalu
--             LEFT JOIN dan HAVING transaksi = 0. Jam operasional perpustakaan
--             tidak ada di data, sehingga hari Minggu hanya diberi label,
--             tidak dianggap pasti tutup.
-- Harapan   : jumlah tanggal tanpa peminjaman + jumlah tanggal dengan
--             peminjaman = 24 (lihat cek silang di bawah).
-- Hasil nyata: 16 tanggal tanpa peminjaman: 2, 4, 6, 7, 8, 11, 12, 13, 14, 15,
--   17, 18, 19, 20, 23, 24 Oktober (4, 11, dan 18 Oktober hari Minggu). Ada 8
--   tanggal dengan peminjaman, jadi 16 + 8 = 24 (cocok dengan cek silang).
WITH RECURSIVE kalender_oktober AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY
  FROM kalender_oktober
  WHERE tgl_kalender < '2026-10-24')
SELECT k.tgl_kalender,
       CASE WHEN DAYOFWEEK(k.tgl_kalender) = 1
            THEN 'Minggu' ELSE 'bukan Minggu' END AS hari,
       COUNT(p.id_peminjaman) AS transaksi
FROM kalender_oktober k
LEFT JOIN peminjaman p ON DATE(p.tanggal_jam_peminjaman) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING transaksi = 0
ORDER BY k.tgl_kalender;


-- W05 | KI-03 (pelengkap): peminjaman terakhir setiap anggota dengan ROW_NUMBER
-- Jalur ERD : anggota -> peminjaman -> detail_peminjaman
-- Pertanyaan: Peminjaman terakhir setiap anggota yang pernah meminjam, kapan,
--             dan berapa eksemplar?
-- Catatan   : yang diminta tepat satu peminjaman per anggota, jadi
--             ROW_NUMBER dipakai (RANK bisa mengembalikan dua baris untuk
--             waktu yang sama). id_peminjaman DESC memutus waktu kembar.
--             Anggota tanpa peminjaman tidak muncul karena memakai INNER JOIN.
-- Harapan   : 10 baris (13 anggota - 3 anggota tanpa peminjaman, sama dengan
--             anggota_tampil_inner di p10 J07).
-- Hasil nyata: 10 baris, sesuai harapan. Terbaru A-0110 Fajar Nugraha
--   (PMJ-261022-002, 22-10-2026 15:15), terlama A-0142 Teguh Santoso
--   (PMJ-260909-001, 09-09-2026).
WITH pinjam_anggota AS (
  SELECT p.id_anggota, p.id_peminjaman, p.no_peminjaman,
         p.tanggal_jam_peminjaman,
         COUNT(*) AS eksemplar
  FROM peminjaman p
  JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
  GROUP BY p.id_anggota, p.id_peminjaman, p.no_peminjaman,
           p.tanggal_jam_peminjaman),
pinjam_terakhir AS (
  SELECT id_anggota, no_peminjaman, tanggal_jam_peminjaman, eksemplar,
         ROW_NUMBER() OVER (PARTITION BY id_anggota
                            ORDER BY tanggal_jam_peminjaman DESC,
                                     id_peminjaman DESC) AS urutan
  FROM pinjam_anggota)
SELECT a.no_anggota, a.nama_anggota, t.no_peminjaman,
       t.tanggal_jam_peminjaman, t.eksemplar
FROM pinjam_terakhir t
JOIN anggota a ON a.id_anggota = t.id_anggota
WHERE t.urutan = 1
ORDER BY t.tanggal_jam_peminjaman DESC, a.no_anggota;


-- Cek silang: acuan harapan W01-W05
SELECT (SELECT COUNT(*) FROM peminjaman)                          AS peminjaman,
       (SELECT COUNT(*) FROM detail_peminjaman)                   AS detail,
       (SELECT COUNT(DISTINCT id_anggota) FROM peminjaman)        AS anggota_pernah_pinjam,
       (SELECT COUNT(DISTINCT DATE(tanggal_jam_peminjaman))
          FROM peminjaman
         WHERE tanggal_jam_peminjaman >= '2026-10-01'
           AND tanggal_jam_peminjaman <  '2026-10-25')            AS tanggal_ada_peminjaman_okt,
       (SELECT COUNT(*) FROM denda)                               AS denda,
       (SELECT SUM(jumlah_denda) FROM denda)                      AS total_denda;
