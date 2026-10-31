-- =====================================================================
-- p07_kueri_25430121.sql - Kueri satu tabel proyek (Milestone 7)
-- Proyek    : Perpustakaan Pakde DS
-- Nama      : Danang Setiawan   NIM: 25430121   Kelas: A
-- Basis data: perpus_121        Akun: dev_121
-- Data sampel dicatat sampai 24-10-2026.
-- =====================================================================

SELECT CURRENT_USER() AS akun, NOW() AS waktu;


-- Q01 | KI-07 (sebagian: judul buku ada di tabel buku, butuh JOIN - Pertemuan 10)
-- Pertanyaan: Eksemplar mana saja yang kondisinya rusak (rusak ringan atau
--             rusak berat), bagaimana statusnya, dan tindakan apa yang perlu
--             dilakukan petugas terhadap masing-masing eksemplar?
-- Operator/fungsi: IN, CASE
-- Harapan: Hanya eksemplar berkondisi 'rusak ringan' atau 'rusak berat' yang
--          muncul (eksemplar 'baik' tidak ikut), berstatus 'tidak tersedia',
--          dengan tindakan 'Perbaiki' untuk rusak ringan dan 'Ganti / afkir'
--          untuk rusak berat, urut kode eksemplar. Dari tabel eksemplar
--          diperkirakan 2 baris:
--            EX-0271 | rusak berat  | tidak tersedia | Ganti / afkir
--            EX-0290 | rusak ringan | tidak tersedia | Perbaiki
-- Hasil nyata: 2 baris, sesuai harapan (dijalankan 31-10-2026 19:33, dev_121).
--   EX-0271 | rusak berat  | tidak tersedia | Ganti / afkir
--   EX-0290 | rusak ringan | tidak tersedia | Perbaiki
--   Eksemplar berkondisi 'baik' tidak ikut tampil karena tersaring oleh IN.
SELECT kode_eksemplar,
       kondisi_eksemplar,
       status_eksemplar,
       CASE kondisi_eksemplar
           WHEN 'rusak ringan' THEN 'Perbaiki'
           WHEN 'rusak berat'  THEN 'Ganti / afkir'
       END AS tindakan
FROM eksemplar
WHERE kondisi_eksemplar IN ('rusak ringan', 'rusak berat')
ORDER BY kode_eksemplar;


-- Q02 | KI-01 (sebagian: kode eksemplar dan judul butuh JOIN - Pertemuan 10)
-- Pertanyaan: Eksemplar mana saja yang saat ini masih dipinjam (belum
--             dikembalikan), dan kapan jatuh temponya?
-- Operator/fungsi: IS NULL
-- Harapan: Muncul baris detail peminjaman yang tanggal_kembali-nya NULL, urut
--          dari jatuh tempo paling awal. Jumlah barisnya sama dengan jumlah
--          eksemplar berstatus 'dipinjam' di tabel eksemplar, yaitu 8.
--          Dari tabel detail_peminjaman diperkirakan:
--            id_detail | id_peminjaman | id_eksemplar | tanggal_jatuh_tempo
--            65        | 31            | 2            | 2026-10-10
--            66        | 32            | 19           | 2026-10-10
--            72        | 35            | 10           | 2026-10-17
--            74        | 37            | 6            | 2026-10-28
--            75        | 38            | 8            | 2026-10-28
--            76        | 39            | 11           | 2026-10-29
--            77        | 39            | 13           | 2026-10-29
--            78        | 40            | 22           | 2026-10-29
-- Hasil nyata: 8 baris, sesuai harapan (dijalankan 31-10-2026 19:37, dev_121).
--   Baris dan urutannya sama dengan harapan (id_detail 65, 66, 72, 74, 75,
--   76, 77, 78). Jumlahnya sama dengan 8 eksemplar berstatus 'dipinjam',
--   jadi status di tabel eksemplar konsisten dengan data peminjaman.
SELECT id_detail_peminjaman,
       id_peminjaman,
       id_eksemplar,
       tanggal_jatuh_tempo
FROM detail_peminjaman
WHERE tanggal_kembali IS NULL
ORDER BY tanggal_jatuh_tempo;


-- Q03 | KI-02 (sebagian: nama anggota butuh JOIN - Pertemuan 10)
-- Pertanyaan: Peminjaman mana yang sudah lewat jatuh tempo tetapi belum
--             dikembalikan per 24-10-2026, berapa hari keterlambatannya,
--             dan termasuk kategori terlambat ringan (<= 7 hari) atau berat?
-- Operator/fungsi: IS NULL, DATEDIFF, CASE
-- Tanggal acuan: '2026-10-24' (tanggal terakhir data dicatat)
-- Alasan memilih tanggal acuan (bukan CURDATE()):
--   Data sampel hanya dicatat sampai 24-10-2026. Jika memakai CURDATE(),
--   hasil berubah setiap hari kueri dijalankan (misal pada 31-10-2026
--   detail 74-78 ikut dianggap terlambat dan jumlah hari bertambah), padahal
--   pengembalian setelah 24-10-2026 belum tercatat. Tanggal acuan tetap
--   membuat hasil konsisten, dapat diulang, dan sesuai kondisi data.
-- Harapan: Muncul detail yang belum kembali dengan jatuh tempo sebelum
--          24-10-2026, beserta hari terlambat dan kategorinya, urut dari yang
--          paling lama terlambat. Dihitung manual dari tabel diperkirakan 3 baris:
--            id_detail | id_eksemplar | jatuh_tempo | hari_terlambat | kategori
--            65        | 2            | 2026-10-10  | 14             | berat
--            66        | 19           | 2026-10-10  | 14             | berat
--            72        | 10           | 2026-10-17  | 7              | ringan
--          Tepat 7 hari masuk 'ringan' karena kondisinya <= 7.
-- Hasil nyata: 3 baris, sesuai harapan (dijalankan 31-10-2026 19:39, dev_121).
--   65 | 2  | 2026-10-10 | 14 | berat
--   66 | 19 | 2026-10-10 | 14 | berat
--   72 | 10 | 2026-10-17 | 7  | ringan
--   Detail 74-78 tidak muncul karena jatuh temponya (28/29-10) belum lewat
--   dari tanggal acuan 24-10-2026.
SELECT id_detail_peminjaman,
       id_eksemplar,
       tanggal_jatuh_tempo,
       DATEDIFF('2026-10-24', tanggal_jatuh_tempo) AS hari_terlambat,
       CASE
           WHEN DATEDIFF('2026-10-24', tanggal_jatuh_tempo) <= 7 THEN 'ringan'
           ELSE 'berat'
       END AS kategori_terlambat
FROM detail_peminjaman
WHERE tanggal_kembali IS NULL
  AND tanggal_jatuh_tempo < '2026-10-24'
ORDER BY hari_terlambat DESC;


-- Q04 | KI-03 (sebagian: buku yang dipinjam butuh JOIN - Pertemuan 10)
-- Cari id anggota dulu (tidak menebak). Hasil: id_anggota = 7
--   (no_anggota A-0125, nama_anggota Sugeng)
SELECT id_anggota, no_anggota, nama_anggota
FROM anggota
WHERE no_anggota = 'A-0125';

-- Pertanyaan: Kapan saja anggota A-0125 (Sugeng) meminjam buku dalam
--             12 bulan terakhir, dan petugas mana yang melayaninya?
-- Operator/fungsi: BETWEEN, DATE_FORMAT
-- Rentang 12 bulan terakhir dihitung dari tanggal acuan 24-10-2026.
-- Harapan: Muncul transaksi milik id_anggota 7 antara 24-10-2025 00:00 dan
--          24-10-2026 23:59, waktu pinjam tampil dd-mm-yyyy hh:mm, urut dari
--          yang terlama. Harapan disusun dari tangkapan layar tabel peminjaman
--          yang hanya memuat id 1-25, sehingga diperkirakan 2 baris:
--            PMJ-260819-001 | 19-08-2026 10:30 | 5
--            PMJ-260821-002 | 21-08-2026 15:45 | 2
-- Hasil nyata: 5 baris, TIDAK sesuai harapan (dijalankan 31-10-2026 19:42,
--   dev_121). Pencarian id menghasilkan id_anggota = 7 (A-0125, Sugeng).
--     PMJ-260819-001 | 19-08-2026 10:30 | 5
--     PMJ-260821-002 | 21-08-2026 15:45 | 2
--     PMJ-261003-001 | 03-10-2026 09:40 | 1
--     PMJ-261005-001 | 05-10-2026 14:30 | 1
--     PMJ-261021-002 | 21-10-2026 15:25 | 1
-- Catatan: Harapan saya hanya 2 baris karena saya menyusunnya dari tampilan
--   tabel peminjaman yang hanya memuat 25 baris pertama (id 1-25), sedangkan
--   tabel itu berisi 40 baris. Tiga transaksi Sugeng di bulan Oktober
--   (id 31, 33, 38) ada di halaman yang tidak saya lihat. Kuerinya sudah
--   benar; yang kurang adalah pengamatan saya. Pelajarannya: saat menyusun
--   harapan, centang "Tampilkan semua" agar seluruh baris terlihat.
--   PMJ-261005-001 adalah slip contoh dari dokumen kebutuhan Modul 2.
SELECT no_peminjaman,
       DATE_FORMAT(tanggal_jam_peminjaman, '%d-%m-%Y %H:%i') AS waktu_pinjam,
       id_petugas
FROM peminjaman
WHERE id_anggota = 7
  AND tanggal_jam_peminjaman BETWEEN '2025-10-24 00:00:00'
                                 AND '2026-10-24 23:59:59'
ORDER BY tanggal_jam_peminjaman;


-- Q05 | KI-05 (pendukung: jumlah per bulan butuh COUNT + GROUP BY - Pertemuan 9)
-- Pertanyaan: Transaksi peminjaman apa saja yang terjadi selama bulan
--             September 2026, kapan waktunya, oleh anggota siapa, dan
--             dilayani petugas siapa?
-- Operator/fungsi: >= ... < (pola rentang bulan dari buku)
-- Harapan: Muncul semua peminjaman dari 01-09-2026 00:00:00 sampai sebelum
--          01-10-2026 (termasuk transaksi 30-09 jam berapa pun), urut waktu
--          pinjam; transaksi Agustus dan Oktober tidak ikut. Diperkirakan
--          17 baris (id_peminjaman 13-29): 13 baris terlihat di tangkapan layar
--          (PMJ-260904-001 s.d. PMJ-260924-001), ditambah 4 baris id 26-29
--          yang tanggalnya diperkirakan dari jatuh tempo di detail_peminjaman
--          (25, 26, 30, dan 30 September 2026).
-- Hasil nyata: 17 baris, sesuai harapan (dijalankan 31-10-2026 19:44, dev_121).
--   Dari PMJ-260904-001 (04-09 08:05) sampai PMJ-260930-002 (30-09 12:15).
--   Empat baris yang saya perkirakan dari jatuh tempo memang muncul:
--   PMJ-260925-001, PMJ-260926-001, PMJ-260930-001, PMJ-260930-002.
--   Transaksi 30-09 pukul 12:15 tetap ikut karena batas atasnya
--   '< 2026-10-01', bukan '<= 2026-09-30' (jebakan DATETIME).
SELECT no_peminjaman,
       tanggal_jam_peminjaman,
       id_anggota,
       id_petugas
FROM peminjaman
WHERE tanggal_jam_peminjaman >= '2026-09-01'
  AND tanggal_jam_peminjaman <  '2026-10-01'
ORDER BY tanggal_jam_peminjaman;


-- Q06 | KI-06 (sebagian: identitas anggota butuh JOIN 3 tabel - Pertemuan 10)
-- Pertanyaan: Denda mana saja yang belum dibayar, untuk detail peminjaman
--             yang mana, dan berapa jumlahnya dalam format rupiah?
-- Operator/fungsi: IS NULL, CONCAT, FORMAT
-- Harapan: Muncul denda yang tanggal_bayar_denda-nya NULL (status
--          'belum lunas'), jumlah tampil seperti 'Rp20.000' (pemisah ribuan
--          titik, tanpa desimal), urut id_denda. Dari tabel denda
--          diperkirakan 4 baris:
--            7  | 39 | belum lunas | Rp20.000
--            8  | 40 | belum lunas | Rp20.000
--            9  | 41 | belum lunas | Rp20.000
--            10 | 62 | belum lunas | Rp12.000
--          Total denda belum dibayar Rp72.000 (dihitung manual, belum dapat
--          dihitung dengan kueri satu tabel tanpa SUM - Pertemuan 9).
-- Hasil nyata: 4 baris, sesuai harapan (dijalankan 31-10-2026 19:47, dev_121).
--   7  | 39 | belum lunas | Rp20.000
--   8  | 40 | belum lunas | Rp20.000
--   9  | 41 | belum lunas | Rp20.000
--   10 | 62 | belum lunas | Rp12.000
--   Semua denda dengan tanggal_bayar_denda NULL memang berstatus 'belum
--   lunas', jadi kedua kolom itu konsisten.
SELECT id_denda,
       id_detail_peminjaman,
       status_denda,
       CONCAT('Rp', FORMAT(jumlah_denda, 0, 'id_ID')) AS denda_rupiah
FROM denda
WHERE tanggal_bayar_denda IS NULL
ORDER BY id_denda;


-- Q07 | Bukan KI (pemantauan AB-04: perpanjangan maksimal 1 kali)
-- Pertanyaan: Detail peminjaman mana saja yang sudah diperpanjang 1 kali,
--             dan apakah setelah diperpanjang eksemplarnya dikembalikan
--             tepat waktu, terlambat, atau masih dipinjam?
-- Operator/fungsi: CASE
-- Harapan: Muncul detail dengan jumlah_perpanjangan = 1 beserta keterangan
--          'masih dipinjam' / 'kembali tepat waktu' / 'kembali terlambat',
--          urut id_detail_peminjaman. Dari tabel detail_peminjaman
--          diperkirakan 12 baris (8 tepat waktu, 4 terlambat, 0 masih
--          dipinjam), dan di seluruh tabel tidak ada perpanjangan lebih dari 1
--          (sesuai AB-04):
--            4  | 2026-08-21 | 2026-08-20 | 1 | kembali tepat waktu
--            16 | 2026-09-09 | 2026-09-12 | 1 | kembali terlambat
--            17 | 2026-09-09 | 2026-09-12 | 1 | kembali terlambat
--            18 | 2026-09-09 | 2026-09-12 | 1 | kembali terlambat
--            19 | 2026-09-09 | 2026-09-12 | 1 | kembali terlambat
--            30 | 2026-09-21 | 2026-09-16 | 1 | kembali tepat waktu
--            35 | 2026-09-26 | 2026-09-25 | 1 | kembali tepat waktu
--            36 | 2026-09-28 | 2026-09-27 | 1 | kembali tepat waktu
--            37 | 2026-09-28 | 2026-09-27 | 1 | kembali tepat waktu
--            38 | 2026-09-28 | 2026-09-27 | 1 | kembali tepat waktu
--            57 | 2026-10-10 | 2026-10-05 | 1 | kembali tepat waktu
--            58 | 2026-10-10 | 2026-10-05 | 1 | kembali tepat waktu
-- Hasil nyata: 12 baris, sesuai harapan (dijalankan 31-10-2026 19:49, dev_121).
--   8 'kembali tepat waktu' (id 4, 30, 35, 36, 37, 38, 57, 58) dan
--   4 'kembali terlambat' (id 16, 17, 18, 19), tidak ada 'masih dipinjam'.
--   Kolom jumlah_perpanjangan semuanya 1, sesuai AB-04.
SELECT id_detail_peminjaman,
       tanggal_jatuh_tempo,
       tanggal_kembali,
       jumlah_perpanjangan,
       CASE
           WHEN tanggal_kembali IS NULL                THEN 'masih dipinjam'
           WHEN tanggal_kembali <= tanggal_jatuh_tempo THEN 'kembali tepat waktu'
           ELSE 'kembali terlambat'
       END AS keterangan
FROM detail_peminjaman
WHERE jumlah_perpanjangan = 1
ORDER BY id_detail_peminjaman;


-- Q08 | Bukan KI (pencarian katalog)
-- Pertanyaan: Buku apa saja yang judulnya mengandung kata 'Dasar', dan
--             siapa pengarangnya?
-- Operator/fungsi: LIKE, UPPER
-- Harapan: Muncul buku yang judulnya memuat kata 'Dasar' di posisi mana pun,
--          judul tampil huruf kapital semua, urut kode buku. Dari tabel buku
--          diperkirakan 2 baris:
--            BK-0101 | BASIS DATA DASAR  | Abdul Karim
--            BK-0102 | PEMROGRAMAN DASAR | Hendro Wibisono
-- Hasil nyata: 2 baris, sesuai harapan (dijalankan 31-10-2026 19:50, dev_121).
--   BK-0101 | BASIS DATA DASAR  | Abdul Karim
--   BK-0102 | PEMROGRAMAN DASAR | Hendro Wibisono
SELECT kode_buku,
       UPPER(judul_buku) AS judul,
       pengarang_buku
FROM buku
WHERE judul_buku LIKE '%Dasar%'
ORDER BY kode_buku;


-- Q09 | Bukan KI (pemantauan umur koleksi)
-- Pertanyaan: Buku apa saja yang terbit tahun 2022 sampai 2024, dan berapa
--             tahun umur masing-masing buku sekarang?
-- Operator/fungsi: BETWEEN, YEAR, CURDATE
-- Catatan: umur_buku bergantung pada tahun saat kueri dijalankan.
-- Harapan: Muncul buku terbitan 2022, 2023, atau 2024 (kedua batas ikut),
--          umur buku = tahun sekarang - tahun terbit, urut tahun terbit lalu
--          kode buku. Dari tabel buku, bila dijalankan tahun 2026,
--          diperkirakan 7 baris:
--            BK-0103 | Algoritma dan Pemrograman      | 2022 | 4
--            BK-0107 | Matematika SMP Kelas VIII      | 2022 | 4
--            BK-0102 | Pemrograman Dasar              | 2023 | 3
--            BK-0105 | Pertanian Organik untuk Pemula | 2023 | 3
--            BK-0112 | Atlas Indonesia dan Dunia      | 2023 | 3
--            BK-0101 | Basis Data Dasar               | 2024 | 2
--            BK-0108 | Bahasa Inggris Sehari-hari     | 2024 | 2
-- Hasil nyata: 7 baris, sesuai harapan (dijalankan 31-10-2026 19:52, dev_121).
--   Tahun 2022: BK-0103, BK-0107 (umur 4); 2023: BK-0102, BK-0105, BK-0112
--   (umur 3); 2024: BK-0101, BK-0108 (umur 2). Buku terbitan 2022 dan 2024
--   ikut tampil, membuktikan BETWEEN menyertakan kedua batasnya.
SELECT kode_buku,
       judul_buku,
       tahun_terbit_buku,
       YEAR(CURDATE()) - tahun_terbit_buku AS umur_buku
FROM buku
WHERE tahun_terbit_buku BETWEEN 2022 AND 2024
ORDER BY tahun_terbit_buku, kode_buku;


-- Q10 | Bukan KI (riwayat soft delete petugas, TA-2 Modul 6)
-- Pertanyaan: Petugas mana saja yang sudah dinonaktifkan (soft delete)?
-- Operator/fungsi: = (pembanding)
-- Harapan: Muncul petugas berstatus 'nonaktif' saja; datanya masih ada di
--          tabel (tidak dihapus) sehingga riwayat transaksinya tetap utuh.
--          Dari tabel petugas diperkirakan 2 baris:
--            PT-004 | Lestari Handayani | nonaktif
--            PT-005 | Wawan Setiadi     | nonaktif
-- Hasil nyata: 2 baris, sesuai harapan (dijalankan 31-10-2026 19:53, dev_121).
--   PT-004 | Lestari Handayani | nonaktif
--   PT-005 | Wawan Setiadi     | nonaktif
SELECT kode_petugas,
       nama_petugas,
       status_petugas
FROM petugas
WHERE status_petugas = 'nonaktif'
ORDER BY kode_petugas;


-- =====================================================================
-- Ringkasan cakupan operator/fungsi wajib (bagian F buku):
--   LIKE          : Q08
--   BETWEEN       : Q04, Q09
--   IN            : Q01
--   IS NULL       : Q02, Q03, Q06
--   CASE          : Q01, Q03, Q07
--   Fungsi tanggal: Q03 (DATEDIFF), Q04 (DATE_FORMAT), Q09 (YEAR, CURDATE)
--   Fungsi string : Q06 (CONCAT), Q08 (UPPER)
--
-- KI yang belum dapat dijawab dengan satu tabel (dilanjutkan di Pertemuan 9-12):
--   KI-04 (butuh COUNT per buku per bulan, JOIN, dan peringkat)
--   KI-05 (butuh COUNT/SUM per bulan dengan GROUP BY)
--   KI-01, KI-02, KI-03, KI-06, KI-07 baru terjawab sebagian (butuh JOIN)
-- =====================================================================