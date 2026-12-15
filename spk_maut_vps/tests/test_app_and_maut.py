"""
Skrip Pengujian Fungsional & Verifikasi Perhitungan MAUT
Menjalankan pengujian nyata terhadap seluruh fitur aplikasi web SPK MAUT
dan membandingkan hasil aplikasi dengan perhitungan manual dari dataset CSV.
"""

import csv
import sys
from pathlib import Path

from fastapi.testclient import TestClient

ROOT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT_DIR))

import app as web_app
import init_db
from maut_engine import hitung_maut_dari_data


def run_all_tests():
    # Pastikan mulai dari dataset bersih
    init_db.init_database()
    client = TestClient(web_app.app)

    print("=== 1. PENGUJIAN HALAMAN WEB (8 RUTE) ===")
    routes = ["/", "/alternatif", "/kriteria", "/penilaian", "/matriks", "/perhitungan", "/peringkat", "/laporan"]
    for r in routes:
        resp = client.get(r)
        assert resp.status_code == 200, f"Gagal membuka {r}: {resp.status_code}"
        print(f"  [PASS] GET {r} -> 200 OK")

    print("\n=== 2. PENGUJIAN PROSES HITUNG MAUT & VERIFIKASI MANUAL VS APLIKASI ===")
    resp_hitung = client.post("/api/hitung-maut")
    assert resp_hitung.status_code == 200
    resp_json = client.get("/api/ekspor/json")
    assert resp_json.status_code == 200
    hasil_app = resp_json.json()["hasil_perangkingan"]

    # Hitung manual dari CSV
    csv_path = ROOT_DIR / "dataset" / "dataset_vps_maut.csv"
    with open(csv_path, encoding="utf-8") as f:
        rows = list(csv.DictReader(f))

    kriteria = [
        {"kode": "C1", "atribut": "Cost", "bobot": 0.25},
        {"kode": "C2", "atribut": "Benefit", "bobot": 0.20},
        {"kode": "C3", "atribut": "Benefit", "bobot": 0.20},
        {"kode": "C4", "atribut": "Benefit", "bobot": 0.15},
        {"kode": "C5", "atribut": "Benefit", "bobot": 0.10},
        {"kode": "C6", "atribut": "Cost", "bobot": 0.10},
    ]

    min_max = {}
    for k in kriteria:
        vals = [float(r[k["kode"]]) for r in rows]
        min_max[k["kode"]] = (min(vals), max(vals))

    manual_scores = {}
    for r in rows:
        v_total = 0.0
        for k in kriteria:
            x = float(r[k["kode"]])
            xmin, xmax = min_max[k["kode"]]
            if xmax == xmin:
                u = 1.0
            elif k["atribut"] == "Benefit":
                u = (x - xmin) / (xmax - xmin)
            else:
                u = (xmax - x) / (xmax - xmin)
            v_total += k["bobot"] * u
        manual_scores[r["kode"]] = round(v_total, 6)

    for item in hasil_app:
        kode = item["kode"]
        skor_app = round(float(item["nilai_preferensi"]), 6)
        skor_manual = manual_scores[kode]
        selisih = abs(skor_app - skor_manual)
        assert selisih < 1e-6, f"Selisih pada {kode}: app={skor_app}, manual={skor_manual}"
    print(f"  [PASS] Seluruh 25 alternatif cocok 100% antara aplikasi dan perhitungan manual (toleransi < 1e-6).")

    print("\n=== 3. PENGUJIAN CRUD ALTERNATIF ===")
    r_add = client.post("/api/alternatif", json={
        "kode": "A99", "nama": "VPS Uji Coba", "provider": "TestCloud",
        "region": "Jakarta (ID)", "keterangan": "Data uji"
    })
    assert r_add.status_code == 200
    alt_id = r_add.json()["id"]
    print(f"  [PASS] Tambah Alternatif A99 (id={alt_id})")

    r_edit = client.put(f"/api/alternatif/{alt_id}", json={
        "kode": "A99", "nama": "VPS Uji Coba Edited", "provider": "TestCloud",
        "region": "Singapura (SG)", "keterangan": "Data uji diperbarui"
    })
    assert r_edit.status_code == 200
    print("  [PASS] Edit Alternatif A99")

    r_nilai = client.put(f"/api/penilaian/{alt_id}", json={
        "nilai": {"1": 200000, "2": 4, "3": 2, "4": 80, "5": 4, "6": 20}
    })
    assert r_nilai.status_code == 200
    print("  [PASS] Input/Edit Nilai Penilaian A99")

    r_del = client.delete(f"/api/alternatif/{alt_id}")
    assert r_del.status_code == 200
    print("  [PASS] Hapus Alternatif A99")

    print("\n=== 4. PENGUJIAN CRUD KRITERIA & BOBOT ===")
    r_kadd = client.post("/api/kriteria", json={
        "kode": "C7", "nama": "Uptime SLA", "satuan": "%", "atribut": "Benefit", "bobot": 0.10
    })
    assert r_kadd.status_code == 200
    kid = r_kadd.json()["id"]
    print(f"  [PASS] Tambah Kriteria C7 (id={kid})")

    r_kedit = client.put(f"/api/kriteria/{kid}", json={
        "kode": "C7", "nama": "Uptime SLA Edit", "satuan": "%", "atribut": "Cost", "bobot": 0.05
    })
    assert r_kedit.status_code == 200
    print("  [PASS] Edit Kriteria, Bobot, dan Atribut Benefit/Cost")

    r_norm = client.post("/api/kriteria/normalisasi-bobot")
    assert r_norm.status_code == 200
    print("  [PASS] Normalisasi Bobot Otomatis")

    r_kdel = client.delete(f"/api/kriteria/{kid}")
    assert r_kdel.status_code == 200
    print("  [PASS] Hapus Kriteria C7")

    print("\n=== 5. PENGUJIAN PENANGANAN PEMBAGIAN NOL (x_max == x_min) ===")
    res_zero = hitung_maut_dari_data(
        [{"id": 1, "kode": "T1", "nama": "Test1", "provider": "P", "region": "R"},
         {"id": 2, "kode": "T2", "nama": "Test2", "provider": "P", "region": "R"}],
        [{"id": 1, "kode": "C1", "nama": "K1", "satuan": "s", "atribut": "Benefit", "bobot": 1.0}],
        {1: {1: 50.0}, 2: {1: 50.0}},
    )
    assert res_zero["detail"][0]["nilai_utilitas"] == 1.0
    print("  [PASS] Kondisi x_max == x_min ditangani aman tanpa ZeroDivisionError (U=1.0).")

    print("\n=== 6. PENGUJIAN EKSPOR CSV & JSON ===")
    r_csv = client.get("/api/ekspor/csv")
    assert r_csv.status_code == 200 and "Peringkat,Kode" in r_csv.text
    print("  [PASS] Ekspor CSV berfungsi.")

    # Kembalikan database ke kondisi awal 25 alternatif & bobot standar
    init_db.init_database()
    print("\nSEMUA PENGUJIAN SELESAI & LULUS 100%!")


if __name__ == "__main__":
    run_all_tests()
