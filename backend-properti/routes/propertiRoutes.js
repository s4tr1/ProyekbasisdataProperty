// ============================================================
// API ROUTES: /api/properti
// ============================================================
const express = require('express');
const router = express.Router();
const PropertiModel = require('../models/PropertiModel');

router.get('/', async (req, res) => {
  try {
    const data = await PropertiModel.getAll();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const data = await PropertiModel.getById(req.params.id);
    if (!data) return res.status(404).json({ success: false, message: 'Properti tidak ditemukan' });
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST — body harus menyertakan field subtype sesuai tipe_properti
// Contoh body untuk RUMAH:
// { id_properti, nama_unit, deskripsi, status_ketersediaan, tipe_properti: "RUMAH",
//   id_agen, jumlah_lantai, jumlah_kamar }
router.post('/', async (req, res) => {
  try {
    const data = await PropertiModel.create(req.body);
    res.status(201).json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

// PATCH untuk ubah status saja (TERSEDIA/BOOKING/TERJUAL)
router.patch('/:id/status', async (req, res) => {
  try {
    const data = await PropertiModel.updateStatus(req.params.id, req.body.status_ketersediaan);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const data = await PropertiModel.remove(req.params.id);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

module.exports = router;
