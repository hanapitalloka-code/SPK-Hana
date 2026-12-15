-- ============================================================================
-- Skema Database Sistem Pendukung Keputusan (SPK) Pemilihan Layanan Cloud VPS
-- Metode: MAUT (Multi-Attribute Utility Theory)
-- Mahasiswa: Hana Shafawani Pitaloka (NIM: 231011450370) - Kelas 06TPLM002
-- ============================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS detail_perhitungan;
DROP TABLE IF EXISTS hasil_maut;
DROP TABLE IF EXISTS penilaian;
DROP TABLE IF EXISTS kriteria;
DROP TABLE IF EXISTS alternatif;

-- 1. Tabel Alternatif (Paket Layanan Cloud VPS)
CREATE TABLE alternatif (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kode VARCHAR(10) NOT NULL UNIQUE,
    nama VARCHAR(120) NOT NULL,
    provider VARCHAR(80) NOT NULL,
    region VARCHAR(60) NOT NULL,
    keterangan TEXT DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabel Kriteria Penilaian & Bobot
CREATE TABLE kriteria (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kode VARCHAR(10) NOT NULL UNIQUE,
    nama VARCHAR(100) NOT NULL,
    satuan VARCHAR(30) NOT NULL,
    atribut VARCHAR(10) NOT NULL CHECK (atribut IN ('Benefit', 'Cost')),
    bobot REAL NOT NULL CHECK (bobot >= 0 AND bobot <= 1),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabel Penilaian (Matriks Keputusan X_ij)
CREATE TABLE penilaian (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    alternatif_id INTEGER NOT NULL,
    kriteria_id INTEGER NOT NULL,
    nilai REAL NOT NULL,
    FOREIGN KEY (alternatif_id) REFERENCES alternatif(id) ON DELETE CASCADE,
    FOREIGN KEY (kriteria_id) REFERENCES kriteria(id) ON DELETE CASCADE,
    UNIQUE (alternatif_id, kriteria_id)
);

-- 4. Tabel Hasil Perhitungan Akhir & Perangkingan MAUT
CREATE TABLE hasil_maut (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    alternatif_id INTEGER NOT NULL UNIQUE,
    nilai_preferensi REAL NOT NULL,
    peringkat INTEGER NOT NULL,
    status_rekomendasi VARCHAR(40) NOT NULL DEFAULT 'Alternatif',
    tanggal_hitung TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (alternatif_id) REFERENCES alternatif(id) ON DELETE CASCADE
);

-- 5. Tabel Detail Perhitungan Normalisasi & Utilitas Berbobot
CREATE TABLE detail_perhitungan (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    alternatif_id INTEGER NOT NULL,
    kriteria_id INTEGER NOT NULL,
    nilai_asli REAL NOT NULL,
    nilai_min REAL NOT NULL,
    nilai_max REAL NOT NULL,
    nilai_utilitas REAL NOT NULL,
    nilai_terbobot REAL NOT NULL,
    FOREIGN KEY (alternatif_id) REFERENCES alternatif(id) ON DELETE CASCADE,
    FOREIGN KEY (kriteria_id) REFERENCES kriteria(id) ON DELETE CASCADE,
    UNIQUE (alternatif_id, kriteria_id)
);

CREATE INDEX idx_penilaian_alt ON penilaian(alternatif_id);
CREATE INDEX idx_penilaian_krit ON penilaian(kriteria_id);
CREATE INDEX idx_hasil_peringkat ON hasil_maut(peringkat);
