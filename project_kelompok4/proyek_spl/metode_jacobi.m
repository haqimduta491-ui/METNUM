function [x, info] = metode_jacobi(A, b, tol, maxit)
% METODE_JACOBI  x_i^(k+1) = ( b_i - sum_{j~=i} a_ij x_j^(k) ) / a_ii
% Berhenti jika ||x^(k+1) - x^(k)||_inf < tol.
if nargin < 3, tol   = 1e-10; end
if nargin < 4, maxit = 1000;  end

n = length(b);
b = b(:);

D = abs(diag(A));
S = sum(abs(A), 2) - D;
info.dominan = all(D > S);

x = zeros(n,1);
riwayat   = zeros(maxit, 1);
x_riwayat = zeros(n, maxit);
iter = 0;
for k = 1:maxit
    xbaru = zeros(n,1);
    for i = 1:n
        j = [1:i-1, i+1:n];
        xbaru(i) = (b(i) - A(i,j) * x(j)) / A(i,i);
    end
    galat = norm(xbaru - x, inf);
    riwayat(k) = galat;
    x_riwayat(:,k) = xbaru;
    x = xbaru;
    iter = k;
    if galat < tol, break; end
end

info.iterasi   = iter;
info.riwayat   = riwayat(1:iter);
info.x_riwayat = x_riwayat(:, 1:iter);
info.konvergen = riwayat(iter) < tol;
end
