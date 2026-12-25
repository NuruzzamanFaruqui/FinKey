function fig6_failsafe(RES)
%FIG6_FAILSAFE  Fig. 6: (a) key removal, (b) halt-time distribution,
%   (c) bank throughput and latency, tiered vs session powering.
C = fk_style();
P = RES.P;  E5 = RES.E5;  E6 = RES.E6;
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.dblW 2.1], 'Color', 'w');
tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
% (a)
ax = nexttile(tl);  hold(ax, 'on');
tu = (E5.trace.t - E5.trace.tr) * 1e6;
yyaxis(ax, 'left');
plot(ax, tu, E5.trace.V, '-', 'Color', C.fk, 'LineWidth', 1);
yline(ax, P.Vgood, '--', 'Color', C.grey, 'LineWidth', 0.6);
ylabel(ax, 'V_{pin} (V)');  ylim(ax, [2.7 3.45]);
ax.YAxis(1).Color = C.fk;
yyaxis(ax, 'right');
stairs(ax, tu, double(E5.trace.pg), '-', 'Color', C.good, 'LineWidth', 1.2);
ylim(ax, [-0.1 1.25]);  yticks(ax, [0 1]);  yticklabels(ax, {'OFF', 'ON'});
ylabel(ax, 'Fin Domain power-good');
ax.YAxis(2).Color = C.good;
xline(ax, 0, '-', 'Color', C.bad, 'LineWidth', 0.8);
text(ax, 4, 1.15, 'key pulled', 'Color', C.bad, 'FontSize', 6.5);
xlim(ax, [-40 150]);
xlabel(ax, 'Time from removal (\mus)');
title(ax, '(a) Power-good falls at removal', 'FontWeight', 'normal');
% (b)
ax = nexttile(tl);  hold(ax, 'on');
histogram(ax, E5.halt_us, 40, 'FaceColor', C.fk, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
xlabel(ax, 'Time to halt (\mus)');  ylabel(ax, 'Trials');
st = E5.halt_stats_us;
text(ax, 0.97, 0.95, {sprintf('median %.1f \\mus', st(2)), sprintf('max %.1f \\mus', st(4)), ...
    sprintf('tags after removal: %d / %d', E5.tags_after_removal, E5.protocol_trials)}, ...
    'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontSize', 6.5);
text(ax, 15, 500, 'test load on', 'FontSize', 6, 'HorizontalAlignment', 'center', 'Color', C.grey);
text(ax, 55, 500, 'test load off', 'FontSize', 6, 'HorizontalAlignment', 'center', 'Color', C.grey);
ylim(ax, [0 780]);
title(ax, sprintf('(b) %s removals', num2str(numel(E5.halt_us))), 'FontWeight', 'normal');
% (c) latency by payment class
ax = nexttile(tl);  hold(ax, 'on');
r = E6.rates * 60;                                   % offered per hour
plot(ax, r, 1e3 * E6.session.mean_latency_s, '-o', 'Color', C.good, 'MarkerSize', 3, 'MarkerFaceColor', C.good);
plot(ax, r, 1e3 * E6.tiered.mean_latency_s, '--s', 'Color', C.fk, 'MarkerSize', 3, 'MarkerFaceColor', C.fk);
plot(ax, r, 1e3 * E6.tiered.mean_latency_high_s, '-^', 'Color', C.b1, 'MarkerSize', 3, 'MarkerFaceColor', C.b1);
set(ax, 'XScale', 'log', 'YScale', 'log');
xlim(ax, [min(r) max(r)]);  ylim(ax, [0.5 1e7]);
xticks(ax, [1e3 1e4 1e5 1e6]);
xlabel(ax, 'Offered payments per hour');  ylabel(ax, 'Mean latency at bank (ms)');
legend(ax, {'session powering, all', 'tiered, normal', 'tiered, high value'}, ...
    'Location', 'northwest', 'Box', 'off', 'FontSize', 6);

title(ax, '(c) Bank-side latency', 'FontWeight', 'normal');
ax.YGrid = 'on';  ax.GridAlpha = 0.12;
fk_save(f, 'fig6_failsafe');
end
