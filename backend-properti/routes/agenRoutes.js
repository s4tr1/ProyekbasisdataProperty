// ============================================================
// API ROUTES: /api/agen
// ============================================================
const express = require('express');
const router = express.Router();
const AgenModel = require('../models/AgenModel');

// GET /api/agen — semua agen
router.get('/', async (req, res) => {
  try {
    const data = await AgenModel.getAll();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/agen/hierarki — khusus hierarki recursive
router.get('/hierarki', async (req, res) => {
  try {
    const data = await AgenModel.getHierarki();
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/agen/:id — satu agen
router.get('/:id', async (req, res) => {
  try {
    const data = await AgenModel.getById(req.params.id);
    if (!data) return res.status(404).json({ success: false, message: 'Agen tidak ditemukan' });
    res.json({ success: true, data });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST /api/agen — tambah agen baru
router.post('/', async (req, res) => {
  try {
    const data = await AgenModel.create(req.body);
    res.status(201).json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

// PUT /api/agen/:id — update agen
router.put('/:id', async (req, res) => {
  try {
    const data = await AgenModel.update(req.params.id, req.body);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

// DELETE /api/agen/:id — hapus agen
router.delete('/:id', async (req, res) => {
  try {
    const data = await AgenModel.remove(req.params.id);
    res.json({ success: true, data });
  } catch (err) {
    res.status(400).json({ success: false, message: err.message });
  }
});

module.exports = router;
