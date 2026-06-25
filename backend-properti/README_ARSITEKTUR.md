# 🏗️ Penjelasan Arsitektur Backend — Sistem Properti

## Struktur Folder

```
backend-properti/
├── config/
│   └── db.js              ← Koneksi Database
├── models/
│   ├── AgenModel.js        ← Model Agen
│   ├── PembeliModel.js     ← Model Pembeli
│   ├── PropertiModel.js    ← Model Properti (supertype/subtype)
│   └── TransaksiModel.js   ← Model Transaksi (ARC)
├── routes/
│   ├── agenRoutes.js        ← API endpoints Agen
│   ├── pembeliRoutes.js     ← API endpoints Pembeli
│   ├── propertiRoutes.js    ← API endpoints Properti
│   └── transaksiRoutes.js   ← API endpoints Transaksi
├── public/
│   └── index.html          ← Frontend (fetch ke API)
├── server.js               ← Server utama
└── package.json
```

---

## 1️⃣ Koneksi Database (`config/db.js`)

Pakai library **`pg`** (node-postgres) — bukan ORM, tapi *driver* resmi PostgreSQL untuk Node.js.

```javascript
const { Pool } = require('pg');
const pool = new Pool({
  user: 'postgres', host: 'localhost',
  database: 'properti_db', password: 'admin123', port: 5432,
});
```

**Kenapa pakai `Pool` bukan `Client` tunggal?**
`Pool` membuat beberapa koneksi sekaligus dan membagikannya ke setiap request — supaya kalau ada 10 orang akses bersamaan, server tidak harus buka-tutup koneksi satu-satu (lebih cepat dan stabil).

---

## 2️⃣ Model (`models/*.js`)

Ini **bukan ORM** (seperti Sequelize/Prisma) — ini disebut **"Plain SQL Model"** atau **Data Access Layer**. Setiap model = kumpulan fungsi yang membungkus query SQL untuk satu tabel/entitas.

**Kenapa tidak pakai ORM seperti Sequelize?**
Karena untuk tugas Basis Data, dosen menilai **pemahaman SQL & relasi**. Kalau pakai ORM, query SQL "disembunyikan" oleh ORM — kamu jadi tidak bisa jelaskan JOIN, CASE WHEN, atau recursive CTE secara langsung. Dengan model manual ini, kamu **menulis & memahami SQL aslinya**.

Contoh pola di `PropertiModel.js`:

```javascript
async getAll() {
  const result = await pool.query(`
    SELECT p.*, a.nama_agen,
      CASE p.tipe_properti
        WHEN 'RUMAH' THEN r.jumlah_lantai || ' lantai'
        ...
      END AS detail
    FROM properti p
    JOIN agen a ON p.id_agen = a.id_agen
    LEFT JOIN rumah r ON p.id_properti = r.id_properti
    ...
  `);
  return result.rows;   // hasil query jadi array of objects
}
```

**Pola penting: Database Transaction (BEGIN/COMMIT/ROLLBACK)**

Karena `properti` adalah supertype yang harus diisi bersamaan dengan subtype-nya (rumah/apartemen/tanah), kita pakai transaction supaya **kedua INSERT berhasil bersama, atau gagal bersama**:

```javascript
await client.query('BEGIN');
try {
  await client.query('INSERT INTO properti ...');
  await client.query('INSERT INTO rumah ...');
  await client.query('COMMIT');
} catch (err) {
  await client.query('ROLLBACK');  // batalkan semua jika ada error
}
```

Ini juga dipakai di `TransaksiModel.js` karena satu transaksi properti harus menyentuh 3-4 tabel sekaligus (transaksi, transaksi_properti, detail_booking/jual_beli, bayar) — mengimplementasikan pola **ARC relationship** dari schema kamu.

---

## 3️⃣ API yang Dibuat (`routes/*.js`)

Format API: **RESTful** — setiap resource (agen, pembeli, properti, transaksi) punya endpoint sendiri dengan HTTP method standar.

| Method | Endpoint | Fungsi |
|--------|----------|--------|
| GET    | `/api/agen` | Ambil semua agen |
| GET    | `/api/agen/hierarki` | Hierarki agen (recursive) |
| GET    | `/api/agen/:id` | Satu agen |
| POST   | `/api/agen` | Tambah agen |
| PUT    | `/api/agen/:id` | Update agen |
| DELETE | `/api/agen/:id` | Hapus agen |
| GET    | `/api/pembeli` | Semua pembeli |
| POST   | `/api/pembeli` | Tambah pembeli |
| DELETE | `/api/pembeli/:id` | Hapus pembeli |
| GET    | `/api/properti` | Semua properti + detail subtype |
| POST   | `/api/properti` | Tambah properti (otomatis ke subtype) |
| PATCH  | `/api/properti/:id/status` | Ubah status saja |
| DELETE | `/api/properti/:id` | Hapus properti |
| GET    | `/api/transaksi` | Semua transaksi |
| GET    | `/api/transaksi/booking` | Hanya tipe BOOKING |
| GET    | `/api/transaksi/jual-beli` | Hanya tipe JUAL_BELI |
| GET    | `/api/transaksi/stats` | Statistik dashboard |
| POST   | `/api/transaksi` | Buat transaksi (ARC: booking/jual beli) |
| DELETE | `/api/transaksi/:id` | Hapus transaksi |

**Contoh isi satu route** (`routes/agenRoutes.js`):

```javascript
router.get('/', async (req, res) => {
  try {
    const data = await AgenModel.getAll();   // panggil model
    res.json({ success: true, data });        // kirim response JSON
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});
```

Pola di setiap route: **Route → Model → Database → Response JSON**.

---

## 4️⃣ Cara Kerja CRUD (End-to-End)

Contoh: **Menambah Properti baru lewat UI.**

```
[1] User isi form di browser, klik "Simpan"
        ↓
[2] JavaScript frontend (public/index.html) membuat object payload
    dan kirim fetch():
    
    fetch('/api/properti', {
      method: 'POST',
      body: JSON.stringify({ id_properti: 'PR007', nama_unit: '...', tipe_properti: 'RUMAH', ... })
    })
        ↓
[3] Request masuk ke server.js → diteruskan ke propertiRoutes.js
        ↓
[4] Route POST /api/properti memanggil PropertiModel.create(req.body)
        ↓
[5] Model menjalankan SQL:
    BEGIN;
    INSERT INTO properti (...) VALUES (...);
    INSERT INTO rumah (...) VALUES (...);   -- karena tipe RUMAH
    COMMIT;
        ↓
[6] PostgreSQL menyimpan data secara permanen di tabel
        ↓
[7] Model return hasil insert ke Route
        ↓
[8] Route kirim response: { success: true, data: {...} }
        ↓
[9] Frontend terima response, tampilkan toast "✅ Berhasil",
    lalu fetch ulang data (renderProperti()) untuk update tabel di UI
```

**Pola yang sama berlaku untuk READ, UPDATE, DELETE** — hanya beda HTTP method dan query SQL di model.

---

## 5️⃣ Frontend (`public/index.html`)

Frontend murni **vanilla JavaScript** (tanpa framework React/Vue), dengan pola:

1. **Render function** per halaman (`renderProperti()`, `renderAgen()`, dst) — selalu `fetch()` data terbaru dari API, lalu generate HTML tabel
2. **CRUD function** (`addProperti()`, `deleteAgen()`, dst) — kirim request ke API, lalu panggil ulang render function
3. **Modal** untuk form input — popup yang baru terisi data (misal daftar agen untuk dropdown) saat dibuka
4. **Indikator koneksi** di sidebar — mengecek apakah backend+database hidup saat halaman dibuka

```javascript
async function api(path, options={}) {
  const res = await fetch(API + path, { headers: {...}, ...options });
  const json = await res.json();
  if (!json.success) throw new Error(json.message);
  return json.data;
}

async function renderProperti() {
  const data = await api('/properti');   // GET request
  // generate HTML tabel dari data...
}

async function addProperti() {
  await api('/properti', { method:'POST', body: JSON.stringify(payload) });  // POST request
  renderProperti();  // refresh tabel
}
```

Beda dengan versi sebelumnya (data di array JS), sekarang **setiap aksi benar-benar menyentuh PostgreSQL** dan akan tetap ada walau browser ditutup/refresh.

---

## 🚀 Cara Menjalankan

```bash
# 1. Masuk ke folder backend
cd backend-properti

# 2. Install dependencies
npm install

# 3. Edit config/db.js — sesuaikan password PostgreSQL kamu

# 4. Pastikan database properti_db sudah dibuat & schema sudah di-run di pgAdmin
#    (pakai file 01_schema_postgresql.sql + 02_dummy_data.sql dari tutorial sebelumnya)

# 5. Jalankan server
npm start

# 6. Buka browser
http://localhost:3000
```

Kalau berhasil, sidebar kiri di UI akan menunjukkan titik hijau **"Terhubung ke PostgreSQL"**.

---

## 📊 Diagram Arsitektur

```
┌─────────────┐      HTTP fetch()      ┌──────────────┐      SQL Query      ┌─────────────┐
│  FRONTEND   │  ───────────────────►  │   BACKEND    │  ─────────────────► │ POSTGRESQL  │
│ (index.html)│                        │ Express + pg │                     │ properti_db │
│             │  ◄───────────────────  │              │  ◄───────────────── │             │
└─────────────┘     JSON response      └──────────────┘    hasil query      └─────────────┘
   Browser              Routes               Models              11 Tabel
                    (agenRoutes.js,      (AgenModel.js,
                     propertiRoutes.js)   PropertiModel.js)
```
