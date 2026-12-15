# Sumber dan Dasar Pembentukan Dataset

Dataset pada project ini terdiri atas **25 alternatif paket layanan Cloud VPS** (`A01`–`A25`) dan **6 kriteria terukur** (`C1`–`C6`).

## Keterangan Keaslian Data
Dataset ini merupakan **data simulasi terstruktur** (*structured simulation dataset*) yang disusun khusus untuk keperluan pemodelan dan pengujian Sistem Pendukung Keputusan metode MAUT, **bukan** hasil survei lapangan atau pengukuran langsung terhadap penyedia layanan tertentu.

## Dasar Pembentukan Nilai
Rentang nilai pada setiap kriteria dibentuk dengan mengacu pada karakteristik dan spesifikasi standar paket Cloud VPS komersial di pasar:
1. **C1 — Harga Sewa Bulanan (Rp, Cost):** Rentang Rp110.000 hingga Rp680.000/bulan sesuai tingkatan spesifikasi RAM/CPU dan lokasi pusat data.
2. **C2 — Kapasitas RAM (GB, Benefit):** Variasi standar industri mulai dari 2 GB, 4 GB, 8 GB, hingga 16 GB.
3. **C3 — Jumlah vCPU Core (Core, Benefit):** Variasi 1 Core hingga 6 Core sebanding dengan kelas paket komputasi.
4. **C4 — Kapasitas Penyimpanan NVMe/SSD (GB, Benefit):** Rentang 30 GB hingga 300 GB.
5. **C5 — Kuota Bandwidth Bulanan (TB, Benefit):** Rentang 1 TB hingga 15 TB.
6. **C6 — Latensi ke Indonesia/Jakarta (ms, Cost):**
   - Server Region Indonesia (Jakarta, Tangerang Selatan, Bekasi): 7–12 ms.
   - Server Region Singapura: 20–28 ms.
   - Server Region Asia Timur (Tokyo): 78 ms.
   - Server Region Eropa & Amerika Serikat: 165–188 ms.
