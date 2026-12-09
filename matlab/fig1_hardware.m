function fig1_hardware()
%FIG1_HARDWARE  Fig. 1: conceptual renders of (a) the FinKey device at a
%   laptop's FinKey port and (b) a processor floorplan with the Fin Domain.
C = fk_style();
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.dblW 3.0], 'Color', 'w');
t = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

% ======================= (a) FinKey device (flat technical illustration) =======================
ax = nexttile(t);  hold(ax, 'on');
axis(ax, 'equal');  axis(ax, 'off');
xlim(ax, [0 104]);  ylim(ax, [-13 80]);
ink = [0.12 0.12 0.14];  lead = [0.4 0.4 0.42];
% laptop edge with FinKey port
rrect(ax, 0, 12, 16, 46, 2.5, [0.80 0.81 0.84], [0.55 0.56 0.6]);
rrect(ax, 0, 12, 16, 3, 1, [0.70 0.71 0.74], 'none');
rrect(ax, 13.2, 29, 2.8, 12, 0.6, [0.08 0.08 0.09], [0.3 0.3 0.3]);
for k = 1:8, rectangle(ax, 'Position', [14.0 29.9 + (k - 1) * 1.35 1.6 0.55], 'FaceColor', [0.85 0.66 0.22], 'EdgeColor', 'none'); end
text(ax, 8, 62, 'Laptop', 'HorizontalAlignment', 'center', 'FontSize', 6.5, 'Color', ink);
leader(ax, 14.6, 28.5, 7, -3, {'FinKey port'}, 'center', lead, ink);
% insertion arrow
fk_arrow(ax, 26.5, 35, 18.5, 35, C.good, 1.4, 0.03);
text(ax, 22.5, 38.5, 'insert', 'HorizontalAlignment', 'center', 'FontSize', 6, 'Color', C.good, 'FontWeight', 'bold');
% connector with 8 gold contacts
rrect(ax, 27, 29, 5, 12, 0.5, [0.78 0.79 0.82], [0.5 0.5 0.55]);
for k = 1:8, rectangle(ax, 'Position', [27.2 29.8 + (k - 1) * 1.35 2.2 0.6], 'FaceColor', [0.85 0.66 0.22], 'EdgeColor', 'none'); end
% key body with soft top highlight and shadow
rrect(ax, 32.8, 13.2, 66, 42, 6, [0.82 0.83 0.86], 'none');
rrect(ax, 32, 14, 66, 42, 6, [0.17 0.19 0.23], [0.06 0.06 0.08]);
rrect(ax, 33.5, 47, 63, 7.5, 4, [0.24 0.26 0.31], 'none');
% trusted display
rrect(ax, 38, 22, 31, 25, 1.5, [0.03 0.07 0.12], [0.35 0.42 0.5]);
text(ax, 40.5, 41.5, 'PAY   $200.00', 'FontName', 'Courier', 'FontSize', 6.3, 'FontWeight', 'bold', 'Color', [0.45 1 0.75]);
text(ax, 40.5, 35.0, 'TO    J. SMITH', 'FontName', 'Courier', 'FontSize', 6.3, 'Color', [0.45 1 0.75]);
text(ax, 40.5, 27.5, 'PRESS 3 1 4 2', 'FontName', 'Courier', 'FontSize', 6.3, 'FontWeight', 'bold', 'Color', [1 0.82 0.35]);
% four power buttons
bxy = [77 41; 89 41; 77 28; 89 28];
for k = 1:4
    disk(ax, bxy(k, 1) + 0.6, bxy(k, 2) - 0.6, 4.6, [0.05 0.05 0.07]);
    disk(ax, bxy(k, 1), bxy(k, 2), 4.6, C.fk);
    disk(ax, bxy(k, 1) - 0.8, bxy(k, 2) + 0.8, 3.2, min(C.fk + 0.12, 1));
    text(ax, bxy(k, 1), bxy(k, 2), num2str(k), 'HorizontalAlignment', 'center', 'FontSize', 7, 'FontWeight', 'bold', 'Color', 'w');
end
disk(ax, 93, 51, 1.2, [0.25 0.95 0.45]);
% internal parts (cut-away strip)
parts = {{'Li-ion', 'cell'}, {'Secure', 'element'}, {'TRNG', 'code pool'}};
px = [36 57.5 79];
for k = 1:3
    rrect(ax, px(k), -8, 19, 11, 1.5, [0.95 0.96 0.98], [0.55 0.58 0.65]);
    text(ax, px(k) + 9.5, -2.5, parts{k}, 'HorizontalAlignment', 'center', 'FontSize', 5.8, 'Color', ink);
    plot(ax, [px(k) + 9.5 px(k) + 9.5], [3 14], ':', 'Color', lead, 'LineWidth', 0.6);
end
% labels
leader(ax, 53.5, 47.2, 50, 70, {'Trusted display'}, 'center', lead, ink);
leader(ax, 83, 46, 86, 64, {'4 power buttons', '(press = power pulse)'}, 'center', lead, ink);
leader(ax, 29.5, 28.5, 24, 9, {'8-pin', 'Fin connector'}, 'center', lead, ink);
title(ax, '(a) FinKey device at a laptop port', 'FontWeight', 'normal');

% ======================= (b) processor floorplan =======================
ax = nexttile(t);  hold(ax, 'on');  axis(ax, 'equal');  axis(ax, 'off');
xlim(ax, [-1 15]);  ylim(ax, [-1 15]);
% package substrate and pads
rectangle(ax, 'Position', [0 0 14 14], 'Curvature', 0.03, 'FaceColor', [0.20 0.36 0.24], 'EdgeColor', 'none');
for k = 0:12
    if k >= 9 && k <= 12, continue; end
    pad(ax, 0.55 + k * 1.0, 13.55, [0.85 0.7 0.3]);     % top
    pad(ax, 0.55 + k * 1.0, 0.45, [0.85 0.7 0.3]);      % bottom
end
for k = 1:12
    pad(ax, 0.45, 0.55 + k * 1.0, [0.85 0.7 0.3]);      % left
end
for k = 0:8
    pad(ax, 13.55, 4.55 + k * 1.0, [0.85 0.7 0.3]);     % right, main I/O
end
% Fin Pins: 8 pads, bottom-right corner, highlighted
finX = [9.55 10.55 11.55 12.55 13.55 13.55 13.55 13.55];
finY = [0.45 0.45 0.45 0.45 0.45 1.55 2.55 3.55];
for k = 1:8
    pad(ax, finX(k), finY(k), C.fk);
end
% die
rectangle(ax, 'Position', [1.5 1.5 11 11], 'Curvature', 0.02, 'FaceColor', [0.62 0.64 0.68], ...
    'EdgeColor', [0.25 0.25 0.28], 'LineWidth', 0.8);
blk = @(x, y, w, h, c, s) fk_box(ax, x, y, w, h, c, [0.25 0.25 0.3], s, [0.08 0.08 0.1], 6.5, 'normal', 0.05, 0.5);
cpu = [0.80 0.84 0.90];
blk(2.0, 8.6, 2.3, 3.4, cpu, {'CPU', 'core 0'});
blk(4.5, 8.6, 2.3, 3.4, cpu, {'CPU', 'core 1'});
blk(2.0, 5.0, 2.3, 3.4, cpu, {'CPU', 'core 2'});
blk(4.5, 5.0, 2.3, 3.4, cpu, {'CPU', 'core 3'});
blk(7.0, 8.6, 5.0, 3.4, [0.86 0.80 0.90], 'GPU');
blk(7.0, 5.0, 2.4, 3.4, [0.90 0.88 0.80], {'L3', 'cache'});
blk(9.6, 6.7, 2.4, 1.7, [0.83 0.90 0.84], 'NPU');
blk(9.6, 5.0, 2.4, 1.5, [0.90 0.85 0.80], 'I/O');
blk(2.0, 2.0, 4.8, 2.7, [0.88 0.88 0.88], {'Memory', 'controller'});
% Fin Domain island with isolation ring
rectangle(ax, 'Position', [7.0 2.0 5.0 2.7], 'Curvature', 0.06, 'FaceColor', [0.84 0.92 1.0], ...
    'EdgeColor', C.fk, 'LineWidth', 1.4);
rectangle(ax, 'Position', [6.8 1.8 5.4 3.1], 'Curvature', 0.08, 'FaceColor', 'none', ...
    'EdgeColor', C.fk, 'LineWidth', 0.8, 'LineStyle', '--');
text(ax, 9.5, 4.25, 'Fin Domain', 'HorizontalAlignment', 'center', ...
    'FontSize', 6.5, 'FontWeight', 'bold', 'Color', [0 0.25 0.5]);
fk_box(ax, 7.15, 2.15, 1.5, 1.5, 'w', C.fk, {'MAC'}, [], 5.5, 'normal', 0.1, 0.5);
fk_box(ax, 8.75, 2.15, 1.5, 1.5, 'w', C.fk, {'PAT'}, [], 5.5, 'normal', 0.1, 0.5);
fk_box(ax, 10.35, 2.15, 1.5, 1.5, 'w', C.fk, {'PG'}, [], 5.5, 'normal', 0.1, 0.5);
% routing from Fin Pins into the Fin Domain
for k = 1:4
    plot(ax, [finX(k) finX(k)], [0.75 1.8], '-', 'Color', C.fk, 'LineWidth', 0.9);
end
for k = 5:8
    plot(ax, [13.25 12.2], [finY(k) finY(k)], '-', 'Color', C.fk, 'LineWidth', 0.9);
end
% callouts
text(ax, 14.4, 2.4, {'8 Fin Pins', '(0 V without', 'a FinKey)'}, 'FontSize', 6.5, 'Color', [0 0.25 0.5], ...
    'HorizontalAlignment', 'left', 'FontWeight', 'bold');
text(ax, 7.0, -1.0, {'Dashed: isolation ring, no path from the main rail.', 'MAC: one-time tag, PAT: press pattern, PG: power-good'}, 'FontSize', 6.3, ...
    'Color', [0 0.25 0.5], 'HorizontalAlignment', 'center');
xlim(ax, [-0.5 18.8]);  ylim(ax, [-2.6 14.4]);
title(ax, '(b) Processor floorplan with the Fin Domain', 'FontWeight', 'normal');

fk_save(f, 'fig1_hardware');
end

% ---------------------------------------------------------------------
function pad(ax, x, y, col)
rectangle(ax, 'Position', [x - 0.32 y - 0.28 0.64 0.56], 'Curvature', 0.2, 'FaceColor', col, 'EdgeColor', 'none');
end

function rrect(ax, x, y, w, h, r, face, edge)
rw = min(1, 2 * r / w);  rh = min(1, 2 * r / h);
rectangle(ax, 'Position', [x y w h], 'Curvature', [rw rh], 'FaceColor', face, 'EdgeColor', edge, 'LineWidth', 0.6);
end

function disk(ax, x, y, r, col)
th = linspace(0, 2 * pi, 60);
patch(ax, x + r * cos(th), y + r * sin(th), col, 'EdgeColor', 'none');
end

function leader(ax, x1, y1, x2, y2, s, ha, lead, ink)
plot(ax, [x1 x2], [y1 y2], '-', 'Color', lead, 'LineWidth', 0.5);
plot(ax, x1, y1, '.', 'Color', lead, 'MarkerSize', 6);
if y2 > y1, va = 'bottom'; else, va = 'top'; end
text(ax, x2, y2, s, 'HorizontalAlignment', ha, 'VerticalAlignment', va, 'FontSize', 6.2, 'Color', ink);
end
