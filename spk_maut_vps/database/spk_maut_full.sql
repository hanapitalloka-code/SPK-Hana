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

-- ============================================================================
-- Dataset Awal (Seed SQL) - 25 Alternatif Cloud VPS & 6 Kriteria MAUT
-- Catatan: Data simulasi terstruktur mengacu pada rentang spesifikasi pasar.
-- ============================================================================

PRAGMA foreign_keys = ON;

INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C1', 'Harga Sewa Bulanan', 'Rp', 'Cost', 0.25);
INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C2', 'Kapasitas RAM', 'GB', 'Benefit', 0.2);
INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C3', 'Jumlah vCPU Core', 'Core', 'Benefit', 0.2);
INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C4', 'Kapasitas Penyimpanan NVMe/SSD', 'GB', 'Benefit', 0.15);
INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C5', 'Kuota Bandwidth Bulanan', 'TB', 'Benefit', 0.1);
INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES ('C6', 'Latensi ke Indonesia (Jakarta)', 'ms', 'Cost', 0.1);

INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A01', 'Nusantara Cloud Starter 2G', 'NusaCloud ID', 'Jakarta (ID)', 'Paket entry-level server lokal Jakarta');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 145000 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 1 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 40 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A01' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A02', 'Nusantara Cloud Pro 4G', 'NusaCloud ID', 'Jakarta (ID)', 'Paket menengah web startup lokal');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 275000 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 80 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 9 FROM alternatif a, kriteria k WHERE a.kode = 'A02' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A03', 'Nusantara Cloud Scale 8G', 'NusaCloud ID', 'Jakarta (ID)', 'Paket performa tinggi trafik padat');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 520000 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 160 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 6 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A03' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A04', 'GarudaHost VPS Basic', 'GarudaHost', 'Jakarta (ID)', 'VPS SSD lokal untuk landing page & API ringan');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 125000 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 1 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 30 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 1 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 11 FROM alternatif a, kriteria k WHERE a.kode = 'A04' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A05', 'GarudaHost VPS Bisnis', 'GarudaHost', 'Jakarta (ID)', 'VPS NVMe untuk aplikasi SaaS UMKM');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 310000 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 100 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 3 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 10 FROM alternatif a, kriteria k WHERE a.kode = 'A05' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A06', 'IndoNode Compute S2', 'IndoNode', 'Tangerang Selatan (ID)', 'Node komputasi dengan koneksi IIX cepat');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 240000 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 60 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 3 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 7 FROM alternatif a, kriteria k WHERE a.kode = 'A06' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A07', 'IndoNode Compute M4', 'IndoNode', 'Tangerang Selatan (ID)', 'Node menengah dengan penyimpanan NVMe lega');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 460000 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 120 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 5 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 7 FROM alternatif a, kriteria k WHERE a.kode = 'A07' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A08', 'BataviaCloud Lite 2G', 'BataviaCloud', 'Bekasi (ID)', 'Paket ekonomis data center Tier-3 lokal');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 160000 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 50 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 12 FROM alternatif a, kriteria k WHERE a.kode = 'A08' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A09', 'SingaCompute NVMe 4G', 'SingaCompute', 'Singapura (SG)', 'VPS Singapura hemat dengan NVMe cepat');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 195000 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 80 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 22 FROM alternatif a, kriteria k WHERE a.kode = 'A09' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A10', 'SingaCompute NVMe 8G', 'SingaCompute', 'Singapura (SG)', 'Paket populer startup Asia Tenggara');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 360000 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 160 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 5 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 21 FROM alternatif a, kriteria k WHERE a.kode = 'A10' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A11', 'SingaCompute HighFreq 8G', 'SingaCompute', 'Singapura (SG)', 'CPU frekuensi tinggi untuk microservice');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 430000 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 180 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 6 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 20 FROM alternatif a, kriteria k WHERE a.kode = 'A11' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A12', 'MerlionVPS Dev 2G', 'MerlionVPS', 'Singapura (SG)', 'VPS developer untuk staging & bot');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 110000 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 1 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 50 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 25 FROM alternatif a, kriteria k WHERE a.kode = 'A12' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A13', 'MerlionVPS Growth 4G', 'MerlionVPS', 'Singapura (SG)', 'VPS produksi skala awal region SG');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 220000 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 100 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 24 FROM alternatif a, kriteria k WHERE a.kode = 'A13' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A14', 'MerlionVPS Turbo 16G', 'MerlionVPS', 'Singapura (SG)', 'Paket RAM besar untuk database & cache');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 680000 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 16 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 6 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 240 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 23 FROM alternatif a, kriteria k WHERE a.kode = 'A14' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A15', 'AsiaEdge Droplet S1', 'AsiaEdge', 'Singapura (SG)', 'Instance cloud standar API gateway');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 185000 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 60 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 3 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 26 FROM alternatif a, kriteria k WHERE a.kode = 'A15' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A16', 'AsiaEdge Droplet M2', 'AsiaEdge', 'Singapura (SG)', 'Instance seimbang untuk web & worker');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 340000 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 3 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 120 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 5 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 25 FROM alternatif a, kriteria k WHERE a.kode = 'A16' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A17', 'PacificCloud SG-Plus', 'PacificCloud', 'Singapura (SG)', 'Bandwidth besar untuk media & CDN origin');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 295000 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 3 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 120 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 28 FROM alternatif a, kriteria k WHERE a.kode = 'A17' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A18', 'EuroBox VPS Value 4G', 'EuroBox', 'Frankfurt (DE)', 'VPS Eropa harga miring spesifikasi besar');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 135000 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 100 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 10 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 165 FROM alternatif a, kriteria k WHERE a.kode = 'A18' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A19', 'EuroBox VPS Mega 8G', 'EuroBox', 'Frankfurt (DE)', 'RAM & storage besar biaya rendah');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 210000 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 200 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 12 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 168 FROM alternatif a, kriteria k WHERE a.kode = 'A19' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A20', 'EuroBox VPS Ultra 16G', 'EuroBox', 'Nuremberg (DE)', 'Resource besar untuk batch processing');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 350000 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 16 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 6 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 300 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 15 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 172 FROM alternatif a, kriteria k WHERE a.kode = 'A20' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A21', 'NordicHost Cloud S4', 'NordicHost', 'Helsinki (FI)', 'Server hemat energi dengan storage luas');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 150000 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 120 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 10 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 185 FROM alternatif a, kriteria k WHERE a.kode = 'A21' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A22', 'NordicHost Cloud M8', 'NordicHost', 'Helsinki (FI)', 'Kapasitas tinggi untuk sistem non-realtime');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 260000 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 240 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 12 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 188 FROM alternatif a, kriteria k WHERE a.kode = 'A22' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A23', 'WestCoast VPS Basic', 'WestCoast', 'Los Angeles (US)', 'Server US Barat dengan bandwidth besar');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 175000 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 80 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 6 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 175 FROM alternatif a, kriteria k WHERE a.kode = 'A23' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A24', 'WestCoast VPS Pro', 'WestCoast', 'Los Angeles (US)', 'Paket menengah US Barat');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 320000 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 8 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 160 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 10 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 178 FROM alternatif a, kriteria k WHERE a.kode = 'A24' AND k.kode = 'C6';
INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES ('A25', 'TokyoNode Compute 4G', 'TokyoNode', 'Tokyo (JP)', 'Alternatif Asia Timur dengan latensi sedang');
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 250000 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C1';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 4 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C2';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 2 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C3';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 80 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C4';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 5 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C5';
INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) SELECT a.id, k.id, 78 FROM alternatif a, kriteria k WHERE a.kode = 'A25' AND k.kode = 'C6';
