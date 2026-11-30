function [H, R] = uji_skala(tol)
% UJI_SKALA  Uji tambahan agar perbedaan metode terlihat (sistem 3x3 terlalu kecil).
%
%  (A) Matriks Hilbert terskala bilangan bulat, n = 3..12 (Gauss dan LU).
%      A_ij = L/(i+j-1), L = KPK(1..2n-1)  -> semua elemen bilangan bulat.
%      Dengan x_acuan = [1 1 ... 1]' maka b = A*x_acuan dihitung EKSAK dalam double,
%      jadi solusi acuan eksak diketahui. cond(A) membesar cepat dengan n.
%      (Jacobi tidak diuji di sini: matriks Hilbert tidak dominan diagonal.)
%  (B) Sistem dominan diagonal berukuran n = 10..150 dengan elemen bilangan bulat
%      dan solusi acuan bilangan bulat (b eksak), untuk Gauss, LU, dan Jacobi.
%      Dipakai untuk melihat laju waktu ~ n^3.
metode_langsung = {@metode_gauss, @metode_lu};

% ---------------- (A) Hilbert terskala ----------------
nH = 3:12;
H.n     = nH;
H.cond  = zeros(numel(nH), 1);
H.galat = nan(numel(nH), 2);          % Gauss, LU
for q = 1:numel(nH)
    n = nH(q);
    L = 1;
    for p = 2:2*n-1, L = lcm(L, p); end
    [I, J] = meshgrid(1:n, 1:n);
    A  = L ./ (I + J - 1);
    xt = ones(n, 1);
    b  = A * xt;
    H.cond(q) = cond(A);
    for m = 1:2
        try
            x = metode_langsung{m}(A, b);
            H.galat(q, m) = norm(x - xt) / norm(xt);
        catch
            H.galat(q, m) = NaN;       % gagal (pivot ~ 0)
        end
    end
end

% ---------------- (B) Sistem dominan diagonal ----------------
nR = [10 25 50 100 150];
R.n      = nR;
R.cond   = zeros(numel(nR), 1);
R.galat  = zeros(numel(nR), 3);       % Gauss, LU, Jacobi
R.waktu  = zeros(numel(nR), 3);       % detik (rata-rata)
R.iter   = zeros(numel(nR), 1);       % iterasi Jacobi
for q = 1:numel(nR)
    n = nR(q);
    [I, J] = meshgrid(1:n, 1:n);
    A = mod(3*I.*J + 7*I + 5*J, 19) - 9;
    A(1:n+1:end) = sum(abs(A), 2) + 10;          % dominan diagonal ketat
    xt = mod((1:n)' * 3, 11) + 1;
    b  = A * xt;
    R.cond(q) = cond(A);
    nrep = max(3, round(200 / n));

    for m = 1:2
        f = metode_langsung{m};
        x = f(A, b);
        R.galat(q, m) = norm(x - xt) / norm(xt);
        R.waktu(q, m) = ukur_waktu(@() f(A, b), nrep);
    end
    [xj, ij] = metode_jacobi(A, b, tol, 1000);
    R.galat(q, 3) = norm(xj - xt) / norm(xt);
    R.iter(q)     = ij.iterasi;
    R.waktu(q, 3) = ukur_waktu(@() metode_jacobi(A, b, tol, 1000), nrep);
end
end
