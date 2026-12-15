# Panduan Konfigurasi & Struktur Database

Aplikasi ini menggunakan **SQLite 3** sebagai sistem manajemen basis data relasional karena ringan, tanpa server terpisah (*serverless*), dan seluruh tabel tersimpan langsung di dalam file `database/spk_maut_vps.db`.

## Daftar File Database
- `database/spk_maut_vps.db` — File database SQLite aktif yang terhubung ke `app.py`.
- `database/schema.sql` — Skrip DDL (`CREATE TABLE`, `FOREIGN KEY`, `CHECK`, `INDEX`).
- `database/seed.sql` — Skrip DML (`INSERT INTO`) untuk dataset awal 25 alternatif dan 6 kriteria.
- `database/spk_maut_full.sql` — Gabungan `schema.sql` dan `seed.sql` dalam satu file SQL siap impor.

## Relasi Antartabel
1. `alternatif` (`id` PK) **1 : N** `penilaian` (`alternatif_id` FK, `ON DELETE CASCADE`)
2. `kriteria` (`id` PK) **1 : N** `penilaian` (`kriteria_id` FK, `ON DELETE CASCADE`)
3. `alternatif` (`id` PK) **1 : 1** `hasil_maut` (`alternatif_id` FK, `ON DELETE CASCADE`)
4. `alternatif` (`id` PK) & `kriteria` (`id` PK) **1 : N** `detail_perhitungan` (`ON DELETE CASCADE`)

## Cara Membangun Ulang Database dari File SQL
Jika Anda ingin membuat ulang database dari awal menggunakan CLI `sqlite3`:
```bash
sqlite3 database/spk_maut_vps.db < database/spk_maut_full.sql
```
Atau menggunakan skrip Python bawaan yang sekaligus menjalankan perhitungan awal MAUT:
```bash
python init_db.py
```
