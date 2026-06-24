-- ============================================================
-- QUERY SQL: CRUD + JOIN + Advanced
-- Sistem Booking dan Jual Beli Properti
-- ============================================================

-- ============================================================
-- BAGIAN A: SELECT (READ)
-- ============================================================

-- A1. Semua properti beserta admin yang menangani

SELECT
p.id_properti,
p.nama_unit,
p.tipe_properti,
p.status_ketersediaan,
a.nama_admin
FROM properti p
JOIN admin a
ON p.id_admin = a.id_admin
ORDER BY p.tipe_properti;

---

-- A2. Detail lengkap properti dan subtype

SELECT
p.id_properti,
p.nama_unit,
p.tipe_properti,
r.jumlah_lantai::TEXT AS detail1,
r.jumlah_kamar::TEXT AS detail2
FROM properti p
JOIN rumah r
ON p.id_properti = r.id_properti

UNION ALL

SELECT
p.id_properti,
p.nama_unit,
p.tipe_properti,
ap.nomor_unit,
ap.fasilitas
FROM properti p
JOIN apartemen ap
ON p.id_properti = ap.id_properti

UNION ALL

SELECT
p.id_properti,
p.nama_unit,
p.tipe_properti,
t.luas_m2::TEXT,
t.zona_peruntukan
FROM properti p
JOIN tanah t
ON p.id_properti = t.id_properti;

---

-- A3. Hierarki admin dan supervisor

SELECT
a.id_admin,
a.nama_admin,
a.lisensi,
s.nama_admin AS supervisor
FROM admin a
LEFT JOIN admin s
ON a.supervisor_id = s.id_admin
ORDER BY a.id_admin;

---

-- A4. Riwayat transaksi lengkap

SELECT
t.id_transaksi,
t.tanggal_transaksi,
t.tipe_transaksi,
pb.nama_lengkap,
ad.nama_admin,
p.nama_unit,
p.tipe_properti,
t.diskon
FROM transaksi t
JOIN pembeli pb
ON t.id_pembeli = pb.id_pembeli
LEFT JOIN admin ad
ON t.id_admin = ad.id_admin
JOIN transaksi_properti tp
ON t.id_transaksi = tp.id_transaksi
JOIN properti p
ON tp.id_properti = p.id_properti
ORDER BY t.tanggal_transaksi DESC;

---

-- A5. Detail transaksi BOOKING

SELECT
t.id_transaksi,
pb.nama_lengkap,
p.nama_unit,
db.tanggal_mulai,
db.tanggal_selesai,
(db.tanggal_selesai - db.tanggal_mulai) AS durasi_hari
FROM transaksi t
JOIN pembeli pb
ON t.id_pembeli = pb.id_pembeli
JOIN transaksi_properti tp
ON t.id_transaksi = tp.id_transaksi
JOIN properti p
ON tp.id_properti = p.id_properti
JOIN detail_booking db
ON t.id_transaksi = db.id_transaksi
WHERE t.tipe_transaksi = 'BOOKING';

---

-- A6. Detail transaksi JUAL_BELI

SELECT
t.id_transaksi,
pb.nama_lengkap,
p.nama_unit,
djb.harga_jual,
djb.biaya_notaris,
(djb.harga_jual
+ COALESCE(djb.biaya_notaris,0)
- t.diskon) AS total_bayar
FROM transaksi t
JOIN pembeli pb
ON t.id_pembeli = pb.id_pembeli
JOIN transaksi_properti tp
ON t.id_transaksi = tp.id_transaksi
JOIN properti p
ON tp.id_properti = p.id_properti
JOIN detail_jual_beli djb
ON t.id_transaksi = djb.id_transaksi
WHERE t.tipe_transaksi = 'JUAL_BELI';

---

-- A7. Statistik per admin

SELECT
a.id_admin,
a.nama_admin,
COUNT(DISTINCT p.id_properti) AS total_properti,
COUNT(DISTINCT t.id_transaksi) AS total_transaksi,
COALESCE(SUM(djb.harga_jual),0) AS total_penjualan
FROM admin a
LEFT JOIN properti p
ON a.id_admin = p.id_admin
LEFT JOIN transaksi t
ON a.id_admin = t.id_admin
LEFT JOIN detail_jual_beli djb
ON t.id_transaksi = djb.id_transaksi
GROUP BY a.id_admin, a.nama_admin
ORDER BY total_penjualan DESC;

---

-- A8. Properti yang ditransaksikan lebih dari sekali

SELECT
p.id_properti,
p.nama_unit,
COUNT(*) AS jumlah_transaksi
FROM properti p
JOIN transaksi_properti tp
ON p.id_properti = tp.id_properti
GROUP BY p.id_properti, p.nama_unit
HAVING COUNT(*) > 1;

-- ============================================================
-- B. INSERT
-- ============================================================

INSERT INTO admin
VALUES
('ADM006','Fajar Nugroho','LIS-2024-006',NULL,'ADM001');

INSERT INTO pembeli
VALUES
('P006','Gina Maharani','086789012345','[gina@gmail.com](mailto:gina@gmail.com)');

INSERT INTO properti
VALUES
('PR007',
'Rumah Hook Perumahan Indah',
'Posisi sudut, 2 akses jalan',
'TERSEDIA',
'RUMAH',
'ADM006');

INSERT INTO rumah
VALUES
('PR007',1,3);

INSERT INTO transaksi
VALUES
('TRX006',
CURRENT_DATE,
'Booking weekend',
0,
'BOOKING',
'P006',
'ADM006');

INSERT INTO transaksi_properti
VALUES
('TRX006','PR007');

INSERT INTO detail_booking
VALUES
('TRX006',
CURRENT_DATE + 7,
CURRENT_DATE + 14);

INSERT INTO bayar
VALUES
('PAY006',
'TRX006',
'Transfer Bank',
'bukti_trx006.jpg',
CURRENT_DATE);

-- ============================================================
-- C. UPDATE
-- ============================================================

UPDATE properti
SET status_ketersediaan = 'TERJUAL'
WHERE id_properti = 'PR007';

UPDATE pembeli
SET nomer_telfon = '089900001234'
WHERE id_pembeli = 'P006';

UPDATE transaksi
SET catatan_tambahan = 'Sudah lunas - konfirmasi via WA'
WHERE id_transaksi = 'TRX006';

-- ============================================================
-- D. DELETE
-- ============================================================

DELETE FROM transaksi
WHERE id_transaksi = 'TRX006';

DELETE FROM properti
WHERE id_properti = 'PR007';

DELETE FROM admin
WHERE id_admin = 'ADM006'
AND NOT EXISTS (
SELECT 1
FROM properti
WHERE id_admin = 'ADM006'
);

-- ============================================================
-- E. QUERY LANJUTAN
-- ============================================================

-- E1. Properti tersedia dengan detail subtype

SELECT
p.id_properti,
p.nama_unit,
p.tipe_properti,
a.nama_admin,
CASE
WHEN p.tipe_properti = 'RUMAH'
THEN r.jumlah_lantai || ' lantai, '
|| r.jumlah_kamar || ' kamar'

```
    WHEN p.tipe_properti = 'APARTEMEN'
        THEN 'Unit '
             || ap.nomor_unit
             || ' | '
             || ap.fasilitas

    WHEN p.tipe_properti = 'TANAH'
        THEN t.luas_m2
             || ' m2 - '
             || t.zona_peruntukan
END AS detail_properti
```

FROM properti p
JOIN admin a
ON p.id_admin = a.id_admin
LEFT JOIN rumah r
ON p.id_properti = r.id_properti
LEFT JOIN apartemen ap
ON p.id_properti = ap.id_properti
LEFT JOIN tanah t
ON p.id_properti = t.id_properti
WHERE p.status_ketersediaan = 'TERSEDIA';

---

-- E2. Rekap pembayaran

SELECT
b.id_bayar,
b.id_transaksi,
t.tipe_transaksi,
pb.nama_lengkap,
b.metode_bayar,
b.tanggal_konfirmasi
FROM bayar b
JOIN transaksi t
ON b.id_transaksi = t.id_transaksi
JOIN pembeli pb
ON t.id_pembeli = pb.id_pembeli
ORDER BY b.tanggal_konfirmasi DESC;

