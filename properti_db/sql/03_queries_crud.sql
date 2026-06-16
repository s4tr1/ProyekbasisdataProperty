-- ============================================================
-- QUERY SQL: CRUD + JOIN + Advanced
-- Sistem Booking dan Jual Beli Properti
-- ============================================================

-- ============================================================
-- BAGIAN A: SELECT (READ)
-- ============================================================

-- A1. Tampilkan semua properti beserta nama agen yang menangani
SELECT
    p.id_properti,
    p.nama_unit,
    p.tipe_properti,
    p.status_ketersediaan,
    a.nama_agen
FROM properti p
JOIN agen a ON p.id_agen = a.id_agen
ORDER BY p.tipe_properti;

-- A2. Tampilkan detail lengkap properti dengan subtypenya (UNION ALL)
-- Rumah
SELECT
    p.id_properti,
    p.nama_unit,
    p.tipe_properti,
    p.status_ketersediaan,
    r.jumlah_lantai::TEXT AS detail1,
    r.jumlah_kamar::TEXT  AS detail2,
    NULL                  AS detail3
FROM properti p
JOIN rumah r ON p.id_properti = r.id_properti

UNION ALL

-- Apartemen
SELECT
    p.id_properti,
    p.nama_unit,
    p.tipe_properti,
    p.status_ketersediaan,
    ap.nomor_unit         AS detail1,
    ap.fasilitas          AS detail2,
    NULL                  AS detail3
FROM properti p
JOIN apartemen ap ON p.id_properti = ap.id_properti

UNION ALL

-- Tanah
SELECT
    p.id_properti,
    p.nama_unit,
    p.tipe_properti,
    p.status_ketersediaan,
    t.luas_m2::TEXT       AS detail1,
    t.zona_peruntukan     AS detail2,
    NULL                  AS detail3
FROM properti p
JOIN tanah t ON p.id_properti = t.id_properti;

-- A3. Hierarki agen (recursive relationship)
--     Tampilkan agen beserta nama supervisornya
SELECT
    a.id_agen,
    a.nama_agen,
    a.lisensi,
    s.nama_agen AS nama_supervisor
FROM agen a
LEFT JOIN agen s ON a.supervisor_id = s.id_agen
ORDER BY s.nama_agen NULLS FIRST;

-- A4. Riwayat transaksi lengkap (JOIN banyak tabel)
SELECT
    t.id_transaksi,
    t.tanggal_transaksi,
    t.tipe_transaksi,
    pb.nama_lengkap     AS nama_pembeli,
    pb.nomer_telfon,
    a.nama_agen,
    p.nama_unit         AS properti,
    p.tipe_properti,
    t.diskon
FROM transaksi t
JOIN pembeli pb               ON t.id_pembeli    = pb.id_pembeli
LEFT JOIN agen a              ON t.id_agen       = a.id_agen
JOIN transaksi_properti tp    ON t.id_transaksi  = tp.id_transaksi
JOIN properti p               ON tp.id_properti  = p.id_properti
ORDER BY t.tanggal_transaksi DESC;

-- A5. Detail transaksi BOOKING saja (ARC)
SELECT
    t.id_transaksi,
    pb.nama_lengkap,
    p.nama_unit,
    db.tanggal_mulai,
    db.tanggal_selesai,
    (db.tanggal_selesai - db.tanggal_mulai) AS durasi_hari,
    b.metode_bayar,
    b.tanggal_konfirmasi
FROM transaksi t
JOIN pembeli pb               ON t.id_pembeli   = pb.id_pembeli
JOIN transaksi_properti tp    ON t.id_transaksi  = tp.id_transaksi
JOIN properti p               ON tp.id_properti  = p.id_properti
JOIN detail_booking db        ON t.id_transaksi  = db.id_transaksi
LEFT JOIN bayar b             ON t.id_transaksi  = b.id_transaksi
WHERE t.tipe_transaksi = 'BOOKING';

-- A6. Detail transaksi JUAL_BELI saja (ARC)
SELECT
    t.id_transaksi,
    pb.nama_lengkap,
    p.nama_unit,
    djb.harga_jual,
    djb.biaya_notaris,
    (djb.harga_jual + COALESCE(djb.biaya_notaris, 0) - t.diskon) AS total_bayar,
    b.metode_bayar
FROM transaksi t
JOIN pembeli pb               ON t.id_pembeli   = pb.id_pembeli
JOIN transaksi_properti tp    ON t.id_transaksi  = tp.id_transaksi
JOIN properti p               ON tp.id_properti  = p.id_properti
JOIN detail_jual_beli djb     ON t.id_transaksi  = djb.id_transaksi
LEFT JOIN bayar b             ON t.id_transaksi  = b.id_transaksi
WHERE t.tipe_transaksi = 'JUAL_BELI';

-- A7. Statistik per agen
SELECT
    a.nama_agen,
    COUNT(DISTINCT p.id_properti)  AS total_properti,
    COUNT(DISTINCT t.id_transaksi) AS total_transaksi,
    SUM(djb.harga_jual)            AS total_penjualan
FROM agen a
LEFT JOIN properti p          ON a.id_agen       = p.id_agen
LEFT JOIN transaksi t         ON a.id_agen       = t.id_agen
LEFT JOIN detail_jual_beli djb ON t.id_transaksi = djb.id_transaksi
GROUP BY a.id_agen, a.nama_agen
ORDER BY total_penjualan DESC NULLS LAST;

-- A8. Properti yang ditransaksikan lebih dari 1 kali
SELECT
    p.id_properti,
    p.nama_unit,
    COUNT(tp.id_transaksi) AS jumlah_transaksi
FROM properti p
JOIN transaksi_properti tp ON p.id_properti = tp.id_properti
GROUP BY p.id_properti, p.nama_unit
HAVING COUNT(tp.id_transaksi) > 1;

-- ============================================================
-- BAGIAN B: INSERT (CREATE)
-- ============================================================

-- B1. Tambah agen baru
INSERT INTO agen (id_agen, nama_agen, lisensi, foto_profil, supervisor_id)
VALUES ('AG006', 'Fajar Nugroho', 'LIS-2024-006', NULL, 'AG001');

-- B2. Tambah pembeli baru
INSERT INTO pembeli (id_pembeli, nama_lengkap, nomer_telfon, alamat_email)
VALUES ('P006', 'Gina Maharani', '086789012345', 'gina@gmail.com');

-- B3. Tambah properti baru (rumah) — harus insert ke supertype dulu, lalu subtype
INSERT INTO properti (id_properti, nama_unit, deskripsi, status_ketersediaan, tipe_properti, id_agen)
VALUES ('PR007', 'Rumah Hook Perumahan Indah', 'Posisi sudut, 2 akses jalan', 'TERSEDIA', 'RUMAH', 'AG006');

INSERT INTO rumah (id_properti, jumlah_lantai, jumlah_kamar)
VALUES ('PR007', 1, 3);

-- B4. Tambah transaksi booking baru
INSERT INTO transaksi (id_transaksi, tanggal_transaksi, catatan_tambahan, diskon, tipe_transaksi, id_pembeli, id_agen)
VALUES ('TRX006', CURRENT_DATE, 'Booking weekend', 0, 'BOOKING', 'P006', 'AG006');

INSERT INTO transaksi_properti (id_transaksi, id_properti)
VALUES ('TRX006', 'PR007');

INSERT INTO detail_booking (id_transaksi, tanggal_mulai, tanggal_selesai)
VALUES ('TRX006', CURRENT_DATE + 7, CURRENT_DATE + 14);

INSERT INTO bayar (id_bayar, id_transaksi, metode_bayar, bukti_transfer, tanggal_konfirmasi)
VALUES ('PAY006', 'TRX006', 'Transfer Bank', 'bukti_trx006.jpg', CURRENT_DATE);

-- ============================================================
-- BAGIAN C: UPDATE
-- ============================================================

-- C1. Ubah status properti setelah terjual
UPDATE properti
SET status_ketersediaan = 'TERJUAL'
WHERE id_properti = 'PR007';

-- C2. Update nomor telepon pembeli
UPDATE pembeli
SET nomer_telfon = '089900001234'
WHERE id_pembeli = 'P006';

-- C3. Tambah catatan pada transaksi
UPDATE transaksi
SET catatan_tambahan = 'Sudah lunas - konfirmasi via WA'
WHERE id_transaksi = 'TRX006';

-- ============================================================
-- BAGIAN D: DELETE
-- ============================================================

-- D1. Hapus transaksi (cascade otomatis hapus detail_booking, bayar, transaksi_properti)
DELETE FROM transaksi
WHERE id_transaksi = 'TRX006';

-- D2. Hapus properti beserta subtypenya (cascade ke rumah/apartemen/tanah)
DELETE FROM properti
WHERE id_properti = 'PR007';

-- D3. Hapus agen (hanya jika tidak punya properti aktif)
DELETE FROM agen
WHERE id_agen = 'AG006'
  AND NOT EXISTS (
      SELECT 1 FROM properti WHERE id_agen = 'AG006'
  );

-- ============================================================
-- BAGIAN E: QUERY LANJUTAN (untuk presentasi)
-- ============================================================

-- E1. Properti tersedia beserta info lengkap subtype (CASE WHEN)
SELECT
    p.id_properti,
    p.nama_unit,
    p.tipe_properti,
    a.nama_agen,
    CASE p.tipe_properti
        WHEN 'RUMAH'      THEN r.jumlah_lantai || ' lantai, ' || r.jumlah_kamar || ' kamar'
        WHEN 'APARTEMEN'  THEN 'Unit ' || ap.nomor_unit || ' | ' || ap.fasilitas
        WHEN 'TANAH'      THEN t.luas_m2 || ' m² - ' || t.zona_peruntukan
    END AS detail_properti
FROM properti p
JOIN agen a ON p.id_agen = a.id_agen
LEFT JOIN rumah r       ON p.id_properti = r.id_properti
LEFT JOIN apartemen ap  ON p.id_properti = ap.id_properti
LEFT JOIN tanah t       ON p.id_properti = t.id_properti
WHERE p.status_ketersediaan = 'TERSEDIA';

-- E2. Rekap pembayaran per transaksi
SELECT
    b.id_transaksi,
    t.tipe_transaksi,
    pb.nama_lengkap,
    b.metode_bayar,
    b.tanggal_konfirmasi,
    b.bukti_transfer
FROM bayar b
JOIN transaksi t ON b.id_transaksi = t.id_transaksi
JOIN pembeli pb  ON t.id_pembeli   = pb.id_pembeli
ORDER BY b.tanggal_konfirmasi DESC;
