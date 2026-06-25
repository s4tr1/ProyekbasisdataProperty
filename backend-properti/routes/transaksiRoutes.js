// ============================================================
// API ROUTES: /api/transaksi
// ============================================================
const express = require('express');
const router = express.Router();
const TransaksiModel = require('../models/TransaksiModel');

router.get('/', async (req, res) => {
  try {
    const data = await TransaksiModel.getAll();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.get('/booking', async (req, res) => {
  try {
    const data = await TransaksiModel.getBooking();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.get('/jual-beli', async (req, res) => {
  try {
    const data = await TransaksiModel.getJualBeli();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.get('/stats', async (req, res) => {
  try {
    const data = await TransaksiModel.getStats();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST — body harus punya tipe_transaksi: "BOOKING" | "JUAL_BELI"
// dan field detail sesuai tipenya (tanggal_mulai/selesai ATAU harga_jual)
router.post('/', async (req, res) => {
  try {
    const data = await TransaksiModel.create(req.body);
    res.status(201).json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const data = await TransaksiModel.remove(req.params.id);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

module.exports = router;
