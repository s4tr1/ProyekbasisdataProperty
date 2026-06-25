// ============================================================
// KONEKSI DATABASE
// Menggunakan library 'pg' (node-postgres) — tanpa ORM
// ============================================================
const { Pool } = require('pg');

// Pool = kumpulan koneksi yang di-reuse (lebih efisien dari 1 koneksi tunggal)
const pool = new Pool({
  user: process.env.DB_USER || 'postgres',
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'properti_db',
  password: process.env.DB_PASS || 'admin123',   // ganti sesuai password kamu
  port: process.env.DB_PORT || 5432,
});

// Tes koneksi saat server pertama jalan
pool.connect()
  .then(client => {
    console.log('✅ Berhasil terhubung ke PostgreSQL (properti_db)');
    client.release();
  })
  .catch(err => {
    console.error('❌ Gagal konek ke database:', err.message);
  });

module.exports = pool;
