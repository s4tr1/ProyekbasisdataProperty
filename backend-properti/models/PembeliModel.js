// ============================================================
// MODEL: PEMBELI
// ============================================================
const pool = require('../config/db');

const PembeliModel = {
  async getAll() {
    const result = await pool.query(`
      SELECT p.*, (SELECT COUNT(*) FROM transaksi t WHERE t.id_pembeli = p.id_pembeli) AS total_transaksi
      FROM pembeli p ORDER BY id_pembeli
    `);
    return result.rows;
  },

  async getById(id) {
    const result = await pool.query('SELECT * FROM pembeli WHERE id_pembeli = $1', [id]);
    return result.rows[0];
  },

  async create({ id_pembeli, nama_lengkap, nomer_telfon, alamat_email }) {
    const result = await pool.query(
      `INSERT INTO pembeli (id_pembeli, nama_lengkap, nomer_telfon, alamat_email)
       VALUES ($1, $2, $3, $4) RETURNING *`,
      [id_pembeli, nama_lengkap, nomer_telfon, alamat_email || null]
    );
    return result.rows[0];
  },

  async update(id, { nama_lengkap, nomer_telfon, alamat_email }) {
    const result = await pool.query(
      `UPDATE pembeli SET nama_lengkap = $1, nomer_telfon = $2, alamat_email = $3
       WHERE id_pembeli = $4 RETURNING *`,
      [nama_lengkap, nomer_telfon, alamat_email, id]
    );
    return result.rows[0];
  },

  async remove(id) {
    const cek = await pool.query('SELECT COUNT(*) FROM transaksi WHERE id_pembeli = $1', [id]);
    if (parseInt(cek.rows[0].count) > 0) {
      throw new Error('Pembeli masih memiliki transaksi, tidak bisa dihapus');
    }
    const result = await pool.query('DELETE FROM pembeli WHERE id_pembeli = $1 RETURNING *', [id]);
    return result.rows[0];
  }
};

module.exports = PembeliModel;
