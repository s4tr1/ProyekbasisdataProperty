// ============================================================
// SERVER UTAMA
// Menyatukan semua routes + serve file frontend (public/)
// ============================================================
const express = require('express');
const cors = require('cors');
const path = require('path');

const agenRoutes      = require('./routes/agenRoutes');
const pembeliRoutes   = require('./routes/pembeliRoutes');
const propertiRoutes  = require('./routes/propertiRoutes');
const transaksiRoutes = require('./routes/transaksiRoutes');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());                          // izinkan request dari domain lain
app.use(express.json());                  // parse body JSON otomatis
app.use(express.static(path.join(__dirname, 'public')));  // serve frontend

// Daftarkan semua API routes
app.use('/api/agen',      agenRoutes);
app.use('/api/pembeli',   pembeliRoutes);
app.use('/api/properti',  propertiRoutes);
app.use('/api/transaksi', transaksiRoutes);

// Fallback ke index.html untuk semua route non-API (SPA-style)
app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

app.listen(PORT, () => {
  console.log(`🚀 Server jalan di http://localhost:${PORT}`);
});
