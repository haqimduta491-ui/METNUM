function grafik_skala(H, R, fileout)
% GRAFIK_SKALA  (kiri) waktu komputasi vs ukuran n, (kanan) galat vs bilangan kondisi (Hilbert).
figure(2); clf;

subplot(1,2,1);
loglog(R.n, R.waktu * 1e3, '-o', 'LineWidth', 1.5); hold on;
loglog(R.n, R.waktu(end,1) * 1e3 * (R.n / R.n(end)).^3, 'k:', 'LineWidth', 1);
grid on;
xlabel('Ukuran sistem n'); ylabel('Waktu komputasi (ms)');
title('Waktu vs ukuran (sistem dominan diagonal)');
legend('Gauss', 'LU', 'Jacobi', 'acuan ~ n^3', 'Location', 'northwest');

subplot(1,2,2);
loglog(H.cond, max(H.galat, 1e-18), '-o', 'LineWidth', 1.5);
grid on;
xlabel('Bilangan kondisi cond(A)'); ylabel('Galat relatif |x - acuan| / |acuan|');
title('Galat vs kondisi (Hilbert terskala, n = 3..12)');
legend('Gauss', 'LU', 'Location', 'northwest');

try, print(gcf, fileout, '-dpng'); catch, end
end
