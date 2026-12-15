"""
Modul Mesin Perhitungan Metode MAUT (Multi-Attribute Utility Theory)
--------------------------------------------------------------------
Implementasi algoritma MAUT untuk Sistem Pendukung Keputusan Pemilihan Layanan Cloud VPS.
"""

from __future__ import annotations

import sqlite3
from datetime import datetime
from typing import Any, Dict, List


def hitung_maut_dari_data(
    alternatif_list: List[Dict[str, Any]],
    kriteria_list: List[Dict[str, Any]],
    matriks_nilai: Dict[int, Dict[int, float]],
) -> Dict[str, Any]:
    """
    Menghitung MAUT secara murni (pure function) dari struktur data memori.

    Rumus Normalisasi Utilitas:
      - Benefit : U(x) = (x - x_min) / (x_max - x_min)
      - Cost    : U(x) = (x_max - x) / (x_max - x_min)
      - Jika x_max == x_min, U(x) = 1.0 (mencegah pembagian nol)

    Nilai Preferensi Akhir:
      - V(x_i) = sum(w_j * U_j(x_ij))
    """
    if not alternatif_list or not kriteria_list:
        return {
            "min_max": {},
            "detail": [],
            "hasil": [],
            "total_bobot": 0.0,
        }

    total_bobot = round(sum(float(k["bobot"]) for k in kriteria_list), 6)

    # 1. Tentukan nilai minimum dan maksimum tiap kriteria
    min_max: Dict[int, Dict[str, float]] = {}
    for k in kriteria_list:
        kid = int(k["id"])
        nilai_kolom = [
            float(matriks_nilai.get(int(a["id"]), {}).get(kid, 0.0))
            for a in alternatif_list
        ]
        x_min = min(nilai_kolom) if nilai_kolom else 0.0
        x_max = max(nilai_kolom) if nilai_kolom else 0.0
        min_max[kid] = {
            "min": x_min,
            "max": x_max,
            "rentang": x_max - x_min,
        }

    # 2. Normalisasi utilitas, utilitas berbobot, dan nilai preferensi akhir
    detail_rows: List[Dict[str, Any]] = []
    hasil_sementara: List[Dict[str, Any]] = []

    for a in alternatif_list:
        aid = int(a["id"])
        total_preferensi = 0.0

        for k in kriteria_list:
            kid = int(k["id"])
            bobot = float(k["bobot"])
            atribut = str(k["atribut"]).strip()
            x_val = float(matriks_nilai.get(aid, {}).get(kid, 0.0))
            x_min = min_max[kid]["min"]
            x_max = min_max[kid]["max"]
            rentang = min_max[kid]["rentang"]

            if rentang == 0:
                # Penanganan kondisi nilai maksimum sama dengan minimum agar tidak terjadi pembagian nol
                utilitas = 1.0
            elif atribut == "Benefit":
                utilitas = (x_val - x_min) / rentang
            else:
                # Atribut Cost
                utilitas = (x_max - x_val) / rentang

            terbobot = bobot * utilitas
            total_preferensi += terbobot

            detail_rows.append(
                {
                    "alternatif_id": aid,
                    "kriteria_id": kid,
                    "nilai_asli": x_val,
                    "nilai_min": x_min,
                    "nilai_max": x_max,
                    "nilai_utilitas": round(utilitas, 6),
                    "nilai_terbobot": round(terbobot, 6),
                }
            )

        hasil_sementara.append(
            {
                "alternatif_id": aid,
                "kode": a["kode"],
                "nama": a["nama"],
                "provider": a["provider"],
                "region": a["region"],
                "nilai_preferensi": round(total_preferensi, 6),
            }
        )

    # 3. Urutkan dari nilai preferensi tertinggi ke terendah
    hasil_sementara.sort(key=lambda item: (-item["nilai_preferensi"], item["kode"]))

    for idx, item in enumerate(hasil_sementara, start=1):
        item["peringkat"] = idx
        if idx == 1:
            item["status_rekomendasi"] = "Sangat Direkomendasikan"
        elif idx <= 3:
            item["status_rekomendasi"] = "Direkomendasikan"
        else:
            item["status_rekomendasi"] = "Alternatif"

    return {
        "min_max": min_max,
        "detail": detail_rows,
        "hasil": hasil_sementara,
        "total_bobot": total_bobot,
    }


def proses_dan_simpan_maut(conn: sqlite3.Connection) -> Dict[str, Any]:
    """
    Mengambil data terbaru dari SQLite, menghitung MAUT, lalu menyimpan ke
    tabel `detail_perhitungan` dan `hasil_maut`.
    """
    conn.row_factory = sqlite3.Row
    cur = conn.cursor()

    alternatif_rows = cur.execute(
        "SELECT id, kode, nama, provider, region, keterangan FROM alternatif ORDER BY kode ASC"
    ).fetchall()
    kriteria_rows = cur.execute(
        "SELECT id, kode, nama, satuan, atribut, bobot FROM kriteria ORDER BY kode ASC"
    ).fetchall()
    penilaian_rows = cur.execute(
        "SELECT alternatif_id, kriteria_id, nilai FROM penilaian"
    ).fetchall()

    alternatif_list = [dict(r) for r in alternatif_rows]
    kriteria_list = [dict(r) for r in kriteria_rows]

    matriks_nilai: Dict[int, Dict[int, float]] = {}
    for row in penilaian_rows:
        aid = int(row["alternatif_id"])
        kid = int(row["kriteria_id"])
        matriks_nilai.setdefault(aid, {})[kid] = float(row["nilai"])

    hasil_komputasi = hitung_maut_dari_data(alternatif_list, kriteria_list, matriks_nilai)
    waktu_sekarang = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    cur.execute("DELETE FROM detail_perhitungan")
    cur.execute("DELETE FROM hasil_maut")

    for d in hasil_komputasi["detail"]:
        cur.execute(
            """
            INSERT INTO detail_perhitungan (
                alternatif_id, kriteria_id, nilai_asli, nilai_min,
                nilai_max, nilai_utilitas, nilai_terbobot
            ) VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            (
                d["alternatif_id"],
                d["kriteria_id"],
                d["nilai_asli"],
                d["nilai_min"],
                d["nilai_max"],
                d["nilai_utilitas"],
                d["nilai_terbobot"],
            ),
        )

    for h in hasil_komputasi["hasil"]:
        cur.execute(
            """
            INSERT INTO hasil_maut (
                alternatif_id, nilai_preferensi, peringkat, status_rekomendasi, tanggal_hitung
            ) VALUES (?, ?, ?, ?, ?)
            """,
            (
                h["alternatif_id"],
                h["nilai_preferensi"],
                h["peringkat"],
                h["status_rekomendasi"],
                waktu_sekarang,
            ),
        )

    conn.commit()
    hasil_komputasi["tanggal_hitung"] = waktu_sekarang
    return hasil_komputasi
