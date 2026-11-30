"""
siapkan_data.py
Menyiapkan data untuk proyek SPL (Metode Numerik) dari rekap pengujian berkala
kendaraan bermotor Kota Surakarta (Dinas Perhubungan, SoloData).

Cara pakai:
    1. Taruh semua berkas rekap bulanan (.xls / .xlsx) di folder  data_mentah/
    2. Jalankan:  python siapkan_data.py
    3. Hasil ada di folder data_olah/, lalu jalankan main.m di Octave/MATLAB.

Kebutuhan: pandas, numpy, openpyxl (untuk .xlsx), xlrd (untuk .xls lama).
    pip install pandas numpy openpyxl xlrd
"""
import glob, os, re, sys
from fractions import Fraction
import numpy as np
import pandas as pd

FOLDER_MENTAH = "data_mentah"
FOLDER_OLAH = "data_olah"
BULAN = {"januari": 1, "februari": 2, "maret": 3, "april": 4, "mei": 5, "juni": 6,
         "juli": 7, "agustus": 8, "september": 9, "oktober": 10, "november": 11,
         "desember": 12}
NAMA_BULAN = {v: k.capitalize() for k, v in BULAN.items()}
GOL = ["S/D 3500", "3500-6000", "6001-9000", "9001-12000", ">12001"]


def angka(x):
    return int(float(str(x).replace(",", "").strip()))


def baca_rekap(path):
    """Membaca satu berkas rekap bulanan. Mengembalikan (tahun, bulan, baris, total)."""
    df = pd.read_excel(path, header=None, dtype=str)
    judul = " ".join(str(x) for x in df.iloc[0].dropna())
    m = re.search(r"BULAN\s*:\s*([A-Za-z]+)\s+(\d{4})", judul)
    if not m or m.group(1).lower() not in BULAN:
        raise ValueError(f"{path}: judul bulan tidak terbaca -> {judul!r}")
    bulan, tahun = BULAN[m.group(1).lower()], int(m.group(2))

    baris, grand, total, jenis = [], {}, None, None
    for _, r in df.iterrows():
        a = None if pd.isna(r[0]) else str(r[0]).strip()
        if a is None or a in ("No",) or a.startswith("BULAN"):
            continue
        lain = r.iloc[1:].notna().any()
        if a.upper().replace(" ", "") == "TOTAL":
            total = angka(r[16]); continue
        if a == "Grand Total":
            grand[jenis] = angka(r[16]); continue
        if a.isdigit():                         # baris data per umur
            sel = [angka(r[c]) for c in range(4, 14)]   # 5 golongan x (U, TU)
            baris.append(dict(jenis=jenis, umur=str(r[2]).strip(),
                              per_gol=[sel[2*g] + sel[2*g+1] for g in range(5)],
                              jumlah=angka(r[16])))
        elif not lain:                          # baris judul jenis kendaraan
            jenis = a
    return tahun, bulan, baris, grand, total


def validasi(nama, baris, grand, total):
    ok = True
    for b in baris:
        if sum(b["per_gol"]) != b["jumlah"]:
            print(f"  [!] {nama}: {b['jenis']} {b['umur']}: jumlah golongan != kolom U+TU"); ok = False
    for j, g in grand.items():
        s = sum(b["jumlah"] for b in baris if b["jenis"] == j)
        if s != g:
            print(f"  [!] {nama}: {j}: jumlah baris umur ({s}) != Grand Total ({g})"); ok = False
    if sum(grand.values()) != total:
        print(f"  [!] {nama}: jumlah Grand Total ({sum(grand.values())}) != T O T A L ({total})"); ok = False
    return ok


def main():
    berkas = sorted(glob.glob(os.path.join(FOLDER_MENTAH, "*.xls*")))
    if not berkas:
        sys.exit(f"Tidak ada berkas di {FOLDER_MENTAH}/")
    data = {}
    print("=== VALIDASI BERKAS ===")
    for f in berkas:
        thn, bln, baris, grand, total = baca_rekap(f)
        ok = validasi(os.path.basename(f), baris, grand, total)
        print(f"{os.path.basename(f):14s} {NAMA_BULAN[bln]:10s} {thn}  total={total:5d}  "
              f"baris={len(baris):2d}  validasi={'OK' if ok else 'GAGAL'}")
        if not ok:
            sys.exit("Perbaiki berkas yang gagal validasi dahulu.")
        data[(thn, bln)] = (baris, total)
    kunci = sorted(data)
    kal = [t * 12 + b for t, b in kunci]
    if len(set(kal)) != len(kal):
        sys.exit("Ada bulan ganda.")
    celah = [kal[i+1] - kal[i] for i in range(len(kal)-1)]
    if any(c != 1 for c in celah):
        print(f"[!] Peringatan: bulan tidak berurutan (selisih {celah}). "
              "Indeks waktu tetap memakai jarak bulan sebenarnya.")
    idx = np.array([k - kal[0] for k in kal], dtype=float)
    tpus = idx - idx.mean()                       # waktu dipusatkan
    nb = len(kunci)

    # ---------- daftar sel: (jenis, umur) yang pernah tercatat ----------
    urut_jenis = ["M. BARANG", "M. PENUMPANG", "M. BIS", "K. KHUSUS", "K. TEMPELAN", "TRACKTOR HEAD"]
    urut_umur = ["5 Tahun Kebawah", "6 - 10 Tahun", "Diatas 10 Tahun"]
    pasangan = sorted({(b["jenis"], b["umur"]) for k in kunci for b in data[k][0]},
                      key=lambda p: (urut_jenis.index(p[0]), urut_umur.index(p[1])))
    sel = {}                                     # (bulan_i, jenis, umur) -> list 5 golongan
    for i, k in enumerate(kunci):
        for b in data[k][0]:
            sel[(i, b["jenis"], b["umur"])] = b["per_gol"]
    tercatat = sum(1 for i in range(nb) for p in pasangan if (i, *p) in sel)
    print(f"\nKombinasi (jenis, umur) tercatat: {len(pasangan)} | sel terisi: {tercatat} dari {nb*len(pasangan)}"
          f" (sisanya diisi 0: tidak ada pelayanan pada kombinasi itu bulan tersebut)")

    # ---------- tabel panjang: bulan x jenis x umur x golongan ----------
    panjang = []
    for i in range(nb):
        for (j, u) in pasangan:
            v = sel.get((i, j, u), [0]*5)
            for g in range(5):
                panjang.append((i, j, u, g, v[g]))
    os.makedirs(FOLDER_OLAH, exist_ok=True)
    pd.DataFrame([(kunci[i][0], kunci[i][1], j, u, GOL[g], y) for i, j, u, g, y in panjang],
                 columns=["tahun", "bulan", "jenis", "umur", "golongan_berat", "jumlah_UTU"]
                 ).to_csv(os.path.join(FOLDER_OLAH, "data_pengujian.csv"), index=False)
    with open(os.path.join(FOLDER_OLAH, "bulan_label.txt"), "w") as f:
        f.write("\n".join(f"{NAMA_BULAN[b]} {t}" for t, b in kunci) + "\n")

    # ---------- rancangan model M1..M5 ----------
    J = urut_jenis[1:]                           # acuan: M. BARANG
    U = urut_umur[1:]                            # acuan: 5 Tahun Kebawah
    def bangun(level, interaksi=False):
        """level: 'bulan' | 'jenis' | 'umur' | 'gol'. Mengembalikan (bulan_idx, X, y, nama)."""
        from collections import defaultdict
        agg = defaultdict(int)
        for i, j, u, g, y in panjang:
            kunci_agg = {"bulan": (i,), "jenis": (i, j), "umur": (i, j, u), "gol": (i, j, u, g)}[level]
            agg[kunci_agg] += y
        nama = ["konstanta", "t", "t^2"]
        if level != "bulan": nama += [f"jenis:{x}" for x in J]
        if level in ("umur", "gol"): nama += [f"umur:{x}" for x in U]
        if level == "gol": nama += [f"gol:{GOL[g]}" for g in range(1, 5)]
        if interaksi: nama += [f"jenis*gol:{x}|{GOL[g]}" for x in J for g in range(1, 5)]
        bl, X, y = [], [], []
        for kk in sorted(agg):
            i = kk[0]; t = tpus[i]
            row = [1.0, t, t*t]
            if level != "bulan": row += [1.0 if kk[1] == x else 0.0 for x in J]
            if level in ("umur", "gol"): row += [1.0 if kk[2] == x else 0.0 for x in U]
            if level == "gol": row += [1.0 if kk[3] == g else 0.0 for g in range(1, 5)]
            if interaksi: row += [1.0 if (kk[1] == x and kk[3] == g) else 0.0 for x in J for g in range(1, 5)]
            bl.append(i); X.append(row); y.append(float(agg[kk]))
        return np.array(bl, float), np.array(X), np.array(y), nama

    spesifikasi = {1: ("bulan", False), 2: ("jenis", False), 3: ("umur", False),
                   4: ("gol", False), 5: ("gol", True)}
    print("\n=== MODEL DAN UKURAN SPL ===")
    for mk, (lv, inter) in spesifikasi.items():
        bl, X, y, nama = bangun(lv, inter)
        A, b = X.T @ X, X.T @ y
        # solusi acuan eksak (aritmetika pecahan)
        Af = [[Fraction(float(v)) for v in row] for row in A]
        bf = [Fraction(float(v)) for v in b]
        n = len(bf)
        M = [Af[i][:] + [bf[i]] for i in range(n)]
        for k in range(n):
            p = next(i for i in range(k, n) if M[i][k] != 0)
            M[k], M[p] = M[p], M[k]
            for i in range(k+1, n):
                f = M[i][k] / M[k][k]
                M[i] = [a - f*c for a, c in zip(M[i], M[k])]
        xs = [Fraction(0)] * n
        for i in range(n-1, -1, -1):
            xs[i] = (M[i][n] - sum(M[i][j]*xs[j] for j in range(i+1, n))) / M[i][i]
        xref = np.array([float(v) for v in xs])
        galat_np = np.linalg.norm(np.linalg.solve(A, b) - xref) / np.linalg.norm(xref)
        print(f"M{mk}: obs={len(y):3d}  k={n:2d}  cond(A)={np.linalg.cond(A):.3e}  "
              f"|np.solve - eksak|/|eksak|={galat_np:.1e}")
        np.savetxt(os.path.join(FOLDER_OLAH, f"desain_M{mk}.csv"), np.column_stack([bl, X, y]),
                   delimiter=",", fmt="%.17g")
        np.savetxt(os.path.join(FOLDER_OLAH, f"acuan_M{mk}.csv"), xref, fmt="%.17g")
        with open(os.path.join(FOLDER_OLAH, f"nama_M{mk}.txt"), "w") as f:
            f.write("\n".join(nama) + "\n")
    print(f"\nSelesai. Berkas ditulis ke {FOLDER_OLAH}/")


if __name__ == "__main__":
    main()
