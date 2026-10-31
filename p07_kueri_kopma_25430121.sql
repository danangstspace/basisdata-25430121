-- =====================================================================
-- p07_kueri_kopma_25430121.sql - Kueri latihan Kopma (Modul 7)
-- Nama: Danang Setiawan
-- NIM: 25430121
-- Kelas: A
-- Basis data: kopma_121
-- =====================================================================

SELECT CURRENT_USER() AS akun, NOW() AS waktu;

-- K01 | KI-03
-- Pertanyaan: Barang apa saja yang stoknya di bawah stok minimum?
-- Harapan: 1 baris, yaitu MKN-001 (Roti Cokelat),
-- dengan nilai kurang = 4.
-- Hasil nyata: 1 baris ditampilkan, yaitu MKN-001
-- (Roti Cokelat), stok 6, stok minimum 10, kurang = 4.

SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC;


-- K02 | Pertanyaan ketua (bukan KI)
-- Pertanyaan: Barang apa saja yang termasuk kategori ATK atau minuman?
-- Harapan: 3 baris, yaitu dua barang kategori ATK
-- dan satu barang kategori minuman.
-- Hasil nyata: 3 baris ditampilkan:
-- ATK-001 (Pulpen Gel 0.5), ATK-002 (Buku Tulis 58),
-- dan MNM-001 (Air Mineral 600).

SELECT kode_barang, nama_barang, kategori_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman');


-- K03 | KI-01 (pendukung)
-- Pertanyaan: Nota apa saja yang tercatat pada September 2026?
-- Harapan: Nota PJ-2609-0142 tanggal 24 September
-- pukul 10:15 ikut ditampilkan.
-- Hasil nyata: 1 baris ditampilkan, yaitu PJ-2609-0142
-- dengan tanggal 2026-09-24 pukul 10:15:00
-- dan bayar_penjualan = 30000.

SELECT no_nota_penjualan, tgl_penjualan, bayar_penjualan
FROM penjualan
WHERE tgl_penjualan BETWEEN '2026-09-01 00:00:00'
                        AND '2026-09-30 23:59:59';


-- K04 | Pertanyaan ketua (bukan KI)
-- Pertanyaan: Siapa anggota yang tidak memiliki nomor HP?
-- Harapan: 1 anggota, yaitu Dewi Lestari.
-- Hasil nyata: 1 baris ditampilkan, yaitu AG0003
-- (Dewi Lestari), no_hp_anggota bernilai NULL.

SELECT no_anggota, nama_anggota, no_hp_anggota
FROM anggota
WHERE no_hp_anggota IS NULL;

-- K05 | Fungsi skalar: label anggota yang mudah dibaca
-- Pertanyaan: Bagaimana menampilkan identitas anggota beserta
-- tanggal daftar, nomor HP, dan keterangan diskonnya?
-- Harapan: Menampilkan maksimal 5 anggota yang namanya mengandung huruf 'a'.
-- Kolom anggota berisi gabungan nama dan nomor anggota.
-- Tanggal pendaftaran ditampilkan dalam format DD-MM-YYYY.
-- Nomor HP yang NULL ditampilkan sebagai tanda '-'.
-- Anggota berstatus aktif mendapat keterangan 'Diskon 5%',
-- sedangkan anggota lainnya mendapat keterangan 'Tanpa diskon'.
-- Hasil diurutkan berdasarkan tanggal pendaftaran dari terbaru ke terlama.
-- Hasil nyata: 3 baris ditampilkan.
-- Bagus Nugroho (AG0002) | 20-01-2025 | 081234500002 | Diskon 5%
-- Putri Maharani (AG0001) | 15-08-2024 | 081234500001 | Diskon 5%
-- Dewi Lestari (AG0003)   | 10-09-2023 | -            | Tanpa diskon
-- Catatan: alias tgl_daftar_anggota sama dengan nama kolom, sehingga ORDER BY
-- mengurutkan teks 'dd-mm-yyyy', bukan tanggal. Urutan di sini kebetulan benar.

SELECT CONCAT(nama_anggota, ' (', no_anggota, ')') AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y') AS tgl_daftar_anggota,
       IFNULL(no_hp_anggota, '-') AS hp,
       CASE status_anggota
           WHEN 'aktif' THEN 'Diskon 5%'
           ELSE 'Tanpa diskon'
       END AS keterangan
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY tgl_daftar_anggota DESC
LIMIT 5;

-- TA-2 (bukti) | Perbandingan dengan NULL
-- Hasil nyata: 0 baris, walaupun Dewi tidak punya nomor HP.
SELECT no_anggota, nama_anggota FROM anggota WHERE no_hp_anggota = NULL;

-- Hasil nyata: a = NULL, b = 1, c = 1, d = 0.
SELECT NULL = NULL AS a, NULL IS NULL AS b, '' = '' AS c, '' IS NULL AS d;

-- K06 | Lama keanggotaan setiap anggota
-- Pertanyaan: Berapa lama setiap anggota telah terdaftar dalam satuan hari?
-- Harapan (dihitung pada 31-10-2026):
-- Bagus: 649 hari, lama.
-- Putri: 807 hari, lama.
-- Dewi: 1147 hari, lama.
-- Hasil nyata:
-- AG0002 Bagus Nugroho: 649 hari, lama.
-- AG0001 Putri Maharani: 807 hari, lama.
-- AG0003 Dewi Lestari: 1147 hari, lama.
-- Ketiga anggota termasuk kategori 'lama'.

SELECT
    no_anggota,
    nama_anggota,
    tgl_daftar_anggota,
    DATEDIFF(CURDATE(), tgl_daftar_anggota) AS lama_hari,
    CASE
        WHEN DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180
            THEN 'baru'
        ELSE 'lama'
    END AS kategori
FROM anggota
ORDER BY lama_hari ASC;


-- Cari id nota dulu (tidak menebak). Hasil: id_penjualan = 1
SELECT id_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2609-0142';

-- K07 | KI-01 (pendukung): Subtotal setiap baris detail nota
-- Pertanyaan: Berapa subtotal setiap barang pada nota PJ-2609-0142?
-- Harapan: Terdapat 3 baris detail dengan subtotal
-- Pulpen 12000, Buku Tulis 13000, Air Mineral 4000.
-- Hasil nyata: 3 baris ditampilkan.
-- id_barang 1 (ATK-001): 3 x 4000 = 12000
-- id_barang 2 (ATK-002): 2 x 6500 = 13000
-- id_barang 3 (MNM-001): 1 x 4000 = 4000
-- Dibandingkan dengan nota Modul 2: ketiga subtotal cocok. Jumlah 29000 (dihitung manual),
-- diskon 5% = 1450, dan total 27550 tidak dapat diperoleh dari kueri ini (lihat TA-3).

SELECT
    id_barang,
    qty_detail_penjualan,
    harga_satuan_detail_penjualan,
    qty_detail_penjualan * harga_satuan_detail_penjualan AS subtotal
FROM detail_penjualan
WHERE id_penjualan = 1;

-- =====================================================
-- LATIHAN E
-- =====================================================

SELECT CURRENT_USER() AS akun, NOW() AS waktu;
-- =====================================================
-- E1 - Nama barang kapital dan harga format Rupiah
-- Pertanyaan:
-- Bagaimana menampilkan nama barang dengan huruf kapital
-- dan harga jual dalam format Rupiah?
--
-- Harapan sebelum menjalankan:
-- Menghasilkan 4 baris data barang.
-- Nama barang ditampilkan menggunakan huruf kapital.
-- Harga ditampilkan dengan format Rupiah:
-- PULPEN GEL 0.5  | Rp4.000
-- BUKU TULIS 58   | Rp6.500
-- AIR MINERAL 600 | Rp4.000
-- ROTI COKELAT    | Rp5.000
--
-- Hasil nyata:
-- 4 baris ditampilkan.
-- PULPEN GEL 0.5  | Rp4.000
-- BUKU TULIS 58   | Rp6.500
-- AIR MINERAL 600 | Rp4.000
-- ROTI COKELAT    | Rp5.000
--
-- Kesimpulan:
-- Fungsi UPPER() mengubah nama barang menjadi huruf kapital.
-- Fungsi FORMAT() mengubah harga menjadi teks dengan
-- pemisah ribuan gaya Indonesia.
-- Fungsi CONCAT() menggabungkan teks 'Rp' dengan hasil FORMAT().
-- =====================================================

SELECT
    UPPER(nama_barang) AS nama_barang,
    CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID')) AS harga_rupiah
FROM barang;


SELECT CURRENT_USER() AS akun, NOW() AS waktu;
-- =====================================================
-- E2A - OR tanpa tanda kurung (salah secara semantik)
-- Pertanyaan:
-- Barang kategori ATK atau minuman yang stoknya kurang dari 50.
--
-- Harapan sebelum menjalankan:
-- Operator AND dikerjakan lebih dahulu daripada OR.
-- Server membaca kondisi sebagai:
--
-- kategori_barang = 'ATK'
-- OR (kategori_barang = 'minuman' AND stok_barang < 50)
--
-- Diperkirakan menghasilkan 3 baris:
-- ATK-001 | Pulpen Gel 0.5  | ATK     | 117
-- ATK-002 | Buku Tulis 58   | ATK     | 78
-- MNM-001 | Air Mineral 600 | minuman | 47
--
-- Hasil nyata:
-- 3 baris ditampilkan.
-- id_barang 1 | Pulpen Gel 0.5  | ATK     | 117
-- id_barang 2 | Buku Tulis 58   | ATK     | 78
-- id_barang 3 | Air Mineral 600 | minuman | 47
--
-- Kesimpulan:
-- Hasil tidak sepenuhnya menjawab pertanyaan karena
-- barang kategori ATK tetap ditampilkan meskipun stoknya
-- tidak kurang dari 50.
-- =====================================================

SELECT
    id_barang,
    nama_barang,
    kategori_barang,
    stok_barang
FROM barang
WHERE kategori_barang = 'ATK'
   OR kategori_barang = 'minuman'
   AND stok_barang < 50;


SELECT CURRENT_USER() AS akun, NOW() AS waktu;
-- =====================================================
-- E2B - OR dengan tanda kurung (versi benar)
-- Pertanyaan:
-- Barang kategori ATK atau minuman yang stoknya kurang dari 50.
--
-- Harapan sebelum menjalankan:
-- Kondisi kategori ATK atau minuman dikelompokkan terlebih dahulu.
-- Setelah itu, hasilnya harus memenuhi kondisi stok kurang dari 50.
--
-- Diperkirakan menghasilkan 1 baris:
-- MNM-001 | Air Mineral 600 | minuman | 47
--
-- Hasil nyata:
-- 1 baris ditampilkan.
-- id_barang 3 | Air Mineral 600 | minuman | 47
--
-- Kesimpulan:
-- Tanda kurung memastikan kondisi stok kurang dari 50
-- berlaku untuk kategori ATK maupun minuman.
-- Hasilnya sesuai dengan pertanyaan.
-- =====================================================

SELECT
    id_barang,
    nama_barang,
    kategori_barang,
    stok_barang
FROM barang
WHERE (kategori_barang = 'ATK'
    OR kategori_barang = 'minuman')
    AND stok_barang < 50;



-- =====================================================
-- ANALISIS LATIHAN E.2
--
-- Pada versi tanpa tanda kurung, operator AND memiliki
-- prioritas lebih tinggi daripada OR. Karena itu, kondisi
-- dibaca sebagai:
--
-- kategori_barang = 'ATK'
-- OR (kategori_barang = 'minuman' AND stok_barang < 50)
--
-- Akibatnya, semua barang kategori ATK tetap ditampilkan,
-- termasuk ATK-001 dengan stok 117 dan ATK-002 dengan stok 78.
-- Hasilnya adalah 3 baris.
--
-- Pada versi dengan tanda kurung, kondisi dibaca sebagai:
--
-- (kategori_barang = 'ATK' OR kategori_barang = 'minuman')
-- AND stok_barang < 50
--
-- Artinya, barang harus termasuk kategori ATK atau minuman
-- sekaligus memiliki stok kurang dari 50.
-- Hasilnya hanya MNM-001 dengan stok 47.
--
-- Jadi, tanda kurung diperlukan agar prioritas kondisi
-- sesuai dengan maksud pertanyaan.
-- =====================================================