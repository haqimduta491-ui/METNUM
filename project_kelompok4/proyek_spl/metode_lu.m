function [x, info] = metode_lu(A, b)
% METODE_LU  Dekomposisi LU (Doolittle) dengan partial pivoting: P*A = L*U.
%   L*y = P*b  (substitusi maju)
%   U*x = y    (substitusi mundur)
n = length(b);
U = A;
L = eye(n);
P = eye(n);

for k = 1:n-1
    [~, p] = max(abs(U(k:n, k)));
    p = p + k - 1;
    if p ~= k
        U([k p], :)     = U([p k], :);
        P([k p], :)     = P([p k], :);
        L([k p], 1:k-1) = L([p k], 1:k-1);
    end
    if abs(U(k,k)) < eps
        error('Pivot nol: matriks singular.');
    end
    for i = k+1:n
        L(i,k) = U(i,k) / U(k,k);
        U(i,:) = U(i,:) - L(i,k) * U(k,:);
    end
end

pb = P * b(:);

% Substitusi maju: L y = P b
y = zeros(n,1);
for i = 1:n
    y(i) = pb(i) - L(i,1:i-1) * y(1:i-1);
end

% Substitusi mundur: U x = y
x = zeros(n,1);
for i = n:-1:1
    x(i) = (y(i) - U(i,i+1:n) * x(i+1:n)) / U(i,i);
end

info.L = L;  info.U = U;  info.P = P;  info.y = y;
info.iterasi = 0;
end
