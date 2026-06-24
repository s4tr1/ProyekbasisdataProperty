-- ============================================================
-- DUMMY DATA: Sistem Booking dan Jual Beli Properti
-- Jalankan SETELAH 01_schema_postgresql.sql
-- ============================================================

INSERT INTO admin VALUES
('ADM001','Andi Wijaya','LIS-2024-001','foto_andi.jpg',NULL),
('ADM002','Beni Kurnia','LIS-2024-002','foto_beni.jpg','ADM001'),
('ADM003','Citra Lestari','LIS-2024-003',NULL,'ADM001'),
('ADM004','Doni Saputra','LIS-2024-004','foto_doni.jpg','ADM002'),
('ADM005','Eka Putri','LIS-2024-005','foto_eka.jpg','ADM002');

INSERT INTO pembeli VALUES
('P001','Budi Santoso','081234567890','budi@gmail.com'),
('P002','Sari Dewi','082345678901','sari@gmail.com'),
('P003','Raka Pratama','083456789012',NULL),
('P004','Nia Rahayu','084567890123','nia@yahoo.com'),
('P005','Hendra Gunawan','085678901234','hendra@gmail.com');

INSERT INTO properti VALUES
('PR001','Apartemen Mewah 5A','Unit modern lantai 5, view kota','TERSEDIA','APARTEMEN','ADM001'),
('PR002','Rumah 3 Lantai Strategis','Lokasi pusat kota, dekat fasilitas','TERJUAL','RUMAH','ADM002'),
('PR003','Tanah Kavling Premium A','Tanah siap bangun, SHM','TERSEDIA','TANAH','ADM001'),
('PR004','Rumah Minimalis 2 Lantai','Desain modern minimalis','BOOKING','RUMAH','ADM003'),
('PR005','Apartemen Studio B3','Cocok untuk pasangan muda','TERSEDIA','APARTEMEN','ADM004'),
('PR006','Tanah Pinggir Jalan Utama','Cocok untuk ruko/komersial','TERJUAL','TANAH','ADM005');

INSERT INTO apartemen VALUES
('PR001','5A','Kolam Renang, Gym, Parkir'),
('PR005','B3','Parkir, Keamanan 24 Jam');

INSERT INTO rumah VALUES
('PR002',3,4),
('PR004',2,3);

INSERT INTO tanah VALUES
('PR003',500.00,'Perumahan'),
('PR006',300.00,'Komersial');

INSERT INTO transaksi VALUES
('TRX001','2024-01-15',NULL,0,'BOOKING','P001','ADM001'),
('TRX002','2024-01-20','Negosiasi harga',5000000,'JUAL_BELI','P002','ADM002'),
('TRX003','2024-02-05',NULL,0,'BOOKING','P003','ADM003'),
('TRX004','2024-02-10','Bayar penuh',0,'JUAL_BELI','P004','ADM005'),
('TRX005','2024-03-01',NULL,0,'BOOKING','P005','ADM004');

INSERT INTO transaksi_properti VALUES
('TRX001','PR001'),
('TRX001','PR003'),
('TRX002','PR002'),
('TRX003','PR004'),
('TRX004','PR006'),
('TRX005','PR005');

INSERT INTO detail_booking VALUES
('TRX001','2024-02-01','2024-02-07'),
('TRX003','2024-03-01','2024-03-14'),
('TRX005','2024-03-15','2024-03-20');

INSERT INTO detail_jual_beli VALUES
('TRX002',500000000,10000000),
('TRX004',350000000,7000000);

INSERT INTO bayar VALUES
('PAY001','TRX001','Transfer Bank','bukti_trx001.jpg','2024-01-16'),
('PAY002','TRX002','Transfer Bank','bukti_trx002.jpg','2024-01-22'),
('PAY003','TRX003','QRIS','bukti_trx003.jpg','2024-02-06'),
('PAY004','TRX004','Transfer Bank','bukti_trx004.jpg','2024-02-11'),
('PAY005','TRX005','Virtual Account','bukti_trx005.jpg','2024-03-02');

COMMIT;
