# Aplikasi SPK Pemilihan Layanan Cloud VPS Terbaik (Metode MAUT)

Project Akhir Mata Kuliah **Sistem Pendukung Keputusan (SPK)**

- **Nama Mahasiswa:** Hana Shafawani Pitaloka
- **NIM:** 231011450370
- **Kelas:** 06TPLM002
- **Program Studi:** Teknik Informatika S-1 (Semester 6)
- **Tahun Akademik:** 2026/2027
- **Metode SPK:** Multi-Attribute Utility Theory (MAUT)

## Fitur Utama Aplikasi
1. **Dashboard:** Ringkasan jumlah alternatif (25), kriteria (6), total bobot, grafik Top 10 peringkat, dan rekomendasi alternatif terbaik.
2. **Manajemen Data Alternatif:** Tambah, edit, hapus, dan cari data paket Cloud VPS.
3. **Manajemen Kriteria & Bobot:** Tambah, edit, hapus kriteria, atur atribut `Benefit`/`Cost`, validasi total bobot = 1.00, dan fitur normalisasi bobot otomatis.
4. **Data Penilaian:** Input dan edit nilai setiap alternatif terhadap seluruh kriteria.
5. **Matriks Keputusan:** Tampilan matriks keputusan $X_{ij}$ beserta nilai $x_{\min}$ dan $x_{\max}$.
6. **Perhitungan MAUT:** Tombol *Proses Hitung MAUT*, matriks Normalisasi Utilitas $U(x)$, Utilitas Berbobot $w_j \times U_j(x)$, dan Nilai Preferensi Akhir $V(x)$ (termasuk penanganan pembagian nol jika $x_{\max} = x_{\min}$).
7. **Hasil Perangkingan:** Urutan peringkat seluruh alternatif dari skor tertinggi hingga terendah beserta status rekomendasi.
8. **Laporan Hasil:** Cetak laporan langsung (Print/PDF browser) serta unduh hasil dalam format CSV dan JSON.

## Struktur Direktori
- `app.py` — Server web FastAPI dan REST API.
- `maut_engine.py` — Algoritma inti metode MAUT.
- `init_db.py` — Skrip inisialisasi ulang database SQLite & ekspor dataset.
- `database/` — File `spk_maut_vps.db`, `schema.sql`, `seed.sql`, dan `spk_maut_full.sql`.
- `dataset/` — File `dataset_vps_maut.csv`, `dataset_vps_maut.json`, dan `SUMBER_DATASET.md`.
- `docs/` — Dokumentasi konfigurasi database (`PANDUAN_DATABASE.md`).
- `templates/` & `static/` — Antarmuka web HTML, CSS, dan JavaScript.
- `tests/` — Skrip pengujian fungsional & verifikasi perhitungan manual vs aplikasi.

## Cara Instalasi & Menjalankan Aplikasi
1. Pastikan **Python 3.10+** sudah terpasang di komputer Anda.
2. Buka terminal/Command Prompt di dalam folder `spk_maut_vps/`.
3. Pasang pustaka yang dibutuhkan:
   ```bash
   pip install -r requirements.txt
   ```
4. (Opsional) Jika ingin mereset database ke dataset awal 25 alternatif:
   ```bash
   python init_db.py
   ```
5. Jalankan server aplikasi:
   ```bash
   python app.py
   ```
6. Buka browser dan akses: **http://127.0.0.1:8000**

## Cara Menjalankan Pengujian Otomatis
```bash
python tests/test_app_and_maut.py
```
