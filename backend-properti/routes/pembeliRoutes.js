// ============================================================
// API ROUTES: /api/pembeli
// ============================================================
const express = require('express');
const router = express.Router();
const PembeliModel = require('../models/PembeliModel');

router.get('/', async (req, res) => {
  try {
    const data = await PembeliModel.getAll();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const data = await PembeliModel.getById(req.params.id);
    if (!data) return res.status(404).json({ success: false, message: 'Pembeli tidak ditemukan' });
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

router.post('/', async (req, res) => {
  try {
    const data = await PembeliModel.create(req.body);
    res.status(201).json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

router.put('/:id', async (req, res) => {
  try {
    const data = await PembeliModel.update(req.params.id, req.body);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    const data = await PembeliModel.remove(req.params.id);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

module.exports = router;
