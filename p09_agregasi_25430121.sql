-- =====================================================================
-- p09_agregasi_25430121.sql - Laporan ringkasan proyek (Milestone 9)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121        Akun: dev_121
-- Data sampel p06 (P = 4): 40 peminjaman, 78 detail, 15 denda,
-- dicatat 6 Agustus - 22 Oktober 2026. Tanggal acuan laporan: 24-10-2026.
--
-- Semua kueri dijalankan dengan ONLY_FULL_GROUP_BY aktif (baris di bawah).
-- Setiap kolom non-agregat di SELECT juga ditulis di GROUP BY.
--
-- Cara memeriksa harapan: angka total setiap laporan harus sama dengan
-- jumlah baris tabel dasarnya (cek silang di bagian paling bawah).
-- =====================================================================

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');
SELECT CURRENT_USER() AS akun, NOW() AS waktu, @@SESSION.sql_mode AS mode_sesi;


-- R01 | KI-05 (bagian 1: jumlah peminjaman per bulan)
-- Pertanyaan: Berapa transaksi peminjaman dan berapa eksemplar yang
--             dipinjam setiap bulan, berapa rata-rata eksemplar per
--             transaksi, dan berapa totalnya?
-- Teknik    : JOIN peminjaman-detail, GROUP BY bulan, WITH ROLLUP,
--             COUNT(DISTINCT) vs COUNT(*)
-- Catatan   : satu peminjaman punya banyak detail, jadi setelah JOIN satu
--             transaksi muncul di beberapa baris. Transaksi dihitung dengan
--             COUNT(DISTINCT p.id_peminjaman); COUNT(*) menghitung eksemplar.
--             Baris total sengaja dibiarkan NULL: percobaan memberi label
--             IFNULL(DATE_FORMAT(...), 'TOTAL') ditolak ERROR 1055 karena
--             ekspresi di SELECT tidak sama dengan ekspresi di GROUP BY.
-- Harapan   : 3 bulan (Agustus-Oktober) + baris ROLLUP (bulan NULL) sebagai
--             total. Total transaksi = 40
--             (= COUNT(*) peminjaman) dan total eksemplar = 78
--             (= COUNT(*) detail_peminjaman), rata-rata total 78/40 = 1,95.
--             Tidak ada rata-rata bulanan di atas 6 (AB-02).
-- Hasil nyata: sesuai harapan (XAMPP, dev_121, 20-11-2026 18:27).
--   2026-08: 12 transaksi, 21 eksemplar (1,75) | 2026-09: 17, 41 (2,41)
--   2026-10: 11, 16 (1,45) | ROLLUP (NULL): 40, 78 (1,95)
SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(*) AS eksemplar_dipinjam,
       ROUND(COUNT(*) / COUNT(DISTINCT p.id_peminjaman), 2) AS rata_eks_per_transaksi
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') WITH ROLLUP;


-- R02 | KI-05 (bagian 2: jumlah pengembalian dan total denda per bulan)
-- Pertanyaan: Berapa eksemplar yang dikembalikan setiap bulan, berapa yang
--             terlambat (kena denda), berapa total dendanya, dan totalnya?
-- Teknik    : LEFT JOIN detail-denda, WHERE sebelum pengelompokan,
--             COUNT(kolom) mengabaikan NULL, IFNULL(SUM()), WITH ROLLUP
-- Catatan   : pengembalian dikelompokkan menurut tanggal_kembali (bukan
--             tanggal pinjam). Denda 1:1 dengan detail (uq_denda_detail),
--             jadi LEFT JOIN tidak melipatgandakan baris. Eksemplar yang
--             belum kembali (tanggal_kembali NULL) disaring di WHERE.
--             COUNT(dn.id_denda) hanya menghitung baris yang punya denda.
-- Harapan   : baris ROLLUP (bulan_kembali NULL): pengembalian = 70 (78 detail - 8 masih dipinjam),
--             terlambat = 15 (= COUNT(*) denda),
--             total denda = Rp224.000 (= SUM(jumlah_denda) tabel denda).
-- Hasil nyata: sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   2026-08: 16 kembali, 2 terlambat, Rp28.000 | 2026-09: 40, 7, Rp108.000
--   2026-10: 14, 6, Rp88.000 | ROLLUP (NULL): 70, 15, Rp224.000
SELECT DATE_FORMAT(dp.tanggal_kembali, '%Y-%m') AS bulan_kembali,
       COUNT(*) AS pengembalian,
       COUNT(dn.id_denda) AS terlambat,
       IFNULL(SUM(dn.jumlah_denda), 0) AS total_denda
FROM detail_peminjaman dp
LEFT JOIN denda dn ON dn.id_detail_peminjaman = dp.id_detail_peminjaman
WHERE dp.tanggal_kembali IS NOT NULL
GROUP BY DATE_FORMAT(dp.tanggal_kembali, '%Y-%m') WITH ROLLUP;


-- R03 | KI-04 (sebagian: buku populer per bulan)
-- Pertanyaan: Judul buku mana yang dipinjam paling sedikit 3 kali dalam
--             satu bulan, diurutkan dari yang paling sering?
-- Teknik    : JOIN 4 tabel, GROUP BY bulan + buku, HAVING COUNT(*) >= 3
-- Catatan   : syarat ">= 3 kali" berlaku pada hasil hitungan kelompok,
--             sehingga harus di HAVING; WHERE dikerjakan sebelum baris
--             dikelompokkan dan belum mengenal COUNT(*).
--             KI-04 meminta 10 teratas per bulan; peringkat per kelompok
--             butuh fungsi jendela (ROW_NUMBER) yang belum dipelajari, jadi
--             di sini dipakai ambang HAVING.
-- Harapan   : hanya pasangan bulan-buku dengan kali_dipinjam >= 3; buku
--             yang dipinjam 1-2 kali dalam bulan itu tidak muncul. Setiap
--             bulan (Agustus, September, Oktober) punya minimal satu buku.
-- Hasil nyata: 12 baris, sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   Agustus 3 buku (teratas BK-0107, 4 kali), September 7 buku (teratas
--   BK-0102 Pemrograman Dasar, 8 kali), Oktober 2 buku (BK-0103, BK-0104, 3 kali).
SELECT DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m') AS bulan,
       b.kode_buku,
       b.judul_buku,
       COUNT(*) AS kali_dipinjam
FROM peminjaman p
JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e          ON e.id_eksemplar   = dp.id_eksemplar
JOIN buku b               ON b.id_buku        = e.id_buku
GROUP BY DATE_FORMAT(p.tanggal_jam_peminjaman, '%Y-%m'),
         b.id_buku, b.kode_buku, b.judul_buku
HAVING COUNT(*) >= 3
ORDER BY bulan, kali_dipinjam DESC, b.kode_buku;


-- R04 | KI-06 (anggota yang masih memiliki denda belum lunas)
-- Pertanyaan: Anggota mana yang masih menunggak denda, berapa kali ia kena
--             denda, berapa total dendanya, dan berapa yang belum dibayar?
-- Teknik    : JOIN 4 tabel, SUM bersyarat dengan CASE, HAVING
-- Catatan   : status 'belum lunas' TIDAK ditulis di WHERE, karena kolom
--             total_denda harus tetap menjumlahkan denda yang sudah lunas.
--             Penyaringan anggota dilakukan setelah pengelompokan dengan
--             HAVING tunggakan > 0.
-- Harapan   : jumlah kolom tunggakan semua baris = Rp72.000 (= SUM denda
--             berstatus 'belum lunas'); anggota yang semua dendanya lunas
--             tidak muncul.
-- Hasil nyata: 2 baris, sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   A-0101 Rahmat Hidayat   | 3 kasus | Rp60.000 | tunggakan Rp60.000
--   A-0170 Rizky Firmansyah | 1 kasus | Rp12.000 | tunggakan Rp12.000
--   Jumlah tunggakan Rp72.000 = cek silang denda_belum_lunas.
SELECT a.no_anggota,
       a.nama_anggota,
       COUNT(*) AS kasus_denda,
       SUM(dn.jumlah_denda) AS total_denda,
       SUM(CASE WHEN dn.status_denda = 'belum lunas'
                THEN dn.jumlah_denda ELSE 0 END) AS tunggakan
FROM denda dn
JOIN detail_peminjaman dp ON dp.id_detail_peminjaman = dn.id_detail_peminjaman
JOIN peminjaman p         ON p.id_peminjaman         = dp.id_peminjaman
JOIN anggota a            ON a.id_anggota            = p.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
HAVING SUM(CASE WHEN dn.status_denda = 'belum lunas'
                THEN dn.jumlah_denda ELSE 0 END) > 0
ORDER BY tunggakan DESC, a.no_anggota;


-- R05 | KI-03 (ringkasan riwayat peminjaman anggota 12 bulan terakhir)
-- Pertanyaan: Untuk setiap anggota, berapa transaksi dan eksemplar yang
--             dipinjam dalam 12 bulan terakhir (sampai 24-10-2026), berapa
--             yang masih dipinjam, dan kapan pinjam pertama dan terakhir?
-- Teknik    : LEFT JOIN (anggota tanpa pinjaman tetap tampil),
--             COUNT(kolom) yang mengabaikan NULL, SUM kondisi, MIN, MAX
-- Catatan   : syarat periode ditaruh di ON, bukan di WHERE; jika di WHERE,
--             anggota tanpa pinjaman (tanggal NULL) ikut terbuang.
--             COUNT(*) tidak dipakai karena anggota tanpa pinjaman tetap
--             punya 1 baris hasil LEFT JOIN dan akan terhitung 1.
-- Harapan   : 13 baris (= COUNT(*) anggota); jumlah kolom transaksi = 40,
--             eksemplar = 78, masih_dipinjam = 8; anggota tanpa pinjaman
--             bernilai 0 dengan tanggal NULL.
-- Hasil nyata: 13 baris, sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   Teratas A-0110 Fajar Nugraha (8 transaksi, 16 eksemplar). Jumlah kolom:
--   transaksi 40, eksemplar 78, masih_dipinjam 8. Tiga anggota tanpa pinjaman
--   (A-0108, A-0112, A-0156) tampil dengan 0 dan tanggal NULL.
SELECT a.no_anggota,
       a.nama_anggota,
       a.status_anggota,
       COUNT(DISTINCT p.id_peminjaman) AS transaksi,
       COUNT(dp.id_detail_peminjaman) AS eksemplar,
       SUM(dp.id_detail_peminjaman IS NOT NULL
           AND dp.tanggal_kembali IS NULL) AS masih_dipinjam,
       DATE(MIN(p.tanggal_jam_peminjaman)) AS pertama,
       DATE(MAX(p.tanggal_jam_peminjaman)) AS terakhir
FROM anggota a
LEFT JOIN peminjaman p
       ON p.id_anggota = a.id_anggota
      AND p.tanggal_jam_peminjaman >= '2025-10-24'
      AND p.tanggal_jam_peminjaman <  '2026-10-25'
LEFT JOIN detail_peminjaman dp ON dp.id_peminjaman = p.id_peminjaman
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, a.status_anggota
ORDER BY transaksi DESC, a.no_anggota;


-- R06 | KI-07 (rekap kondisi dan status eksemplar)
-- Pertanyaan: Berapa eksemplar untuk setiap kombinasi kondisi dan status,
--             berapa subtotal per kondisi, dan berapa total koleksi?
-- Teknik    : GROUP BY dua kolom WITH ROLLUP
-- Catatan   : arti NULL hasil ROLLUP (kedua kolom NOT NULL di DDL, jadi
--             NULL pasti buatan ROLLUP):
--               kondisi terisi + status NULL -> subtotal satu kondisi
--               kondisi NULL  + status NULL -> total seluruh eksemplar
-- Harapan   : subtotal 'baik' = 21 (13 tersedia + 8 dipinjam), rusak ringan
--             1, rusak berat 1; total = 23 (= COUNT(*) eksemplar). Eksemplar
--             rusak berstatus 'tidak tersedia' (AB-06).
-- Hasil nyata: 8 baris, sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   baik/tersedia 13, baik/dipinjam 8, subtotal baik 21; rusak ringan 1;
--   rusak berat 1; total (NULL, NULL) 23.
SELECT e.kondisi_eksemplar,
       e.status_eksemplar,
       COUNT(*) AS jumlah
FROM eksemplar e
GROUP BY e.kondisi_eksemplar, e.status_eksemplar WITH ROLLUP;


-- R07 | Bukan KI (pemantauan AB-11: beban kerja petugas)
-- Pertanyaan: Petugas mana yang menangani paling sedikit 10 transaksi
--             peminjaman?
-- Teknik    : JOIN, GROUP BY petugas, HAVING COUNT(*) >= 10
-- Harapan   : hanya petugas dengan transaksi >= 10; jumlah semua petugas
--             (tanpa HAVING) = 40 transaksi.
-- Hasil nyata: 2 baris, sesuai harapan (XAMPP, dev_121, 20-11-2026).
--   PT-001 Yono 11 transaksi, PT-002 Sri Wahyuni 10. Petugas lain di bawah
--   10 (PT-003 9, PT-005 6, PT-004 4) tersaring oleh HAVING.
SELECT pt.kode_petugas,
       pt.nama_petugas,
       pt.status_petugas,
       COUNT(*) AS transaksi
FROM peminjaman p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas, pt.status_petugas
HAVING COUNT(*) >= 10
ORDER BY transaksi DESC, pt.kode_petugas;


-- Cek silang: jumlah baris tabel dasar sebagai acuan harapan R01-R07
SELECT (SELECT COUNT(*) FROM peminjaman)                         AS peminjaman,
       (SELECT COUNT(*) FROM detail_peminjaman)                  AS detail,
       (SELECT COUNT(*) FROM detail_peminjaman
         WHERE tanggal_kembali IS NOT NULL)                      AS sudah_kembali,
       (SELECT COUNT(*) FROM denda)                              AS denda,
       (SELECT SUM(jumlah_denda) FROM denda)                     AS total_denda,
       (SELECT SUM(jumlah_denda) FROM denda
         WHERE status_denda = 'belum lunas')                     AS denda_belum_lunas,
       (SELECT COUNT(*) FROM anggota)                            AS anggota,
       (SELECT COUNT(*) FROM eksemplar)                          AS eksemplar;
