-- ============================================================
-- DUMMY DATA: Sistem Booking dan Jual Beli Properti
-- Jalankan SETELAH 01_schema_postgresql.sql
-- ============================================================

-- Data Agen (recursive supervisor)
INSERT INTO agen VALUES ('AG001', 'Andi Wijaya',   'LIS-2024-001', 'foto_andi.jpg',  NULL);
INSERT INTO agen VALUES ('AG002', 'Beni Kurnia',   'LIS-2024-002', 'foto_beni.jpg',  'AG001');
INSERT INTO agen VALUES ('AG003', 'Citra Lestari', 'LIS-2024-003', NULL,             'AG001');
INSERT INTO agen VALUES ('AG004', 'Doni Saputra',  'LIS-2024-004', 'foto_doni.jpg',  'AG002');
INSERT INTO agen VALUES ('AG005', 'Eka Putri',     'LIS-2024-005', 'foto_eka.jpg',   'AG002');

-- Data Pembeli
INSERT INTO pembeli VALUES ('P001', 'Budi Santoso',   '081234567890', 'budi@gmail.com');
INSERT INTO pembeli VALUES ('P002', 'Sari Dewi',      '082345678901', 'sari@gmail.com');
INSERT INTO pembeli VALUES ('P003', 'Raka Pratama',   '083456789012', NULL);
INSERT INTO pembeli VALUES ('P004', 'Nia Rahayu',     '084567890123', 'nia@yahoo.com');
INSERT INTO pembeli VALUES ('P005', 'Hendra Gunawan', '085678901234', 'hendra@gmail.com');

-- Data Properti (Supertype)
INSERT INTO properti VALUES ('PR001', 'Apartemen Mewah 5A',       'Unit modern lantai 5, view kota',    'TERSEDIA', 'APARTEMEN', 'AG001');
INSERT INTO properti VALUES ('PR002', 'Rumah 3 Lantai Strategis', 'Lokasi pusat kota, dekat fasilitas', 'TERJUAL',  'RUMAH',     'AG002');
INSERT INTO properti VALUES ('PR003', 'Tanah Kavling Premium A',  'Tanah siap bangun, SHM',             'TERSEDIA', 'TANAH',     'AG001');
INSERT INTO properti VALUES ('PR004', 'Rumah Minimalis 2 Lantai', 'Desain modern minimalis',            'BOOKING',  'RUMAH',     'AG003');
INSERT INTO properti VALUES ('PR005', 'Apartemen Studio B3',      'Cocok untuk pasangan muda',          'TERSEDIA', 'APARTEMEN', 'AG004');
INSERT INTO properti VALUES ('PR006', 'Tanah Pinggir Jalan Utama','Cocok untuk ruko/komersial',         'TERJUAL',  'TANAH',     'AG005');

-- Data Subtype: Apartemen
INSERT INTO apartemen VALUES ('PR001', '5A', 'Kolam Renang, Gym, Parkir');
INSERT INTO apartemen VALUES ('PR005', 'B3', 'Parkir, Keamanan 24 Jam');

-- Data Subtype: Rumah
INSERT INTO rumah VALUES ('PR002', 3, 4);
INSERT INTO rumah VALUES ('PR004', 2, 3);

-- Data Subtype: Tanah
INSERT INTO tanah VALUES ('PR003', 500.00,  'Perumahan');
INSERT INTO tanah VALUES ('PR006', 300.00,  'Komersial');

-- Data Transaksi
INSERT INTO transaksi VALUES ('TRX001', '2024-01-15', NULL,               0,       'BOOKING',   'P001', 'AG001');
INSERT INTO transaksi VALUES ('TRX002', '2024-01-20', 'Negosiasi harga', 5000000, 'JUAL_BELI', 'P002', 'AG002');
INSERT INTO transaksi VALUES ('TRX003', '2024-02-05', NULL,               0,       'BOOKING',   'P003', 'AG003');
INSERT INTO transaksi VALUES ('TRX004', '2024-02-10', 'Bayar penuh',      0,       'JUAL_BELI', 'P004', 'AG005');
INSERT INTO transaksi VALUES ('TRX005', '2024-03-01', NULL,               0,       'BOOKING',   'P005', 'AG004');

-- Data Transaksi_Properti (M:N bridge)
INSERT INTO transaksi_properti VALUES ('TRX001', 'PR001');
INSERT INTO transaksi_properti VALUES ('TRX001', 'PR003');  -- 1 transaksi, 2 properti
INSERT INTO transaksi_properti VALUES ('TRX002', 'PR002');
INSERT INTO transaksi_properti VALUES ('TRX003', 'PR004');
INSERT INTO transaksi_properti VALUES ('TRX004', 'PR006');
INSERT INTO transaksi_properti VALUES ('TRX005', 'PR005');

-- Detail Booking (ARC)
INSERT INTO detail_booking VALUES ('TRX001', '2024-02-01', '2024-02-07');
INSERT INTO detail_booking VALUES ('TRX003', '2024-03-01', '2024-03-14');
INSERT INTO detail_booking VALUES ('TRX005', '2024-03-15', '2024-03-20');

-- Detail Jual Beli (ARC)
INSERT INTO detail_jual_beli VALUES ('TRX002', 500000000, 10000000);
INSERT INTO detail_jual_beli VALUES ('TRX004', 350000000, 7000000);

-- Data Bayar
INSERT INTO bayar VALUES ('PAY001', 'TRX001', 'Transfer Bank', 'bukti_trx001.jpg', '2024-01-16');
INSERT INTO bayar VALUES ('PAY002', 'TRX002', 'Transfer Bank', 'bukti_trx002.jpg', '2024-01-22');
INSERT INTO bayar VALUES ('PAY003', 'TRX003', 'QRIS',          'bukti_trx003.jpg', '2024-02-06');
INSERT INTO bayar VALUES ('PAY004', 'TRX004', 'Transfer Bank', 'bukti_trx004.jpg', '2024-02-11');
INSERT INTO bayar VALUES ('PAY005', 'TRX005', 'Virtual Account','bukti_trx005.jpg','2024-03-02');
