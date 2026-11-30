% MAIN.M  Proyek SPL - Metode Numerik
%   Regresi pelayanan pengujian berkala kendaraan bermotor Kota Surakarta,
%   diselesaikan dengan SPL berukuran 3x3 sampai 34x34 (persamaan normal X'X b = X'y).
%   Metode: Gauss (partial pivoting), Dekomposisi LU (Doolittle), Jacobi.
% Prasyarat: jalankan  python siapkan_data.py  (sekali) agar folder data_olah/ terisi.
% Jalankan di Octave/MATLAB:  >> main
clc; clear; close all;

folder = fileparts(mfilename('fullpath'));
if isempty(folder), folder = pwd; end
addpath(folder);
rehash;
dataDir = fullfile(folder, 'data_olah');

perlu = {'metode_gauss','metode_lu','metode_jacobi','muat_model','baca_baris', ...
         'ukur_waktu','uji_skala','grafik_model','grafik_skala'};
for i = 1:numel(perlu)
    if exist(perlu{i}) ~= 2
        error('File %s.m TIDAK ditemukan. Folder dicari: %s', perlu{i}, folder);
    end
end
if exist(dataDir, 'dir') ~= 7
    error('Folder data_olah/ belum ada. Jalankan dulu: python siapkan_data.py');
end

modelList   = 1:5;
tampil_koef = [1 3 5];       % model yang koefisiennya dicetak
nrep_langsung = 300;         % pengulangan ukur waktu Gauss & LU
nrep_iteratif = 10;          % pengulangan ukur waktu Jacobi
tol = 1e-10;                 % toleransi Jacobi
nama_m = {'Gauss', 'LU', 'Jacobi'};

label = baca_baris(fullfile(dataDir, 'bulan_label.txt'));
nb = numel(label);
fprintf('==================================================\n');
fprintf(' DATA: %d bulan -> %s\n', nb, strjoin(label, ', '));
fprintf('==================================================\n');

nm = numel(modelList);
ks = zeros(1, nm);  r2 = zeros(1, nm);  rmse = zeros(1, nm);
kond = zeros(1, nm); GR = zeros(nm, 3);  WK = zeros(nm, 3);  IT = zeros(nm, 3);  KV = false(nm, 3);
fit1 = [];  aktual = [];

for q = 1:nm
    kk = modelList(q);
    M = muat_model(dataDir, kk);
    A = M.X' * M.X;                  % persamaan normal
    b = M.X' * M.y;
    k = size(A, 1);
    ks(q) = k;  kond(q) = cond(A);

    D  = diag(diag(A));
    rJ  = max(abs(eig(D \ (D - A))));                 % jari-jari spektral Jacobi (konvergen jika < 1)
    dom = all(abs(diag(A)) > sum(abs(A), 2) - abs(diag(A)));

    fprintf('\n--------------------------------------------------\n');
    fprintf(' MODEL M%d : %d pengamatan, SPL %d x %d\n', kk, size(M.X,1), k, k);
    fprintf('--------------------------------------------------\n');
    fprintf('cond(A) = %.4e | dominan diagonal: %d | jari-jari spektral Jacobi = %.4f\n', kond(q), dom, rJ);

    % ---- penyelesaian ----
    [xg, ~]  = metode_gauss(A, b);
    [xl, ~]  = metode_lu(A, b);
    [xj, ij] = metode_jacobi(A, b, tol, 1000);
    X = [xg xl xj];
    KV(q,:) = [true true ij.konvergen];
    IT(q,:) = [0 0 ij.iterasi];

    % ---- waktu ----
    f = {@() metode_gauss(A,b), @() metode_lu(A,b), @() metode_jacobi(A,b,tol,1000)};
    sd = zeros(1,3);
    for m = 1:3
        if m <= 2, nrep = nrep_langsung; else nrep = nrep_iteratif; end
        [WK(q,m), sd(m)] = ukur_waktu(f{m}, nrep);
    end

    % ---- galat & residual ----
    rr = zeros(1,3);
    for m = 1:3
        GR(q,m) = norm(X(:,m) - M.xref) / norm(M.xref);
        rr(m)   = norm(b - A*X(:,m)) / norm(b);
    end

    fprintf('%-8s %13s %14s %8s %12s %10s\n', 'Metode', 'Galat relatif', 'Resid. relatif', 'Iterasi', 'Waktu (ms)', '+- sd');
    for m = 1:3
        if KV(q,m)
            fprintf('%-8s %13.3e %14.3e %8d %12.4f %10.4f\n', nama_m{m}, GR(q,m), rr(m), IT(q,m), WK(q,m)*1e3, sd(m)*1e3);
        else
            fprintf('%-8s %13s %14s %8d %12.4f %10.4f   <- TIDAK KONVERGEN\n', nama_m{m}, '-', '-', IT(q,m), WK(q,m)*1e3, sd(m)*1e3);
            GR(q,m) = NaN;
        end
    end

    % ---- kecocokan model (memakai solusi Gauss) ----
    yh   = M.X * xg;
    sse  = sum((M.y - yh).^2);
    sst  = sum((M.y - mean(M.y)).^2);
    r2(q) = 1 - sse/sst;
    rmse(q) = sqrt(sse / numel(M.y));
    fprintf('R^2 = %.4f | RMSE = %.4f (satuan pelayanan)\n', r2(q), rmse(q));

    ft = zeros(nb,1);  at = zeros(nb,1);
    for m = 1:nb
        ft(m) = sum(yh(M.bulan == m-1));
        at(m) = sum(M.y(M.bulan == m-1));
    end
    if q == 1, fit1 = ft; aktual = at; end

    if any(tampil_koef == kk)
        fprintf('\nKoefisien M%d (Gauss vs acuan eksak):\n', kk);
        fprintf('%-40s %16s %16s\n', 'Koefisien', 'Gauss', 'Acuan');
        for i = 1:k
            fprintf('%-40s %16.6f %16.6f\n', M.nama{i}, xg(i), M.xref(i));
        end
    end
end

% ================= RINGKASAN SEMUA MODEL =================
fprintf('\n==================================================\n');
fprintf('        RINGKASAN: GALAT RELATIF TIAP MODEL\n');
fprintf('==================================================\n');
fprintf('%-6s %4s %11s %7s', 'Model', 'k', 'cond(A)', 'R^2');
for m = 1:3, fprintf(' %14s', nama_m{m}); end
fprintf('\n');
for q = 1:nm
    fprintf('M%-5d %4d %11.3e %7.4f', modelList(q), ks(q), kond(q), r2(q));
    for m = 1:3
        if KV(q,m), fprintf(' %14.3e', GR(q,m)); else fprintf(' %14s', 'tdk konvergen'); end
    end
    fprintf('\n');
end
fprintf('\nR^2 antar-model tidak sebanding langsung: respons berbeda (total bulanan, per jenis, per umur, per golongan berat).\n');

% ================= UJI TAMBAHAN: SISTEM LEBIH BESAR / KONDISI BURUK =================
fprintf('\n==================================================\n');
fprintf('  UJI TAMBAHAN (a): MATRIKS HILBERT TERSKALA (acuan eksak = 1)\n');
fprintf('==================================================\n');
[H, R] = uji_skala(tol);
fprintf('%-4s %12s %14s %14s\n', 'n', 'cond(A)', 'Gauss', 'LU');
for q = 1:numel(H.n)
    fprintf('%-4d %12.3e %14.3e %14.3e\n', H.n(q), H.cond(q), H.galat(q,:));
end

fprintf('\n==================================================\n');
fprintf('  UJI TAMBAHAN (b): SISTEM DOMINAN DIAGONAL n = 10..150\n');
fprintf('==================================================\n');
fprintf('Galat relatif:\n%-5s %10s', 'n', 'cond(A)');
for m = 1:3, fprintf(' %14s', nama_m{m}); end
fprintf('\n');
for q = 1:numel(R.n)
    fprintf('%-5d %10.2f', R.n(q), R.cond(q));
    fprintf(' %14.3e', R.galat(q,:)); fprintf('\n');
end
fprintf('\nWaktu komputasi rata-rata (ms):\n%-5s', 'n');
for m = 1:3, fprintf(' %14s', nama_m{m}); end
fprintf('\n');
for q = 1:numel(R.n)
    fprintf('%-5d', R.n(q)); fprintf(' %14.3f', R.waktu(q,:)*1e3); fprintf('\n');
end
fprintf('\nIterasi Jacobi:\n');
for q = 1:numel(R.n), fprintf('n = %-4d : %d iterasi\n', R.n(q), R.iter(q)); end

% ================= GRAFIK =================
grafik_model(label, aktual, fit1, r2, ks, fullfile(folder, 'grafik_model.png'));
grafik_skala(H, R, fullfile(folder, 'grafik_skala.png'));
fprintf('\nGrafik: Figure 1 (grafik_model.png) dan Figure 2 (grafik_skala.png)\n');
