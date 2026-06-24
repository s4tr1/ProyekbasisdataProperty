-- ============================================================
-- DDL: Sistem Booking dan Jual Beli Properti
-- Versi: PostgreSQL (dikonversi dari Oracle)
-- ============================================================

DROP TABLE IF EXISTS bayar CASCADE;
DROP TABLE IF EXISTS detail_jual_beli CASCADE;
DROP TABLE IF EXISTS detail_booking CASCADE;
DROP TABLE IF EXISTS transaksi_properti CASCADE;
DROP TABLE IF EXISTS transaksi CASCADE;
DROP TABLE IF EXISTS tanah CASCADE;
DROP TABLE IF EXISTS apartemen CASCADE;
DROP TABLE IF EXISTS rumah CASCADE;
DROP TABLE IF EXISTS properti CASCADE;
DROP TABLE IF EXISTS pembeli CASCADE;
DROP TABLE IF EXISTS admin CASCADE;

-- ============================================================
-- ADMIN
-- ============================================================

CREATE TABLE admin (
    id_admin VARCHAR(10) NOT NULL,
    nama_admin VARCHAR(100) NOT NULL,
    lisensi VARCHAR(50),
    foto_profil VARCHAR(200),
    supervisor_id VARCHAR(10),

    CONSTRAINT pk_admin PRIMARY KEY (id_admin),

    CONSTRAINT fk_admin_supervisor
        FOREIGN KEY (supervisor_id)
        REFERENCES admin(id_admin)
);

-- ============================================================
-- PEMBELI
-- ============================================================

CREATE TABLE pembeli (
    id_pembeli VARCHAR(10) NOT NULL,
    nama_lengkap VARCHAR(100) NOT NULL,
    nomer_telfon VARCHAR(20) NOT NULL,
    alamat_email VARCHAR(100),

    CONSTRAINT pk_pembeli PRIMARY KEY (id_pembeli)
);

-- ============================================================
-- PROPERTI
-- ============================================================

CREATE TABLE properti (
    id_properti VARCHAR(10) NOT NULL,
    nama_unit VARCHAR(100) NOT NULL,
    deskripsi VARCHAR(500),
    status_ketersediaan VARCHAR(20) NOT NULL,
    tipe_properti VARCHAR(15) NOT NULL,
    id_admin VARCHAR(10) NOT NULL,

    CONSTRAINT pk_properti PRIMARY KEY (id_properti),

    CONSTRAINT fk_properti_admin
        FOREIGN KEY (id_admin)
        REFERENCES admin(id_admin),

    CONSTRAINT chk_status_properti
        CHECK (status_ketersediaan IN ('TERSEDIA','TERJUAL','BOOKING')),

    CONSTRAINT chk_tipe_properti
        CHECK (tipe_properti IN ('RUMAH','APARTEMEN','TANAH'))
);

-- ============================================================
-- SUBTYPE RUMAH
-- ============================================================

CREATE TABLE rumah (
    id_properti VARCHAR(10) NOT NULL,
    jumlah_lantai SMALLINT NOT NULL,
    jumlah_kamar SMALLINT NOT NULL,

    CONSTRAINT pk_rumah PRIMARY KEY (id_properti),

    CONSTRAINT fk_rumah_properti
        FOREIGN KEY (id_properti)
        REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

-- ============================================================
-- SUBTYPE APARTEMEN
-- ============================================================

CREATE TABLE apartemen (
    id_properti VARCHAR(10) NOT NULL,
    nomor_unit VARCHAR(10) NOT NULL,
    fasilitas VARCHAR(200),

    CONSTRAINT pk_apartemen PRIMARY KEY (id_properti),

    CONSTRAINT fk_apartemen_properti
        FOREIGN KEY (id_properti)
        REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

-- ============================================================
-- SUBTYPE TANAH
-- ============================================================

CREATE TABLE tanah (
    id_properti VARCHAR(10) NOT NULL,
    luas_m2 NUMERIC(10,2) NOT NULL,
    zona_peruntukan VARCHAR(50) NOT NULL,

    CONSTRAINT pk_tanah PRIMARY KEY (id_properti),

    CONSTRAINT fk_tanah_properti
        FOREIGN KEY (id_properti)
        REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

-- ============================================================
-- TRANSAKSI
-- ============================================================

CREATE TABLE transaksi (
    id_transaksi VARCHAR(10) NOT NULL,
    tanggal_transaksi DATE NOT NULL,
    catatan_tambahan VARCHAR(500),
    diskon NUMERIC(12,2) DEFAULT 0,
    tipe_transaksi VARCHAR(10) NOT NULL,
    id_pembeli VARCHAR(10) NOT NULL,
    id_admin VARCHAR(10),

    CONSTRAINT pk_transaksi PRIMARY KEY (id_transaksi),

    CONSTRAINT fk_transaksi_pembeli
        FOREIGN KEY (id_pembeli)
        REFERENCES pembeli(id_pembeli),

    CONSTRAINT fk_transaksi_admin
        FOREIGN KEY (id_admin)
        REFERENCES admin(id_admin),

    CONSTRAINT chk_tipe_transaksi
        CHECK (tipe_transaksi IN ('BOOKING','JUAL_BELI'))
);

-- ============================================================
-- TRANSAKSI_PROPERTI
-- ============================================================

CREATE TABLE transaksi_properti (
    id_transaksi VARCHAR(10) NOT NULL,
    id_properti VARCHAR(10) NOT NULL,

    CONSTRAINT pk_transaksi_properti
        PRIMARY KEY (id_transaksi,id_properti),

    CONSTRAINT fk_tp_transaksi
        FOREIGN KEY (id_transaksi)
        REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE,

    CONSTRAINT fk_tp_properti
        FOREIGN KEY (id_properti)
        REFERENCES properti(id_properti)
        ON DELETE CASCADE
);

-- ============================================================
-- DETAIL BOOKING
-- ============================================================

CREATE TABLE detail_booking (
    id_transaksi VARCHAR(10) NOT NULL,
    tanggal_mulai DATE NOT NULL,
    tanggal_selesai DATE NOT NULL,

    CONSTRAINT pk_detail_booking PRIMARY KEY (id_transaksi),

    CONSTRAINT fk_detail_booking
        FOREIGN KEY (id_transaksi)
        REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE
);

-- ============================================================
-- DETAIL JUAL BELI
-- ============================================================

CREATE TABLE detail_jual_beli (
    id_transaksi VARCHAR(10) NOT NULL,
    harga_jual NUMERIC(15,2) NOT NULL,
    biaya_notaris NUMERIC(12,2),

    CONSTRAINT pk_detail_jual_beli PRIMARY KEY (id_transaksi),

    CONSTRAINT fk_detail_jual_beli
        FOREIGN KEY (id_transaksi)
        REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE
);

-- ============================================================
-- BAYAR
-- ============================================================

CREATE TABLE bayar (
    id_bayar VARCHAR(10) NOT NULL,
    id_transaksi VARCHAR(10) NOT NULL,
    metode_bayar VARCHAR(50) NOT NULL,
    bukti_transfer VARCHAR(200) NOT NULL,
    tanggal_konfirmasi DATE NOT NULL,

    CONSTRAINT pk_bayar
        PRIMARY KEY (id_bayar,id_transaksi),

    CONSTRAINT fk_bayar_transaksi
        FOREIGN KEY (id_transaksi)
        REFERENCES transaksi(id_transaksi)
        ON DELETE CASCADE
);
