function [rata, sd] = ukur_waktu(f, nrep)
% UKUR_WAKTU  Menjalankan f() sebanyak nrep kali; mengembalikan rata-rata dan simpangan baku (detik).
f();                       % pemanasan (tidak dihitung)
t = zeros(nrep, 1);
for r = 1:nrep
    tic; f(); t(r) = toc;
end
rata = mean(t);
sd   = std(t);
end
