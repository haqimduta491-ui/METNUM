# Proyek SPL - Pengujian Berkala Kendaraan Bermotor Kota Surakarta

## Isi folder
| Berkas | Fungsi |
|---|---|
| `data_mentah/` | Berkas rekap bulanan asli (Mei-Agustus 2023) |
| `siapkan_data.py` | Membaca rekap, memvalidasi, membentuk model M1-M5, menghitung solusi acuan eksak |
| `data_olah/` | Hasil `siapkan_data.py` (sudah terisi untuk 4 bulan) |
| `main.m` | Program utama (Octave/MATLAB) |
| `metode_gauss.m`, `metode_lu.m`, `metode_jacobi.m` | Tiga metode (kode kalian, tidak diubah) |
| `muat_model.m`, `baca_baris.m`, `ukur_waktu.m` | Fungsi bantu |
| `uji_skala.m` | Uji Hilbert terskala (Gauss, LU) dan sistem dominan diagonal n = 10..150 (Gauss, LU, Jacobi) |
| `grafik_model.m`, `grafik_skala.m` | Grafik (disimpan sebagai PNG) |

## Cara menjalankan
1. (Opsional, hanya jika data bulan ditambah) `pip install pandas numpy openpyxl xlrd` lalu `python siapkan_data.py`.
2. Buka Octave/MATLAB di folder ini, ketik `main`.

## Model (SPL = X'X b = X'y)
| Model | Respons y | Parameter | Ukuran SPL |
|---|---|---|---|
| M1 | total bulanan | 1, t, t^2 | 3 x 3 |
| M2 | per bulan x jenis | M1 + 5 dummy jenis | 8 x 8 |
| M3 | per bulan x jenis x umur | M2 + 2 dummy umur | 10 x 10 |
| M4 | per bulan x jenis x umur x golongan berat | M3 + 4 dummy golongan | 14 x 14 |
| M5 | sama dengan M4 | M4 + 20 interaksi jenis x golongan | 34 x 34 |

Acuan dummy: jenis = M. Barang, umur = 5 tahun ke bawah, golongan = S/D 3500. Waktu t dipusatkan.
Sel (jenis, umur) yang tidak muncul pada suatu bulan diisi 0 (asumsi: tidak ada pelayanan).

## Catatan penting
- Total fit bulanan M1-M5 identik. Ini bukan bug: pada rancangan seimbang, jumlah nilai fit per bulan
  adalah proyeksi total bulanan ke {1, t, t^2}. Model besar menjelaskan komposisi (jenis, umur, golongan), bukan tren.
- Jacobi konvergen pada M1 (124 iterasi) tetapi diverge pada M2-M5 (jari-jari spektral > 1, matriks tidak
  dominan diagonal). Pada uji dominan diagonal n = 10..150, Jacobi konvergen dalam sekitar 20 iterasi.
- Penambahan interaksi jenis x umur membuat X'X singular (rank 43 dari 44), sehingga tidak dimasukkan.
