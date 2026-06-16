-- ============================================================
-- DDL: Sistem Booking dan Jual Beli Properti
-- Versi: PostgreSQL (dikonversi dari Oracle)
-- ============================================================

-- Drop tables (urutan sesuai dependency)
DROP TABLE IF EXISTS bayar               CASCADE;
DROP TABLE IF EXISTS detail_jual_beli    CASCADE;
DROP TABLE IF EXISTS detail_booking      CASCADE;
DROP TABLE IF EXISTS transaksi_properti  CASCADE;
DROP TABLE IF EXISTS transaksi           CASCADE;
DROP TABLE IF EXISTS tanah               CASCADE;
DROP TABLE IF EXISTS apartemen           CASCADE;
DROP TABLE IF EXISTS rumah               CASCADE;
DROP TABLE IF EXISTS properti            CASCADE;
DROP TABLE IF EXISTS pembeli             CASCADE;
DROP TABLE IF EXISTS agen                CASCADE;

-- ============================================================
-- 1. TABEL AGEN
--    RECURSIVE RELATIONSHIP: supervisor_id -> id_agen
-- ============================================================
CREATE TABLE agen (
    id_agen       VARCHAR(10)    NOT NULL,
    nama_agen     VARCHAR(100)   NOT NULL,
    lisensi       VARCHAR(50),
    foto_profil   VARCHAR(200),
    supervisor_id VARCHAR(10),
    CONSTRAINT pk_agen PRIMARY KEY (id_agen),
    CONSTRAINT fk_agen_supervisor
        FOREIGN KEY (supervisor_id) REFERENCES agen(id_agen)
);

COMMENT ON TABLE  agen               IS 'Entitas agen properti dengan hierarki rekursif supervisor';
COMMENT ON COLUMN agen.supervisor_id IS 'RECURSIVE RELATIONSHIP: id_agen dari supervisor (agen senior)';

-- ============================================================
-- 2. TABEL PEMBELI
-- ============================================================
CREATE TABLE pembeli (
    id_pembeli    VARCHAR(10)   NOT NULL,
    nama_lengkap  VARCHAR(100)  NOT NULL,
    nomer_telfon  VARCHAR(20)   NOT NULL,
    alamat_email  VARCHAR(100),
    CONSTRAINT pk_pembeli PRIMARY KEY (id_pembeli)
);

COMMENT ON TABLE pembeli IS 'Entitas pembeli/penyewa properti';

-- ============================================================
-- 3. TABEL PROPERTI (SUPERTYPE)
--    NON-TRANSFERABLE: id_agen tidak dapat diubah setelah ditetapkan
-- ============================================================
CREATE TABLE properti (
    id_properti         VARCHAR(10)   NOT NULL,
    nama_unit           VARCHAR(100)  NOT NULL,
    deskripsi           VARCHAR(500),
    status_ketersediaan VARCHAR(20)   NOT NULL,
    tipe_properti       VARCHAR(15)   NOT NULL,
    id_agen             VARCHAR(10)   NOT NULL,
    CONSTRAINT pk_properti PRIMARY KEY (id_properti),
    CONSTRAINT fk_properti_agen
        FOREIGN KEY (id_agen) REFERENCES agen(id_agen),
    CONSTRAINT chk_status_properti
        CHECK (status_ketersediaan IN ('TERSEDIA', 'TERJUAL', 'BOOKING')),
    CONSTRAINT chk_tipe_properti
        CHECK (tipe_properti IN ('RUMAH', 'APARTEMEN', 'TANAH'))
);

COMMENT ON TABLE  properti              IS 'SUPERTYPE entitas properti';
COMMENT ON COLUMN properti.id_agen      IS 'NON-TRANSFERABLE: agen tidak dapat diubah';
COMMENT ON COLUMN properti.tipe_properti IS 'Diskriminator supertype: RUMAH | APARTEMEN | TANAH';

-- ============================================================
-- 4. TABEL RUMAH (SUBTYPE)
-- ============================================================
CREATE TABLE rumah (
    id_properti   VARCHAR(10) NOT NULL,
    jumlah_lantai SMALLINT    NOT NULL,
    jumlah_kamar  SMALLINT    NOT NULL,
    CONSTRAINT pk_rumah PRIMARY KEY (id_properti),
    CONSTRAINT fk_rumah_properti
        FOREIGN KEY (id_properti) REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

COMMENT ON TABLE rumah IS 'SUBTYPE dari properti - atribut khusus rumah';

-- ============================================================
-- 5. TABEL APARTEMEN (SUBTYPE)
-- ============================================================
CREATE TABLE apartemen (
    id_properti  VARCHAR(10)  NOT NULL,
    nomor_unit   VARCHAR(10)  NOT NULL,
    fasilitas    VARCHAR(200),
    CONSTRAINT pk_apartemen PRIMARY KEY (id_properti),
    CONSTRAINT fk_apartemen_properti
        FOREIGN KEY (id_properti) REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

COMMENT ON TABLE apartemen IS 'SUBTYPE dari properti - atribut khusus apartemen';

-- ============================================================
-- 6. TABEL TANAH (SUBTYPE)
-- ============================================================
CREATE TABLE tanah (
    id_properti     VARCHAR(10)   NOT NULL,
    luas_m2         NUMERIC(10,2) NOT NULL,
    zona_peruntukan VARCHAR(50)   NOT NULL,
    CONSTRAINT pk_tanah PRIMARY KEY (id_properti),
    CONSTRAINT fk_tanah_properti
        FOREIGN KEY (id_properti) REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

COMMENT ON TABLE tanah IS 'SUBTYPE dari properti - atribut khusus tanah';

-- ============================================================
-- 7. TABEL TRANSAKSI
-- ============================================================
CREATE TABLE transaksi (
    id_transaksi      VARCHAR(10)   NOT NULL,
    tanggal_transaksi DATE          NOT NULL,
    catatan_tambahan  VARCHAR(500),
    diskon            NUMERIC(12,2) DEFAULT 0,
    tipe_transaksi    VARCHAR(10)   NOT NULL,
    id_pembeli        VARCHAR(10)   NOT NULL,
    id_agen           VARCHAR(10),
    CONSTRAINT pk_transaksi PRIMARY KEY (id_transaksi),
    CONSTRAINT fk_transaksi_pembeli
        FOREIGN KEY (id_pembeli) REFERENCES pembeli(id_pembeli),
    CONSTRAINT fk_transaksi_agen
        FOREIGN KEY (id_agen) REFERENCES agen(id_agen),
    CONSTRAINT chk_tipe_transaksi
        CHECK (tipe_transaksi IN ('BOOKING', 'JUAL_BELI'))
);

COMMENT ON TABLE  transaksi                IS 'Entitas transaksi';
COMMENT ON COLUMN transaksi.tipe_transaksi IS 'Diskriminator ARC: BOOKING | JUAL_BELI';

-- ============================================================
-- 8. TABEL TRANSAKSI_PROPERTI (M:N bridge)
-- ============================================================
CREATE TABLE transaksi_properti (
    id_transaksi VARCHAR(10) NOT NULL,
    id_properti  VARCHAR(10) NOT NULL,
    CONSTRAINT pk_transaksi_properti PRIMARY KEY (id_transaksi, id_properti),
    CONSTRAINT fk_txprop_transaksi
        FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE,
    CONSTRAINT fk_txprop_properti
        FOREIGN KEY (id_properti) REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

COMMENT ON TABLE transaksi_properti IS 'Tabel interseksi M:N transaksi <-> properti';

-- ============================================================
-- 9. TABEL DETAIL_BOOKING (ARC)
-- ============================================================
CREATE TABLE detail_booking (
    id_transaksi    VARCHAR(10) NOT NULL,
    tanggal_mulai   DATE        NOT NULL,
    tanggal_selesai DATE        NOT NULL,
    CONSTRAINT pk_detail_booking PRIMARY KEY (id_transaksi),
    CONSTRAINT fk_detail_booking_trx
        FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE,
    CONSTRAINT chk_booking_dates
        CHECK (tanggal_selesai > tanggal_mulai)
);

COMMENT ON TABLE detail_booking IS 'ARC: detail khusus BOOKING';

-- ============================================================
-- 10. TABEL DETAIL_JUAL_BELI (ARC)
-- ============================================================
CREATE TABLE detail_jual_beli (
    id_transaksi  VARCHAR(10)   NOT NULL,
    harga_jual    NUMERIC(15,2) NOT NULL,
    biaya_notaris NUMERIC(12,2),
    CONSTRAINT pk_detail_jual_beli PRIMARY KEY (id_transaksi),
    CONSTRAINT fk_detail_jual_beli_trx
        FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE,
    CONSTRAINT chk_harga_jual
        CHECK (harga_jual > 0)
);

COMMENT ON TABLE detail_jual_beli IS 'ARC: detail khusus JUAL_BELI';

-- ============================================================
-- 11. TABEL BAYAR
-- ============================================================
CREATE TABLE bayar (
    id_bayar           VARCHAR(10)   NOT NULL,
    id_transaksi       VARCHAR(10)   NOT NULL,
    metode_bayar       VARCHAR(50)   NOT NULL,
    bukti_transfer     VARCHAR(200)  NOT NULL,
    tanggal_konfirmasi DATE          NOT NULL,
    CONSTRAINT pk_bayar PRIMARY KEY (id_bayar, id_transaksi),
    CONSTRAINT fk_bayar_transaksi
        FOREIGN KEY (id_transaksi) REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE
);

COMMENT ON TABLE bayar IS 'Data pembayaran - identifying dari transaksi';
