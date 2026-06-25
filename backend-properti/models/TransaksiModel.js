// ============================================================
// MODEL: TRANSAKSI + DETAIL_BOOKING / DETAIL_JUAL_BELI (ARC)
// Sama seperti Properti, transaksi punya pola ARC:
// satu transaksi -> SALAH SATU dari dua detail tabel.
// ============================================================
const pool = require('../config/db');

const TransaksiModel = {

  async getAll() {
    const result = await pool.query(`
      SELECT
        t.id_transaksi, t.tanggal_transaksi, t.tipe_transaksi, t.diskon,
        t.catatan_tambahan,
        pb.nama_lengkap AS nama_pembeli,
        a.nama_agen,
        p.nama_unit AS properti, p.id_properti,
        b.metode_bayar
      FROM transaksi t
      JOIN pembeli pb            ON t.id_pembeli    = pb.id_pembeli
      LEFT JOIN agen a           ON t.id_agen       = a.id_agen
      JOIN transaksi_properti tp ON t.id_transaksi  = tp.id_transaksi
      JOIN properti p            ON tp.id_properti  = p.id_properti
      LEFT JOIN bayar b          ON t.id_transaksi  = b.id_transaksi
      ORDER BY t.tanggal_transaksi DESC
    `);
    return result.rows;
  },

  async getBooking() {
    const result = await pool.query(`
      SELECT t.id_transaksi, pb.nama_lengkap, p.nama_unit,
             db.tanggal_mulai, db.tanggal_selesai,
             (db.tanggal_selesai - db.tanggal_mulai) AS durasi_hari,
             bay.metode_bayar
      FROM transaksi t
      JOIN pembeli pb            ON t.id_pembeli   = pb.id_pembeli
      JOIN transaksi_properti tp ON t.id_transaksi = tp.id_transaksi
      JOIN properti p            ON tp.id_properti = p.id_properti
      JOIN detail_booking db     ON t.id_transaksi = db.id_transaksi
      LEFT JOIN bayar bay        ON t.id_transaksi = bay.id_transaksi
      WHERE t.tipe_transaksi = 'BOOKING'
      ORDER BY db.tanggal_mulai DESC
    `);
    return result.rows;
  },

  async getJualBeli() {
    const result = await pool.query(`
      SELECT t.id_transaksi, pb.nama_lengkap, p.nama_unit,
             djb.harga_jual, djb.biaya_notaris, t.diskon,
             (djb.harga_jual + COALESCE(djb.biaya_notaris,0) - t.diskon) AS total
      FROM transaksi t
      JOIN pembeli pb            ON t.id_pembeli   = pb.id_pembeli
      JOIN transaksi_properti tp ON t.id_transaksi = tp.id_transaksi
      JOIN properti p            ON tp.id_properti = p.id_properti
      JOIN detail_jual_beli djb  ON t.id_transaksi = djb.id_transaksi
      ORDER BY t.tanggal_transaksi DESC
    `);
    return result.rows;
  },

  // CREATE — pola sama dengan PropertiModel: pakai TRANSACTION
  // karena harus tulis ke 3-4 tabel sekaligus (transaksi, transaksi_properti, detail, bayar)
  async create(data) {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      // 1. Insert ke transaksi (entitas utama)
      await client.query(
        `INSERT INTO transaksi (id_transaksi, tanggal_transaksi, catatan_tambahan, diskon, tipe_transaksi, id_pembeli, id_agen)
         VALUES ($1, $2, $3, $4, $5, $6, $7)`,
        [data.id_transaksi, data.tanggal_transaksi, data.catatan_tambahan || null,
         data.diskon || 0, data.tipe_transaksi, data.id_pembeli, data.id_agen || null]
      );

      // 2. Insert ke bridge table (M:N transaksi <-> properti)
      await client.query(
        `INSERT INTO transaksi_properti (id_transaksi, id_properti) VALUES ($1, $2)`,
        [data.id_transaksi, data.id_properti]
      );

      // 3. ARC: insert ke detail_booking ATAU detail_jual_beli, tidak pernah keduanya
      if (data.tipe_transaksi === 'BOOKING') {
        await client.query(
          `INSERT INTO detail_booking (id_transaksi, tanggal_mulai, tanggal_selesai) VALUES ($1, $2, $3)`,
          [data.id_transaksi, data.tanggal_mulai, data.tanggal_selesai]
        );
        await client.query(
          `UPDATE properti SET status_ketersediaan = 'BOOKING' WHERE id_properti = $1`,
          [data.id_properti]
        );
      } else if (data.tipe_transaksi === 'JUAL_BELI') {
        await client.query(
          `INSERT INTO detail_jual_beli (id_transaksi, harga_jual, biaya_notaris) VALUES ($1, $2, $3)`,
          [data.id_transaksi, data.harga_jual, data.biaya_notaris || null]
        );
        await client.query(
          `UPDATE properti SET status_ketersediaan = 'TERJUAL' WHERE id_properti = $1`,
          [data.id_properti]
        );
      }

      // 4. Insert data pembayaran (opsional, kalau dikirim dari form)
      if (data.metode_bayar) {
        await client.query(
          `INSERT INTO bayar (id_bayar, id_transaksi, metode_bayar, bukti_transfer, tanggal_konfirmasi)
           VALUES ($1, $2, $3, $4, $5)`,
          [data.id_bayar, data.id_transaksi, data.metode_bayar,
           data.bukti_transfer || 'belum_upload.jpg', data.tanggal_transaksi]
        );
      }

      await client.query('COMMIT');
      return { id_transaksi: data.id_transaksi, ...data };

    } catch (err) {
      await client.query('ROLLBACK');
      throw err;
    } finally {
      client.release();
    }
  },

  // DELETE — hapus transaksi, semua child (detail_booking/jual_beli, bayar, transaksi_properti)
  // ikut terhapus otomatis karena ON DELETE CASCADE di DDL
  async remove(id) {
    const result = await pool.query(
      'DELETE FROM transaksi WHERE id_transaksi = $1 RETURNING *', [id]
    );
    return result.rows[0];
  },

  // Statistik untuk dashboard
  async getStats() {
    const result = await pool.query(`
      SELECT
        (SELECT COUNT(*) FROM properti) AS total_properti,
        (SELECT COUNT(*) FROM properti WHERE status_ketersediaan = 'TERSEDIA') AS tersedia,
        (SELECT COUNT(*) FROM properti WHERE status_ketersediaan = 'BOOKING') AS booking,
        (SELECT COUNT(*) FROM agen) AS total_agen,
        (SELECT COUNT(*) FROM pembeli) AS total_pembeli,
        (SELECT COUNT(*) FROM transaksi) AS total_transaksi
    `);
    return result.rows[0];
  }
};

module.exports = TransaksiModel;
