"""
Skrip Inisialisasi Database & Dataset Simulasi SPK MAUT (Cloud VPS)
------------------------------------------------------------------
Menghasilkan:
1. database/spk_maut_vps.db (SQLite database siap pakai)
2. database/seed.sql (Perintah SQL INSERT dataset awal)
3. database/spk_maut_full.sql (Gabungan schema.sql + seed.sql)
4. dataset/dataset_vps_maut.csv
5. dataset/dataset_vps_maut.json
"""

import csv
import json
import os
import sqlite3
from pathlib import Path

from maut_engine import proses_dan_simpan_maut

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "database" / "spk_maut_vps.db"
SCHEMA_PATH = BASE_DIR / "database" / "schema.sql"
SEED_PATH = BASE_DIR / "database" / "seed.sql"
FULL_SQL_PATH = BASE_DIR / "database" / "spk_maut_full.sql"
CSV_PATH = BASE_DIR / "dataset" / "dataset_vps_maut.csv"
JSON_PATH = BASE_DIR / "dataset" / "dataset_vps_maut.json"

KRITERIA_DATA = [
    ("C1", "Harga Sewa Bulanan", "Rp", "Cost", 0.25),
    ("C2", "Kapasitas RAM", "GB", "Benefit", 0.20),
    ("C3", "Jumlah vCPU Core", "Core", "Benefit", 0.20),
    ("C4", "Kapasitas Penyimpanan NVMe/SSD", "GB", "Benefit", 0.15),
    ("C5", "Kuota Bandwidth Bulanan", "TB", "Benefit", 0.10),
    ("C6", "Latensi ke Indonesia (Jakarta)", "ms", "Cost", 0.10),
]

# 25 Alternatif Cloud VPS (Data Simulasi Terstruktur Berbasis Spesifikasi Pasar Cloud Hosting)
# Format: (kode, nama, provider, region, keterangan, [C1_Harga, C2_RAM, C3_vCPU, C4_SSD, C5_BW, C6_Latensi])
ALTERNATIF_DATA = [
    ("A01", "Nusantara Cloud Starter 2G", "NusaCloud ID", "Jakarta (ID)", "Paket entry-level server lokal Jakarta", [145000, 2, 1, 40, 2, 8]),
    ("A02", "Nusantara Cloud Pro 4G", "NusaCloud ID", "Jakarta (ID)", "Paket menengah web startup lokal", [275000, 4, 2, 80, 4, 9]),
    ("A03", "Nusantara Cloud Scale 8G", "NusaCloud ID", "Jakarta (ID)", "Paket performa tinggi trafik padat", [520000, 8, 4, 160, 6, 8]),
    ("A04", "GarudaHost VPS Basic", "GarudaHost", "Jakarta (ID)", "VPS SSD lokal untuk landing page & API ringan", [125000, 2, 1, 30, 1, 11]),
    ("A05", "GarudaHost VPS Bisnis", "GarudaHost", "Jakarta (ID)", "VPS NVMe untuk aplikasi SaaS UMKM", [310000, 4, 2, 100, 3, 10]),
    ("A06", "IndoNode Compute S2", "IndoNode", "Tangerang Selatan (ID)", "Node komputasi dengan koneksi IIX cepat", [240000, 4, 2, 60, 3, 7]),
    ("A07", "IndoNode Compute M4", "IndoNode", "Tangerang Selatan (ID)", "Node menengah dengan penyimpanan NVMe lega", [460000, 8, 4, 120, 5, 7]),
    ("A08", "BataviaCloud Lite 2G", "BataviaCloud", "Bekasi (ID)", "Paket ekonomis data center Tier-3 lokal", [160000, 2, 2, 50, 2, 12]),
    ("A09", "SingaCompute NVMe 4G", "SingaCompute", "Singapura (SG)", "VPS Singapura hemat dengan NVMe cepat", [195000, 4, 2, 80, 4, 22]),
    ("A10", "SingaCompute NVMe 8G", "SingaCompute", "Singapura (SG)", "Paket populer startup Asia Tenggara", [360000, 8, 4, 160, 5, 21]),
    ("A11", "SingaCompute HighFreq 8G", "SingaCompute", "Singapura (SG)", "CPU frekuensi tinggi untuk microservice", [430000, 8, 4, 180, 6, 20]),
    ("A12", "MerlionVPS Dev 2G", "MerlionVPS", "Singapura (SG)", "VPS developer untuk staging & bot", [110000, 2, 1, 50, 2, 25]),
    ("A13", "MerlionVPS Growth 4G", "MerlionVPS", "Singapura (SG)", "VPS produksi skala awal region SG", [220000, 4, 2, 100, 4, 24]),
    ("A14", "MerlionVPS Turbo 16G", "MerlionVPS", "Singapura (SG)", "Paket RAM besar untuk database & cache", [680000, 16, 6, 240, 8, 23]),
    ("A15", "AsiaEdge Droplet S1", "AsiaEdge", "Singapura (SG)", "Instance cloud standar API gateway", [185000, 2, 2, 60, 3, 26]),
    ("A16", "AsiaEdge Droplet M2", "AsiaEdge", "Singapura (SG)", "Instance seimbang untuk web & worker", [340000, 8, 3, 120, 5, 25]),
    ("A17", "PacificCloud SG-Plus", "PacificCloud", "Singapura (SG)", "Bandwidth besar untuk media & CDN origin", [295000, 4, 3, 120, 8, 28]),
    ("A18", "EuroBox VPS Value 4G", "EuroBox", "Frankfurt (DE)", "VPS Eropa harga miring spesifikasi besar", [135000, 4, 2, 100, 10, 165]),
    ("A19", "EuroBox VPS Mega 8G", "EuroBox", "Frankfurt (DE)", "RAM & storage besar biaya rendah", [210000, 8, 4, 200, 12, 168]),
    ("A20", "EuroBox VPS Ultra 16G", "EuroBox", "Nuremberg (DE)", "Resource besar untuk batch processing", [350000, 16, 6, 300, 15, 172]),
    ("A21", "NordicHost Cloud S4", "NordicHost", "Helsinki (FI)", "Server hemat energi dengan storage luas", [150000, 4, 2, 120, 10, 185]),
    ("A22", "NordicHost Cloud M8", "NordicHost", "Helsinki (FI)", "Kapasitas tinggi untuk sistem non-realtime", [260000, 8, 4, 240, 12, 188]),
    ("A23", "WestCoast VPS Basic", "WestCoast", "Los Angeles (US)", "Server US Barat dengan bandwidth besar", [175000, 4, 2, 80, 6, 175]),
    ("A24", "WestCoast VPS Pro", "WestCoast", "Los Angeles (US)", "Paket menengah US Barat", [320000, 8, 4, 160, 10, 178]),
    ("A25", "TokyoNode Compute 4G", "TokyoNode", "Tokyo (JP)", "Alternatif Asia Timur dengan latensi sedang", [250000, 4, 2, 80, 5, 78]),
]


def sql_escape(val: str) -> str:
    return val.replace("'", "''")


def init_database() -> None:
    os.makedirs(DB_PATH.parent, exist_ok=True)
    os.makedirs(CSV_PATH.parent, exist_ok=True)

    schema_sql = SCHEMA_PATH.read_text(encoding="utf-8")

    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON;")
    conn.executescript(schema_sql)

    seed_lines = [
        "-- ============================================================================",
        "-- Dataset Awal (Seed SQL) - 25 Alternatif Cloud VPS & 6 Kriteria MAUT",
        "-- Catatan: Data simulasi terstruktur mengacu pada rentang spesifikasi pasar.",
        "-- ============================================================================",
        "",
        "PRAGMA foreign_keys = ON;",
        "",
    ]

    # Insert Kriteria
    kriteria_ids = []
    for kode, nama, satuan, atribut, bobot in KRITERIA_DATA:
        cur = conn.execute(
            "INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES (?, ?, ?, ?, ?)",
            (kode, nama, satuan, atribut, bobot),
        )
        kriteria_ids.append(cur.lastrowid)
        seed_lines.append(
            f"INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES "
            f"('{sql_escape(kode)}', '{sql_escape(nama)}', '{sql_escape(satuan)}', '{atribut}', {bobot});"
        )

    seed_lines.append("")

    # Insert Alternatif & Penilaian
    csv_rows = []
    json_records = []

    for kode, nama, provider, region, ket, nilai_list in ALTERNATIF_DATA:
        cur = conn.execute(
            "INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES (?, ?, ?, ?, ?)",
            (kode, nama, provider, region, ket),
        )
        alt_id = cur.lastrowid
        seed_lines.append(
            f"INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES "
            f"('{sql_escape(kode)}', '{sql_escape(nama)}', '{sql_escape(provider)}', '{sql_escape(region)}', '{sql_escape(ket)}');"
        )

        record = {
            "kode": kode,
            "nama": nama,
            "provider": provider,
            "region": region,
            "keterangan": ket,
        }
        for idx, val in enumerate(nilai_list):
            kid = kriteria_ids[idx]
            kkode = KRITERIA_DATA[idx][0]
            conn.execute(
                "INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) VALUES (?, ?, ?)",
                (alt_id, kid, val),
            )
            seed_lines.append(
                f"INSERT INTO penilaian (alternatif_id, kriteria_id, nilai) "
                f"SELECT a.id, k.id, {val} FROM alternatif a, kriteria k "
                f"WHERE a.kode = '{sql_escape(kode)}' AND k.kode = '{kkode}';"
            )
            record[kkode] = val

        csv_rows.append(record)
        json_records.append(record)

    conn.commit()

    # Jalankan perhitungan MAUT awal dan simpan hasilnya
    hasil = proses_dan_simpan_maut(conn)
    conn.close()

    seed_sql = "\n".join(seed_lines) + "\n"
    SEED_PATH.write_text(seed_sql, encoding="utf-8")
    FULL_SQL_PATH.write_text(schema_sql + "\n" + seed_sql, encoding="utf-8")

    # Tulis CSV
    fieldnames = ["kode", "nama", "provider", "region", "keterangan", "C1", "C2", "C3", "C4", "C5", "C6"]
    with open(CSV_PATH, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(csv_rows)

    # Tulis JSON
    payload = {
        "judul": "Dataset Simulasi Pemilihan Layanan Cloud VPS Terbaik (Metode MAUT)",
        "sumber": "Data simulasi terstruktur berbasis spesifikasi standar pasar layanan Cloud VPS komersial (bukan hasil survei lapangan langsung).",
        "kriteria": [
            {"kode": k[0], "nama": k[1], "satuan": k[2], "atribut": k[3], "bobot": k[4]}
            for k in KRITERIA_DATA
        ],
        "alternatif": json_records,
    }
    JSON_PATH.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")

    print(f"Database berhasil diinisialisasi di: {DB_PATH}")
    print(f"Total Alternatif: {len(ALTERNATIF_DATA)}, Total Kriteria: {len(KRITERIA_DATA)}")
    print("Top 5 Peringkat Awal MAUT:")
    for h in hasil["hasil"][:5]:
        print(f"  #{h['peringkat']} [{h['kode']}] {h['nama']} ({h['region']}) -> V = {h['nilai_preferensi']:.6f} ({h['status_rekomendasi']})")


if __name__ == "__main__":
    init_database()
