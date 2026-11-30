function M = muat_model(dataDir, k)
% MUAT_MODEL  Memuat rancangan model Mk yang dibuat oleh siapkan_data.py.
%   M.bulan : indeks bulan tiap pengamatan (0,1,2,...)
%   M.X     : matriks rancangan (pengamatan x parameter)
%   M.y     : vektor respons (jumlah pelayanan)
%   M.xref  : solusi acuan eksak (aritmetika pecahan)
%   M.nama  : nama tiap koefisien
D = dlmread(fullfile(dataDir, sprintf('desain_M%d.csv', k)), ',');
M.bulan = D(:,1);
M.X     = D(:, 2:end-1);
M.y     = D(:, end);
xr      = dlmread(fullfile(dataDir, sprintf('acuan_M%d.csv', k)));
M.xref  = xr(:);
M.nama  = baca_baris(fullfile(dataDir, sprintf('nama_M%d.txt', k)));
if size(M.X,2) ~= numel(M.xref) || numel(M.nama) ~= numel(M.xref)
    error('Ukuran desain, acuan, dan nama koefisien tidak cocok (M%d).', k);
end
end
