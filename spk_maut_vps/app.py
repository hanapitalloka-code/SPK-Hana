"""
Aplikasi Web Sistem Pendukung Keputusan (SPK) Metode MAUT
Kasus: Pemilihan Layanan Cloud VPS Terbaik untuk Deployment Aplikasi Web
Mahasiswa: Hana Shafawani Pitaloka (NIM: 231011450370) - Kelas 06TPLM002
"""

from __future__ import annotations

import csv
import io
import json
import sqlite3
from pathlib import Path
from typing import Dict

import uvicorn
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import HTMLResponse, JSONResponse, StreamingResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from pydantic import BaseModel, Field

from maut_engine import proses_dan_simpan_maut

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "database" / "spk_maut_vps.db"

app = FastAPI(title="SPK MAUT Cloud VPS - Hana Shafawani Pitaloka")
app.mount("/static", StaticFiles(directory=str(BASE_DIR / "static")), name="static")
templates = Jinja2Templates(directory=str(BASE_DIR / "templates"))


def get_db() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


# ----------------------------------------------------------------------------
# Model Pydantic untuk Validasi API
# ----------------------------------------------------------------------------

class AlternatifPayload(BaseModel):
    kode: str = Field(..., min_length=1, max_length=10)
    nama: str = Field(..., min_length=1, max_length=120)
    provider: str = Field(..., min_length=1, max_length=80)
    region: str = Field(..., min_length=1, max_length=60)
    keterangan: str = ""


class KriteriaPayload(BaseModel):
    kode: str = Field(..., min_length=1, max_length=10)
    nama: str = Field(..., min_length=1, max_length=100)
    satuan: str = Field(..., min_length=1, max_length=30)
    atribut: str = Field(..., pattern="^(Benefit|Cost)$")
    bobot: float = Field(..., ge=0.0, le=1.0)


class PenilaianPayload(BaseModel):
    nilai: Dict[str, float]


# ----------------------------------------------------------------------------
# Helper Pengambilan Data Terstruktur
# ----------------------------------------------------------------------------

def ambil_ringkasan_data(conn: sqlite3.Connection) -> dict:
    alternatif_list = [
        dict(r)
        for r in conn.execute(
            "SELECT id, kode, nama, provider, region, keterangan FROM alternatif ORDER BY kode ASC"
        ).fetchall()
    ]
    kriteria_list = [
        dict(r)
        for r in conn.execute(
            "SELECT id, kode, nama, satuan, atribut, bobot FROM kriteria ORDER BY kode ASC"
        ).fetchall()
    ]
    penilaian_rows = conn.execute(
        "SELECT alternatif_id, kriteria_id, nilai FROM penilaian"
    ).fetchall()

    nilai_map: Dict[int, Dict[int, float]] = {}
    for row in penilaian_rows:
        nilai_map.setdefault(int(row["alternatif_id"]), {})[int(row["kriteria_id"])] = float(row["nilai"])

    matriks = []
    for alt in alternatif_list:
        matriks.append({
            "alternatif": alt,
            "nilai": nilai_map.get(int(alt["id"]), {}),
        })

    min_max = {}
    for k in kriteria_list:
        kid = int(k["id"])
        vals = [nilai_map.get(int(a["id"]), {}).get(kid, 0.0) for a in alternatif_list]
        min_max[kid] = {
            "min": min(vals) if vals else 0.0,
            "max": max(vals) if vals else 0.0,
        }

    hasil_list = [
        dict(r)
        for r in conn.execute(
            """
            SELECT h.alternatif_id, a.kode, a.nama, a.provider, a.region,
                   h.nilai_preferensi, h.peringkat, h.status_rekomendasi, h.tanggal_hitung
            FROM hasil_maut h
            JOIN alternatif a ON a.id = h.alternatif_id
            ORDER BY h.peringkat ASC
            """
        ).fetchall()
    ]

    total_bobot = round(sum(float(k["bobot"]) for k in kriteria_list), 6)
    bobot_valid = abs(total_bobot - 1.0) < 1e-4
    tanggal_hitung = hasil_list[0]["tanggal_hitung"] if hasil_list else None
    terbaik = hasil_list[0] if hasil_list else None

    return {
        "alternatif_list": alternatif_list,
        "kriteria_list": kriteria_list,
        "matriks": matriks,
        "min_max": min_max,
        "hasil_list": hasil_list,
        "total_bobot": total_bobot,
        "bobot_valid": bobot_valid,
        "tanggal_hitung": tanggal_hitung,
        "terbaik": terbaik,
    }


# ----------------------------------------------------------------------------
# Rute Halaman Web (HTML)
# ----------------------------------------------------------------------------

@app.get("/", response_class=HTMLResponse)
def halaman_dashboard(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="dashboard.html",
        context={
            "active_page": "dashboard",
            "page_title": "Dashboard Utama",
            "page_subtitle": "Ringkasan Sistem Pendukung Keputusan Pemilihan Cloud VPS (MAUT)",
            "total_alternatif": len(data["alternatif_list"]),
            "total_kriteria": len(data["kriteria_list"]),
            "total_bobot": data["total_bobot"],
            "bobot_valid": data["bobot_valid"],
            "tanggal_hitung": data["tanggal_hitung"],
            "terbaik": data["terbaik"],
            "top10": data["hasil_list"][:10],
            "kriteria_list": data["kriteria_list"],
        },
    )


@app.get("/alternatif", response_class=HTMLResponse)
def halaman_alternatif(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="alternatif.html",
        context={
            "active_page": "alternatif",
            "page_title": "Data Alternatif",
            "page_subtitle": "Manajemen kandidat paket layanan Cloud VPS",
            "alternatif_list": data["alternatif_list"],
        },
    )


@app.get("/kriteria", response_class=HTMLResponse)
def halaman_kriteria(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="kriteria.html",
        context={
            "active_page": "kriteria",
            "page_title": "Data Kriteria & Bobot",
            "page_subtitle": "Pengaturan kriteria, bobot preferensi, dan atribut Benefit/Cost",
            "kriteria_list": data["kriteria_list"],
            "total_bobot": data["total_bobot"],
            "bobot_valid": data["bobot_valid"],
        },
    )


@app.get("/penilaian", response_class=HTMLResponse)
def halaman_penilaian(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="penilaian.html",
        context={
            "active_page": "penilaian",
            "page_title": "Data Penilaian",
            "page_subtitle": "Input dan pembaruan nilai setiap alternatif pada masing-masing kriteria",
            "kriteria_list": data["kriteria_list"],
            "matriks": data["matriks"],
        },
    )


@app.get("/matriks", response_class=HTMLResponse)
def halaman_matriks(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="matriks.html",
        context={
            "active_page": "matriks",
            "page_title": "Matriks Keputusan",
            "page_subtitle": "Representasi matriks keputusan X_ij beserta nilai minimum dan maksimum",
            "kriteria_list": data["kriteria_list"],
            "matriks": data["matriks"],
            "min_max": data["min_max"],
        },
    )


@app.get("/perhitungan", response_class=HTMLResponse)
def halaman_perhitungan(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
        detail_db = conn.execute(
            "SELECT alternatif_id, kriteria_id, nilai_utilitas, nilai_terbobot FROM detail_perhitungan"
        ).fetchall()

    detail_map: Dict[int, Dict[int, dict]] = {}
    for row in detail_db:
        detail_map.setdefault(int(row["alternatif_id"]), {})[int(row["kriteria_id"])] = {
            "utilitas": float(row["nilai_utilitas"]),
            "terbobot": float(row["nilai_terbobot"]),
        }

    pref_map = {int(h["alternatif_id"]): float(h["nilai_preferensi"]) for h in data["hasil_list"]}
    detail_rows = []
    for alt in data["alternatif_list"]:
        aid = int(alt["id"])
        detail_rows.append({
            "alternatif": alt,
            "detail": detail_map.get(aid, {}),
            "preferensi": pref_map.get(aid, 0.0),
        })

    return templates.TemplateResponse(
        request=request,
        name="perhitungan.html",
        context={
            "active_page": "perhitungan",
            "page_title": "Perhitungan Metode MAUT",
            "page_subtitle": "Normalisasi utilitas marginal, nilai berbobot, dan nilai preferensi akhir",
            "kriteria_list": data["kriteria_list"],
            "detail_rows": detail_rows,
            "hasil_list": data["hasil_list"],
        },
    )


@app.get("/peringkat", response_class=HTMLResponse)
def halaman_peringkat(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="peringkat.html",
        context={
            "active_page": "peringkat",
            "page_title": "Hasil Perangkingan",
            "page_subtitle": "Urutan peringkat paket Cloud VPS terbaik berdasarkan skor akhir MAUT",
            "hasil_list": data["hasil_list"],
            "terbaik": data["terbaik"],
        },
    )


@app.get("/laporan", response_class=HTMLResponse)
def halaman_laporan(request: Request):
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    return templates.TemplateResponse(
        request=request,
        name="laporan.html",
        context={
            "active_page": "laporan",
            "page_title": "Laporan Hasil SPK",
            "page_subtitle": "Cetak dan ekspor hasil keputusan metode MAUT",
            "kriteria_list": data["kriteria_list"],
            "hasil_list": data["hasil_list"],
            "terbaik": data["terbaik"],
            "tanggal_hitung": data["tanggal_hitung"],
        },
    )


# ----------------------------------------------------------------------------
# REST API Endpoint (CRUD & Proses Perhitungan MAUT)
# ----------------------------------------------------------------------------

@app.post("/api/hitung-maut")
def api_hitung_maut():
    with get_db() as conn:
        hasil = proses_dan_simpan_maut(conn)
    return {
        "status": "ok",
        "message": "Perhitungan metode MAUT berhasil diproses dan disimpan ke database.",
        "total_alternatif": len(hasil["hasil"]),
        "terbaik": hasil["hasil"][0] if hasil["hasil"] else None,
        "tanggal_hitung": hasil.get("tanggal_hitung"),
    }


@app.post("/api/alternatif")
def api_tambah_alternatif(payload: AlternatifPayload):
    with get_db() as conn:
        try:
            cur = conn.execute(
                "INSERT INTO alternatif (kode, nama, provider, region, keterangan) VALUES (?, ?, ?, ?, ?)",
                (payload.kode, payload.nama, payload.provider, payload.region, payload.keterangan),
            )
            alt_id = cur.lastrowid
            kriteria_ids = [r["id"] for r in conn.execute("SELECT id FROM kriteria").fetchall()]
            for kid in kriteria_ids:
                conn.execute(
                    "INSERT OR IGNORE INTO penilaian (alternatif_id, kriteria_id, nilai) VALUES (?, ?, 0)",
                    (alt_id, kid),
                )
            conn.commit()
            proses_dan_simpan_maut(conn)
        except sqlite3.IntegrityError:
            raise HTTPException(status_code=400, detail=f"Kode alternatif '{payload.kode}' sudah terdaftar.")
    return {"status": "ok", "id": alt_id}


@app.put("/api/alternatif/{alt_id}")
def api_edit_alternatif(alt_id: int, payload: AlternatifPayload):
    with get_db() as conn:
        try:
            cur = conn.execute(
                """
                UPDATE alternatif
                SET kode = ?, nama = ?, provider = ?, region = ?, keterangan = ?
                WHERE id = ?
                """,
                (payload.kode, payload.nama, payload.provider, payload.region, payload.keterangan, alt_id),
            )
            if cur.rowcount == 0:
                raise HTTPException(status_code=404, detail="Alternatif tidak ditemukan.")
            conn.commit()
            proses_dan_simpan_maut(conn)
        except sqlite3.IntegrityError:
            raise HTTPException(status_code=400, detail=f"Kode alternatif '{payload.kode}' sudah digunakan.")
    return {"status": "ok"}


@app.delete("/api/alternatif/{alt_id}")
def api_hapus_alternatif(alt_id: int):
    with get_db() as conn:
        cur = conn.execute("DELETE FROM alternatif WHERE id = ?", (alt_id,))
        if cur.rowcount == 0:
            raise HTTPException(status_code=404, detail="Alternatif tidak ditemukan.")
        conn.commit()
        proses_dan_simpan_maut(conn)
    return {"status": "ok"}


@app.post("/api/kriteria")
def api_tambah_kriteria(payload: KriteriaPayload):
    with get_db() as conn:
        try:
            cur = conn.execute(
                "INSERT INTO kriteria (kode, nama, satuan, atribut, bobot) VALUES (?, ?, ?, ?, ?)",
                (payload.kode, payload.nama, payload.satuan, payload.atribut, payload.bobot),
            )
            kid = cur.lastrowid
            alt_ids = [r["id"] for r in conn.execute("SELECT id FROM alternatif").fetchall()]
            for aid in alt_ids:
                conn.execute(
                    "INSERT OR IGNORE INTO penilaian (alternatif_id, kriteria_id, nilai) VALUES (?, ?, 0)",
                    (aid, kid),
                )
            conn.commit()
            proses_dan_simpan_maut(conn)
        except sqlite3.IntegrityError:
            raise HTTPException(status_code=400, detail=f"Kode kriteria '{payload.kode}' sudah terdaftar.")
    return {"status": "ok", "id": kid}


@app.put("/api/kriteria/{krit_id}")
def api_edit_kriteria(krit_id: int, payload: KriteriaPayload):
    with get_db() as conn:
        try:
            cur = conn.execute(
                """
                UPDATE kriteria
                SET kode = ?, nama = ?, satuan = ?, atribut = ?, bobot = ?
                WHERE id = ?
                """,
                (payload.kode, payload.nama, payload.satuan, payload.atribut, payload.bobot, krit_id),
            )
            if cur.rowcount == 0:
                raise HTTPException(status_code=404, detail="Kriteria tidak ditemukan.")
            conn.commit()
            proses_dan_simpan_maut(conn)
        except sqlite3.IntegrityError:
            raise HTTPException(status_code=400, detail=f"Kode kriteria '{payload.kode}' sudah digunakan.")
    return {"status": "ok"}


@app.delete("/api/kriteria/{krit_id}")
def api_hapus_kriteria(krit_id: int):
    with get_db() as conn:
        cur = conn.execute("DELETE FROM kriteria WHERE id = ?", (krit_id,))
        if cur.rowcount == 0:
            raise HTTPException(status_code=404, detail="Kriteria tidak ditemukan.")
        conn.commit()
        proses_dan_simpan_maut(conn)
    return {"status": "ok"}


@app.post("/api/kriteria/normalisasi-bobot")
def api_normalisasi_bobot():
    with get_db() as conn:
        rows = conn.execute("SELECT id, bobot FROM kriteria ORDER BY kode ASC").fetchall()
        total = sum(float(r["bobot"]) for r in rows)
        if total <= 0:
            raise HTTPException(status_code=400, detail="Total bobot harus lebih besar dari 0.")
        for r in rows:
            bobot_baru = round(float(r["bobot"]) / total, 4)
            conn.execute("UPDATE kriteria SET bobot = ? WHERE id = ?", (bobot_baru, r["id"]))
        conn.commit()
        proses_dan_simpan_maut(conn)
    return {"status": "ok"}


@app.put("/api/penilaian/{alt_id}")
def api_simpan_penilaian(alt_id: int, payload: PenilaianPayload):
    with get_db() as conn:
        exists = conn.execute("SELECT id FROM alternatif WHERE id = ?", (alt_id,)).fetchone()
        if not exists:
            raise HTTPException(status_code=404, detail="Alternatif tidak ditemukan.")
        for kid_str, val in payload.nilai.items():
            conn.execute(
                """
                INSERT INTO penilaian (alternatif_id, kriteria_id, nilai)
                VALUES (?, ?, ?)
                ON CONFLICT(alternatif_id, kriteria_id) DO UPDATE SET nilai = excluded.nilai
                """,
                (alt_id, int(kid_str), float(val)),
            )
        conn.commit()
        proses_dan_simpan_maut(conn)
    return {"status": "ok"}


@app.get("/api/ekspor/csv")
def api_ekspor_csv():
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)

    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(["Peringkat", "Kode", "Nama Paket VPS", "Provider", "Region", "Nilai Preferensi V(x)", "Status Rekomendasi"])
    for h in data["hasil_list"]:
        writer.writerow([
            h["peringkat"],
            h["kode"],
            h["nama"],
            h["provider"],
            h["region"],
            f"{h['nilai_preferensi']:.6f}",
            h["status_rekomendasi"],
        ])

    output.seek(0)
    return StreamingResponse(
        iter([output.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": "attachment; filename=hasil_perangkingan_maut_vps.csv"},
    )


@app.get("/api/ekspor/json")
def api_ekspor_json():
    with get_db() as conn:
        data = ambil_ringkasan_data(conn)
    payload = {
        "mahasiswa": {
            "nama": "Hana Shafawani Pitaloka",
            "nim": "231011450370",
            "kelas": "06TPLM002",
            "metode": "MAUT",
        },
        "kriteria": data["kriteria_list"],
        "hasil_perangkingan": data["hasil_list"],
    }
    return JSONResponse(
        content=payload,
        headers={"Content-Disposition": "attachment; filename=hasil_perangkingan_maut_vps.json"},
    )


if __name__ == "__main__":
    uvicorn.run("app:app", host="127.0.0.1", port=8000, reload=False)
