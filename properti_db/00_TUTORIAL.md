# 📚 Tutorial Lengkap: Sistem Booking & Jual Beli Properti
### Basis Data I — Universitas Muhammadiyah Malang
**Stack:** PostgreSQL + HTML/CSS/JS | **Timeline:** 3–23 Juni 2026

---

## 📁 Struktur File Proyek

```
properti-db/
├── sql/
│   ├── 01_schema_postgresql.sql   ← DDL (buat tabel)
│   ├── 02_dummy_data.sql          ← Data awal
│   └── 03_queries_crud.sql        ← Query CRUD & JOIN
├── ui/
│   └── 04_ui_properti.html        ← Antarmuka web
└── README.md
```

---

## BAGIAN 1 — Setup PostgreSQL

### 1.1 Install PostgreSQL (Windows)

1. Download installer di **postgresql.org/download/windows**
2. Jalankan installer, pilih komponen:
   - ✅ PostgreSQL Server
   - ✅ pgAdmin 4
   - ✅ Command Line Tools
3. Set password untuk user `postgres` (catat baik-baik!)
4. Port default: **5432**

### 1.2 Install PostgreSQL (Ubuntu/WSL)

```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
sudo -u postgres psql    # masuk ke psql
```

### 1.3 Buat Database

```sql
-- Di dalam psql atau pgAdmin Query Tool:
CREATE DATABASE properti_db
    ENCODING    'UTF8'
    LC_COLLATE  'id_ID.UTF-8'
    LC_CTYPE    'id_ID.UTF-8';

-- Sambungkan ke database baru
\c properti_db    -- di psql
-- atau klik database properti_db di pgAdmin
```

### 1.4 Jalankan Script SQL

**Via pgAdmin:**
1. Buka pgAdmin → klik kanan `properti_db` → **Query Tool**
2. Buka file `01_schema_postgresql.sql` → klik ▶ Execute
3. Lanjutkan dengan `02_dummy_data.sql`

**Via psql (terminal):**
```bash
psql -U postgres -d properti_db -f 01_schema_postgresql.sql
psql -U postgres -d properti_db -f 02_dummy_data.sql
```

**Verifikasi:**
```sql
-- Cek semua tabel sudah terbuat
\dt

-- Cek isi data
SELECT * FROM agen;
SELECT * FROM properti;
SELECT * FROM transaksi;
```

---

## BAGIAN 2 — Konversi Oracle → PostgreSQL

Schema asli kamu pakai Oracle. Ini perbedaan utama yang sudah dikonversi:

| Oracle | PostgreSQL |
|--------|-----------|
| `VARCHAR2(n)` | `VARCHAR(n)` |
| `NUMBER(p,s)` | `NUMERIC(p,s)` |
| `NUMBER(2)` | `SMALLINT` |
| `DROP TABLE ... CASCADE CONSTRAINTS` | `DROP TABLE ... CASCADE` |
| `DATE '2024-01-15'` | `'2024-01-15'` (string otomatis cast) |
| `SYSDATE` | `CURRENT_DATE` |
| `NVL(x, 0)` | `COALESCE(x, 0)` |
| `\|\|` (concat) | `\|\|` ✅ sama |
| `COMMIT;` | tidak wajib (auto-commit di psql) |

---

## BAGIAN 3 — Penjelasan Advanced Relationships

### 3.1 Supertype & Subtype
```
         PROPERTI (supertype)
              |
    ┌─────────┼─────────┐
    ↓         ↓         ↓
  RUMAH   APARTEMEN   TANAH  (subtype)
```

- Tabel `properti` berisi atribut umum (nama, status, agen)
- Setiap subtype hanya berisi atribut **khusus** tipenya
- PK subtype = FK ke `properti` (sharing PK pattern)

```sql
-- INSERT selalu supertype dulu, baru subtype
INSERT INTO properti VALUES ('PR007', 'Rumah Baru', ..., 'RUMAH', 'AG001');
INSERT INTO rumah    VALUES ('PR007', 2, 3);  -- id_properti yang sama
```

### 3.2 ARC Relationship
```
TRANSAKSI ──→ detail_booking   (jika tipe = 'BOOKING')
          └─→ detail_jual_beli (jika tipe = 'JUAL_BELI')
```

- Satu transaksi HANYA boleh punya satu tipe detail
- Dikontrol dengan kolom `tipe_transaksi` sebagai **diskriminator**
- Keduanya **mutually exclusive** — tidak bisa keduanya ada

```sql
-- Cek integritas ARC: transaksi tidak boleh punya keduanya
SELECT id_transaksi FROM detail_booking
INTERSECT
SELECT id_transaksi FROM detail_jual_beli;
-- Hasilnya harus kosong!
```

### 3.3 Barred / Identifying Relationship

Tabel yang **tidak bisa ada** tanpa induknya:

| Tabel | Bergantung pada | Cascade |
|-------|----------------|---------|
| `rumah/apartemen/tanah` | `properti` | DELETE CASCADE |
| `detail_booking` | `transaksi` | DELETE CASCADE |
| `detail_jual_beli` | `transaksi` | DELETE CASCADE |
| `bayar` | `transaksi` | DELETE CASCADE |
| `transaksi_properti` | `transaksi` + `properti` | DELETE CASCADE |

```sql
-- Hapus transaksi → otomatis hapus detail_booking/bayar
DELETE FROM transaksi WHERE id_transaksi = 'TRX001';
```

### 3.4 Non-Transferable Relationship
```sql
-- properti.id_agen TIDAK BOLEH diubah setelah ditetapkan
-- Representasi dengan constraint / trigger di PostgreSQL:

CREATE OR REPLACE FUNCTION cek_non_transferable()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.id_agen IS NOT NULL AND NEW.id_agen <> OLD.id_agen THEN
    RAISE EXCEPTION 'NON-TRANSFERABLE: id_agen tidak dapat diubah!';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_non_transferable
BEFORE UPDATE ON properti
FOR EACH ROW EXECUTE FUNCTION cek_non_transferable();
```

### 3.5 Recursive Relationship
```
AG001 (Andi)     ← supervisor = NULL  (kepala)
  ├── AG002 (Beni)    ← supervisor = AG001
  │     ├── AG004 (Doni) ← supervisor = AG002
  │     └── AG005 (Eka)  ← supervisor = AG002
  └── AG003 (Citra)  ← supervisor = AG001
```

```sql
-- Query hierarki dengan recursive CTE
WITH RECURSIVE hierarki AS (
    -- Anchor: agen paling atas (tidak punya supervisor)
    SELECT id_agen, nama_agen, supervisor_id, 0 AS level
    FROM agen WHERE supervisor_id IS NULL

    UNION ALL

    -- Recursive: sambung ke bawah
    SELECT a.id_agen, a.nama_agen, a.supervisor_id, h.level + 1
    FROM agen a
    JOIN hierarki h ON a.supervisor_id = h.id_agen
)
SELECT
    REPEAT('  ', level) || nama_agen AS hierarki,
    level
FROM hierarki
ORDER BY level, id_agen;
```

---

## BAGIAN 4 — Query CRUD Penting

### 4.1 SELECT dengan JOIN

```sql
-- Tampilkan semua properti + nama agen
SELECT p.nama_unit, p.tipe_properti, p.status_ketersediaan, a.nama_agen
FROM properti p
JOIN agen a ON p.id_agen = a.id_agen;

-- Riwayat transaksi lengkap
SELECT t.id_transaksi, pb.nama_lengkap, p.nama_unit,
       t.tipe_transaksi, t.tanggal_transaksi
FROM transaksi t
JOIN pembeli pb            ON t.id_pembeli   = pb.id_pembeli
JOIN transaksi_properti tp ON t.id_transaksi = tp.id_transaksi
JOIN properti p            ON tp.id_properti = p.id_properti;
```

### 4.2 CASE WHEN untuk detail properti

```sql
SELECT p.nama_unit, p.tipe_properti,
    CASE p.tipe_properti
        WHEN 'RUMAH'     THEN r.jumlah_lantai || ' lantai, ' || r.jumlah_kamar || ' kamar'
        WHEN 'APARTEMEN' THEN 'Unit ' || ap.nomor_unit
        WHEN 'TANAH'     THEN t.luas_m2 || ' m²'
    END AS detail
FROM properti p
LEFT JOIN rumah r       ON p.id_properti = r.id_properti
LEFT JOIN apartemen ap  ON p.id_properti = ap.id_properti
LEFT JOIN tanah t       ON p.id_properti = t.id_properti;
```

### 4.3 Agregasi & Statistik

```sql
-- Total penjualan per agen
SELECT a.nama_agen, SUM(djb.harga_jual) AS total_jual
FROM agen a
JOIN transaksi t          ON a.id_agen      = t.id_agen
JOIN detail_jual_beli djb ON t.id_transaksi = djb.id_transaksi
GROUP BY a.id_agen, a.nama_agen
ORDER BY total_jual DESC;
```

---

## BAGIAN 5 — Menjalankan UI

1. Buka file `04_ui_properti.html` langsung di browser (tidak perlu server)
2. UI sudah berisi data dummy yang sama dengan database
3. Fitur yang tersedia:
   - 📊 **Dashboard** — statistik ringkasan
   - 🏠 **Properti** — CRUD + filter tipe & status
   - 👤 **Agen** — dengan info hierarki supervisor
   - 🛒 **Pembeli** — data pembeli + jumlah transaksi
   - 📋 **Transaksi** — semua transaksi
   - 📅 **Booking** — filter otomatis BOOKING saja
   - 💰 **Jual Beli** — dengan kalkulasi total
   - 🗂️ **Skema DB** — visualisasi struktur tabel

> ⚠️ **Catatan:** UI ini menggunakan data in-memory (JavaScript).
> Untuk koneksi ke PostgreSQL sungguhan, perlu tambahkan backend
> (Node.js/Express atau Python/Flask) sebagai API.

---

## BAGIAN 6 — Tips Presentasi

### Yang Harus Dijelaskan:

1. **ERD/CDM** → tunjukkan 5 advanced relationships
2. **Supertype-Subtype** → kenapa properti dipecah 3 tabel?
3. **ARC** → kenapa booking dan jual_beli tidak digabung?
4. **Cascade** → demo hapus transaksi, lihat bayar ikut terhapus
5. **Recursive** → jalankan CTE hierarki agen
6. **UI** → demo tambah properti, buat transaksi

### Demo Query untuk Presentasi:

```sql
-- 1. Tampilkan hierarki agen (recursive)
WITH RECURSIVE h AS (
  SELECT id_agen, nama_agen, 0 AS lvl FROM agen WHERE supervisor_id IS NULL
  UNION ALL
  SELECT a.id_agen, a.nama_agen, h.lvl+1
  FROM agen a JOIN h ON a.supervisor_id = h.id_agen
)
SELECT REPEAT('→ ', lvl) || nama_agen AS hierarki FROM h ORDER BY lvl;

-- 2. Detail semua properti dengan subtype
SELECT p.nama_unit, p.tipe_properti,
    CASE p.tipe_properti
        WHEN 'RUMAH'     THEN r.jumlah_lantai||' lantai'
        WHEN 'APARTEMEN' THEN ap.nomor_unit
        WHEN 'TANAH'     THEN t.luas_m2||' m²'
    END AS detail
FROM properti p
LEFT JOIN rumah r      ON p.id_properti = r.id_properti
LEFT JOIN apartemen ap ON p.id_properti = ap.id_properti
LEFT JOIN tanah t      ON p.id_properti = t.id_properti;

-- 3. Statistik agen
SELECT a.nama_agen,
       COUNT(DISTINCT p.id_properti) AS properti,
       COUNT(DISTINCT t.id_transaksi) AS transaksi
FROM agen a
LEFT JOIN properti p ON a.id_agen = p.id_agen
LEFT JOIN transaksi t ON a.id_agen = t.id_agen
GROUP BY a.nama_agen;
```

---

## BAGIAN 7 — GitHub Repository

### Setup Repository:

```bash
# 1. Buat folder proyek lokal
mkdir properti-db && cd properti-db

# 2. Init git
git init

# 3. Buat .gitignore
echo "*.log" > .gitignore

# 4. Tambah semua file
git add .
git commit -m "feat: inisialisasi project sistem properti"

# 5. Hubungkan ke GitHub (buat repo dulu di github.com)
git remote add origin https://github.com/username/properti-db.git
git push -u origin main
```

### Struktur Commit yang Baik:

```bash
git commit -m "feat: tambah schema DDL postgresql"
git commit -m "feat: tambah dummy data 6 properti"
git commit -m "feat: implementasi UI dashboard"
git commit -m "fix: perbaiki constraint cascade tanah"
git commit -m "docs: tambah README dan tutorial"
```

> 💡 **Pastikan semua anggota commit** agar Contributors/Insights
> menunjukkan kontribusi masing-masing untuk penilaian!

---

## Checklist Pengumpulan

- [ ] Schema DDL berjalan di PostgreSQL tanpa error
- [ ] Dummy data berhasil di-INSERT
- [ ] Query SELECT, INSERT, UPDATE, DELETE berjalan
- [ ] UI dapat dibuka di browser
- [ ] Repository GitHub sudah dibuat
- [ ] Semua anggota sudah commit minimal 1x
- [ ] Screenshot Contributors/Insights sudah diambil
- [ ] README.md sudah ditulis
- [ ] Link GitHub dikirim via Google Form sebelum 23 Juni 2026 23.59 WIB

---

*Tutorial dibuat untuk Tugas Akhir Basis Data I — UMM Informatika*
