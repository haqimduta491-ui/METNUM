function baris = baca_baris(namafile)
% BACA_BARIS  Membaca berkas teks, satu elemen cell per baris (baris kosong dilewati).
fid = fopen(namafile, 'r');
if fid < 0, error('Berkas tidak ditemukan: %s', namafile); end
baris = {};
s = fgetl(fid);
while ischar(s)
    s = strtrim(s);
    if ~isempty(s), baris{end+1} = s; end
    s = fgetl(fid);
end
fclose(fid);
end
