function figS_supplement(RES)
%FIGS_SUPPLEMENT  Supplementary figures: (S1) power-good ROC and the pulse
%   voltage distributions, (S2) counter synchronisation under packet loss.
C = fk_style();
E4 = RES.E4;  E8 = RES.E8;  P = RES.P;
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.dblW 2.2], 'Color', 'w');
tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(tl);  hold(ax, 'on');
edges = 0:0.05:3.6;
histogram(ax, E4.minV_attack, edges, 'FaceColor', C.bad, 'EdgeColor', 'none', 'Normalization', 'probability');
histogram(ax, E4.minV_genuine, edges, 'FaceColor', C.fk, 'EdgeColor', 'none', 'Normalization', 'probability');
xline(ax, P.Vgood, '--', 'Color', C.grey);
xlabel(ax, 'Minimum V_{pin} under test load (V)');  ylabel(ax, 'Fraction');
legend(ax, {'copied signals', 'genuine FinKeys'}, 'Location', 'northwest', 'Box', 'off');
ylim(ax, [0 0.32]);
title(ax, '(a) Separation under load', 'FontWeight', 'normal');
ax = nexttile(tl);  hold(ax, 'on');
plot(ax, E4.roc_far, E4.roc_tpr, '-', 'Color', C.fk, 'LineWidth', 1.2);
[~, i] = min(abs(E4.roc_th - P.Vgood));
plot(ax, E4.roc_far(i), E4.roc_tpr(i), 'o', 'MarkerFaceColor', C.fk, 'MarkerEdgeColor', 'none');
text(ax, E4.roc_far(i) + 0.04, E4.roc_tpr(i) - 0.06, sprintf('V_{good}=3.0 V: TPR %.3f, FAR %.0g', ...
    E4.roc_tpr(i), E4.roc_far(i)), 'FontSize', 6.2);
xlabel(ax, 'False accept rate');  ylabel(ax, 'True accept rate');
xlim(ax, [0 1]);  ylim(ax, [0 1.02]);
title(ax, '(b) Power-good ROC', 'FontWeight', 'normal');
ax = nexttile(tl);
D = E8.desync_per_million;  D(D == 0) = 0.5;  % show zeros at the floor
imagesc(ax, log10(D));
colormap(ax, flipud(gray(64)) * 0.85 + 0.15 * [0 0.45 0.74]);
cb = colorbar(ax);  cb.Label.String = 'log_{10} desync per 10^6';
xticks(ax, 1:numel(E8.losses));  xticklabels(ax, compose('%g', 100 * E8.losses));
yticks(ax, 1:numel(E8.windows));  yticklabels(ax, compose('%d', E8.windows));
xlabel(ax, 'Packet loss (%)');  ylabel(ax, 'Window W');
for i2 = 1:size(D, 1)
    for j = 1:size(D, 2)
        v = E8.desync_per_million(i2, j);
        if v == 0
            s = '0';
        elseif v >= 1000
            s = sprintf('%.0fk', v / 1000);
        else
            s = sprintf('%.0f', v);
        end
        if log10(max(v, 0.5)) > 2.5, tc = [1 1 1]; else, tc = [0.1 0.1 0.1]; end
        text(ax, j, i2, s, 'HorizontalAlignment', 'center', 'FontSize', 5.5, 'Color', tc);
    end
end
title(ax, '(c) Counter synchronisation', 'FontWeight', 'normal');
fk_save(f, 'figS_supplement');
end
