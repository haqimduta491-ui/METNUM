function [x, info] = metode_gauss(A, b)
% METODE_GAUSS  Eliminasi Gauss dengan partial pivoting + substitusi mundur.
n = length(b);
Aug = [A b(:)];            % matriks augmented

% --- Eliminasi maju ---
for k = 1:n-1
    [~, p] = max(abs(Aug(k:n, k)));   % pivot terbesar
    p = p + k - 1;
    if p ~= k
        Aug([k p], :) = Aug([p k], :);
    end
    if abs(Aug(k,k)) < eps
        error('Pivot nol: matriks singular.');
    end
    for i = k+1:n
        m = Aug(i,k) / Aug(k,k);
        Aug(i, k:end) = Aug(i, k:end) - m * Aug(k, k:end);
    end
end

% --- Substitusi mundur ---
x = zeros(n,1);
for i = n:-1:1
    x(i) = (Aug(i,end) - Aug(i,i+1:n) * x(i+1:n)) / Aug(i,i);
end

info.augmented = Aug;
info.iterasi   = 0;
end
