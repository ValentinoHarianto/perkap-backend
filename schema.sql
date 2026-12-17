-- ================================================================
-- PERKAP UNIKA — PostgreSQL Schema & Initial Seed (Idempotent)
-- Jalankan di Supabase SQL Editor (atau PostgreSQL client lainnya)
-- ================================================================

CREATE TABLE IF NOT EXISTS users (
  email TEXT PRIMARY KEY,
  name TEXT,
  role TEXT,
  unit TEXT,
  active INTEGER DEFAULT 1
);

CREATE TABLE IF NOT EXISTS services (
  id SERIAL PRIMARY KEY,
  title TEXT,
  category TEXT,
  icon TEXT,
  "desc" TEXT,
  total INTEGER,
  available INTEGER,
  time TEXT,
  tone TEXT,
  serials TEXT
);

CREATE TABLE IF NOT EXISTS borrowings (
  id TEXT PRIMARY KEY,
  email TEXT,
  service TEXT,
  borrowDate TEXT,
  purpose TEXT,
  file TEXT,
  serial TEXT,
  status TEXT,
  submittedAt TEXT,
  rejection_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS borrowing_files (
  id TEXT PRIMARY KEY,
  filename TEXT,
  data BYTEA
);

CREATE TABLE IF NOT EXISTS maintenance (
  id SERIAL PRIMARY KEY,
  serial TEXT,
  item TEXT,
  issue TEXT,
  photo TEXT,
  photo_id TEXT,
  status TEXT DEFAULT 'In Maintenance',
  loan_id TEXT,
  resolved BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS handovers (
  id SERIAL PRIMARY KEY,
  loan_id TEXT,
  unit TEXT,
  activity TEXT,
  condition TEXT,
  photo TEXT,
  photo_id TEXT,
  actor TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS photo_files (
  id TEXT PRIMARY KEY,
  filename TEXT,
  content_type TEXT,
  data BYTEA,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS audit_log (
  id SERIAL PRIMARY KEY,
  actor TEXT,
  activity TEXT,
  module TEXT,
  target TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes
CREATE UNIQUE INDEX IF NOT EXISTS maintenance_open_serial
  ON maintenance (serial) WHERE resolved = false;
CREATE INDEX IF NOT EXISTS borrowings_email_idx ON borrowings (email);
CREATE INDEX IF NOT EXISTS borrowings_status_idx ON borrowings (status);

-- Seed Super Admin Utama
INSERT INTO users (email, name, role, unit, active)
VALUES ('valen1551dx@gmail.com', 'Valentino Juan Sava Harianto', 'admin', 'Super Admin Perkap', 1)
ON CONFLICT (email) DO UPDATE
SET role = 'admin', active = 1;

-- Seed Katalog Awal (hanya jika tabel services masih kosong)
INSERT INTO services (title, category, icon, "desc", total, available, time, tone, serials)
SELECT * FROM (
  VALUES
    ('Proyektor Epson EB-X06', 'Multimedia', 'box', 'Proyektor 3LCD untuk presentasi kelas, seminar, dan kegiatan kampus.', 5, 3, 'Maks. 3 hari', 'lavender', 'EPS-001,EPS-002,EPS-003,EPS-004,EPS-005'),
    ('Sound System Portable', 'Audio', 'bell', 'Paket speaker aktif, mixer, dan dua mikrofon wireless.', 4, 2, 'Maks. 2 hari', 'blue', 'SND-001,SND-002,SND-003,SND-004'),
    ('Tenda Lipat 3×3 Meter', 'Logistik Acara', 'home', 'Tenda lipat tahan air untuk kegiatan luar ruang di area kampus.', 8, 6, 'Maks. 3 hari', 'gold', 'TND-001,TND-002,TND-003,TND-004,TND-005,TND-006,TND-007,TND-008'),
    ('Kamera Mirrorless Sony', 'Dokumentasi', 'calendar', 'Kamera dokumentasi lengkap dengan baterai dan kartu memori.', 3, 1, 'Maks. 2 hari', 'green', 'CAM-001,CAM-002,CAM-003'),
    ('Meja Lipat Acara', 'Logistik Acara', 'grid', 'Meja lipat portabel untuk registrasi dan kebutuhan acara.', 12, 9, 'Maks. 3 hari', 'pink', 'MJA-001,MJA-002,MJA-003,MJA-004,MJA-005,MJA-006,MJA-007,MJA-008,MJA-009,MJA-010,MJA-011,MJA-012'),
    ('Kabel Roll 25 Meter', 'Kelistrikan', 'settings', 'Kabel ekstensi berpelindung untuk distribusi daya kegiatan.', 10, 0, 'Maks. 2 hari', 'gray', 'KBL-001,KBL-002,KBL-003,KBL-004,KBL-005,KBL-006,KBL-007,KBL-008,KBL-009,KBL-010')
) AS v(title, category, icon, "desc", total, available, time, tone, serials)
WHERE NOT EXISTS (SELECT 1 FROM services LIMIT 1);
