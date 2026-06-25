// ============================================================
// MODEL: AGEN
// Setiap fungsi di sini = satu operasi ke tabel 'agen'
// Ini "model" dalam arti: lapisan yang tahu cara bicara ke tabel,
// supaya routes/controller tidak perlu nulis SQL langsung.
// ============================================================
const pool = require('../config/db');

const AgenModel = {

  // READ — semua agen + nama supervisor (JOIN ke tabel sendiri / recursive)
  async getAll() {
    const result = await pool.query(`
      SELECT a.id_agen, a.nama_agen, a.lisensi, a.foto_profil,
             a.supervisor_id, s.nama_agen AS nama_supervisor,
             (SELECT COUNT(*) FROM properti p WHERE p.id_agen = a.id_agen) AS total_properti
      FROM agen a
      LEFT JOIN agen s ON a.supervisor_id = s.id_agen
      ORDER BY a.id_agen
    `);
    return result.rows;
  },

  // READ — satu agen by id
  async getById(id) {
    const result = await pool.query(
      'SELECT * FROM agen WHERE id_agen = $1',
      [id]
    );
    return result.rows[0];
  },

  // CREATE
  async create({ id_agen, nama_agen, lisensi, foto_profil, supervisor_id }) {
    const result = await pool.query(
      `INSERT INTO agen (id_agen, nama_agen, lisensi, foto_profil, supervisor_id)
       VALUES ($1, $2, $3, $4, $5) RETURNING *`,
      [id_agen, nama_agen, lisensi || null, foto_profil || null, supervisor_id || null]
    );
    return result.rows[0];
  },

  // UPDATE
  async update(id, { nama_agen, lisensi, foto_profil, supervisor_id }) {
    const result = await pool.query(
      `UPDATE agen
       SET nama_agen = $1, lisensi = $2, foto_profil = $3, supervisor_id = $4
       WHERE id_agen = $5 RETURNING *`,
      [nama_agen, lisensi, foto_profil, supervisor_id, id]
    );
    return result.rows[0];
  },

  // DELETE
  async remove(id) {
    // Cek dulu apakah masih punya properti (proteksi manual di level model)
    const cek = await pool.query(
      'SELECT COUNT(*) FROM properti WHERE id_agen = $1', [id]
    );
    if (parseInt(cek.rows[0].count) > 0) {
      throw new Error('Agen masih menangani properti, tidak bisa dihapus');
    }
    const result = await pool.query(
      'DELETE FROM agen WHERE id_agen = $1 RETURNING *', [id]
    );
    return result.rows[0];
  },

  // Query khusus: hierarki agen (recursive CTE)
  async getHierarki() {
    const result = await pool.query(`
      WITH RECURSIVE hierarki AS (
        SELECT id_agen, nama_agen, supervisor_id, 0 AS level
        FROM agen WHERE supervisor_id IS NULL
        UNION ALL
        SELECT a.id_agen, a.nama_agen, a.supervisor_id, h.level + 1
        FROM agen a
        JOIN hierarki h ON a.supervisor_id = h.id_agen
      )
      SELECT id_agen, nama_agen, level FROM hierarki ORDER BY level, id_agen
    `);
    return result.rows;
  }
};

module.exports = AgenModel;
