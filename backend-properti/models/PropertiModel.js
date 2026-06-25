// ============================================================
// MODEL: PROPERTI (Supertype) + RUMAH/APARTEMEN/TANAH (Subtype)
// Bagian paling kompleks: setiap create/update properti harus
// menyentuh DUA tabel (properti + subtype-nya) dalam SATU transaksi.
// ============================================================
const pool = require('../config/db');

const PropertiModel = {

  // READ semua — pakai LEFT JOIN ke 3 subtype + CASE WHEN untuk gabungkan detail
  async getAll() {
    const result = await pool.query(`
      SELECT
        p.id_properti, p.nama_unit, p.deskripsi, p.status_ketersediaan,
        p.tipe_properti, p.id_agen, a.nama_agen,
        CASE p.tipe_properti
          WHEN 'RUMAH'     THEN r.jumlah_lantai || ' lantai, ' || r.jumlah_kamar || ' kamar'
          WHEN 'APARTEMEN' THEN 'Unit ' || ap.nomor_unit || ' — ' || COALESCE(ap.fasilitas, '-')
          WHEN 'TANAH'     THEN t.luas_m2 || ' m² (' || t.zona_peruntukan || ')'
        END AS detail
      FROM properti p
      JOIN agen a            ON p.id_agen     = a.id_agen
      LEFT JOIN rumah r      ON p.id_properti = r.id_properti
      LEFT JOIN apartemen ap ON p.id_properti = ap.id_properti
      LEFT JOIN tanah t      ON p.id_properti = t.id_properti
      ORDER BY p.id_properti
    `);
    return result.rows;
  },

  async getById(id) {
    const result = await pool.query('SELECT * FROM properti WHERE id_properti = $1', [id]);
    return result.rows[0];
  },

  // CREATE — INSERT ke properti (supertype) lalu ke subtype yang sesuai
  // Pakai TRANSACTION (BEGIN/COMMIT) supaya kalau salah satu gagal, semua dibatalkan
  async create(data) {
    const client = await pool.connect();
    try {
      await client.query('BEGIN');

      // 1. Insert ke supertype
      await client.query(
        `INSERT INTO properti (id_properti, nama_unit, deskripsi, status_ketersediaan, tipe_properti, id_agen)
         VALUES ($1, $2, $3, $4, $5, $6)`,
        [data.id_properti, data.nama_unit, data.deskripsi || null,
         data.status_ketersediaan, data.tipe_properti, data.id_agen]
      );

      // 2. Insert ke subtype sesuai tipe_properti (diskriminator)
      if (data.tipe_properti === 'RUMAH') {
        await client.query(
          `INSERT INTO rumah (id_properti, jumlah_lantai, jumlah_kamar) VALUES ($1, $2, $3)`,
          [data.id_properti, data.jumlah_lantai, data.jumlah_kamar]
        );
      } else if (data.tipe_properti === 'APARTEMEN') {
        await client.query(
          `INSERT INTO apartemen (id_properti, nomor_unit, fasilitas) VALUES ($1, $2, $3)`,
          [data.id_properti, data.nomor_unit, data.fasilitas || null]
        );
      } else if (data.tipe_properti === 'TANAH') {
        await client.query(
          `INSERT INTO tanah (id_properti, luas_m2, zona_peruntukan) VALUES ($1, $2, $3)`,
          [data.id_properti, data.luas_m2, data.zona_peruntukan]
        );
      }

      await client.query('COMMIT');
      return { id_properti: data.id_properti, ...data };

    } catch (err) {
      await client.query('ROLLBACK');   // batalkan semua jika ada error
      throw err;
    } finally {
      client.release();
    }
  },

  // UPDATE status saja (paling umum dipakai: TERSEDIA -> BOOKING -> TERJUAL)
  async updateStatus(id, status_ketersediaan) {
    const result = await pool.query(
      `UPDATE properti SET status_ketersediaan = $1 WHERE id_properti = $2 RETURNING *`,
      [status_ketersediaan, id]
    );
    return result.rows[0];
  },

  // DELETE — cukup hapus di properti, subtype ikut terhapus otomatis (ON DELETE CASCADE)
  async remove(id) {
    const result = await pool.query(
      'DELETE FROM properti WHERE id_properti = $1 RETURNING *', [id]
    );
    return result.rows[0];
  }
};

module.exports = PropertiModel;
