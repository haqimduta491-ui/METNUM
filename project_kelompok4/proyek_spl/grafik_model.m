function grafik_model(label, aktual, fit, r2, ks, fileout)
% GRAFIK_MODEL  (kiri) total bulanan data vs kurva kuadratik, (kanan) R^2 tiap model.
nb = numel(aktual);
figure(1); clf;

subplot(1,2,1);
plot(1:nb, aktual, 'ko-', 'LineWidth', 1.5, 'MarkerSize', 7); hold on;
plot(1:nb, fit,    's--', 'LineWidth', 1.5, 'MarkerSize', 6);
set(gca, 'XTick', 1:nb, 'XTickLabel', label, 'XLim', [0.7 nb+0.3]);
grid on;
xlabel('Bulan'); ylabel('Total pelayanan (U+TU)');
title('Total bulanan: data vs kurva kuadratik');
legend('Data', 'Model kuadratik (identik di M1-M5)', 'Location', 'northeast');

subplot(1,2,2);
bar(r2);
lab = cell(1, numel(ks));
for i = 1:numel(ks), lab{i} = sprintf('M%d (k=%d)', i, ks(i)); end
set(gca, 'XTick', 1:numel(ks), 'XTickLabel', lab, 'YLim', [0 1.05]);
grid on;
ylabel('R^2 (pada skala pengamatan masing-masing)');
title('Kecocokan model');

try, print(gcf, fileout, '-dpng'); catch, end
end
