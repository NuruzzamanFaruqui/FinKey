function fig2_architecture()
%FIG2_ARCHITECTURE  Fig. 2: (a) system architecture, (b) protocol sequence.
C = fk_style();
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.dblW 3.6], 'Color', 'w');

% ======================= (a) architecture =======================
ax = axes(f, 'Position', [0.01 0.05 0.44 0.88]);  hold(ax, 'on');
axis(ax, [0 100 0 100]);  axis(ax, 'off');
ink = [0.15 0.15 0.18];  edge = [0.45 0.45 0.5];
acc = C.fk;  accF = [0.86 0.93 1.0];  badF = [1.0 0.90 0.90];
% user side container
rectangle(ax, 'Position', [1 62 98 36], 'Curvature', 0.05, 'EdgeColor', edge, 'LineWidth', 0.6);
text(ax, 3, 95, 'User side', 'FontWeight', 'bold', 'FontSize', 7);
fk_box(ax, 3, 66, 21, 24, accF, acc, {'\bfFinKey', 'own power,', 'buttons,', 'display, codes'}, ink, 5.6, 'normal', 0.12, 1.2);
fk_box(ax, 27.5, 66, 21, 24, 'w', edge, {'\bfFin Pins', '0 V w/o key', 'power-good', 'check'}, ink, 5.6);
fk_box(ax, 52, 66, 21, 24, 'w', edge, {'\bfFin Domain', 'power-gated', 'builds request', 'one-time tag'}, ink, 5.6);
fk_box(ax, 76.5, 66, 21, 24, 'w', edge, {'\bfHost app', 'main CPU', 'untrusted'}, ink, 5.6);
fk_arrow(ax, 24, 78, 27.5, 78, ink, 0.8, 0.02);
fk_arrow(ax, 48.5, 78, 52, 78, ink, 0.8, 0.02);
fk_arrow(ax, 76.5, 78, 73, 78, ink, 0.8, 0.02);
% network + attacker
fk_box(ax, 22, 40, 50, 14, 'w', edge, {'\bfOpen internet', 'fully readable and writable'}, ink, 5.8);
fk_box(ax, 77, 40, 21, 14, badF, C.bad, {'\bfAI attacker', 'no physical', 'access'}, ink, 5.6, 'normal', 0.12, 1.2);
fk_arrow(ax, 77, 47, 72, 47, C.bad, 0.8, 0.02, '--');
fk_arrow(ax, 62.5, 66, 62.5, 54, ink, 0.8, 0.02);
text(ax, 64, 60, 'tagged request', 'FontSize', 6, 'Color', C.grey);
% bank side container
rectangle(ax, 'Position', [1 2 98 32], 'Curvature', 0.05, 'EdgeColor', edge, 'LineWidth', 0.6);
text(ax, 3, 31, 'Bank side', 'FontWeight', 'bold', 'FontSize', 7);
fk_box(ax, 3, 5, 28, 21, accF, acc, {'\bfOfficial FinKey', 'own power,', 'confirms high value'}, ink, 5.6, 'normal', 0.12, 1.2);
fk_box(ax, 36, 5, 28, 21, 'w', edge, {'\bfBank Gate', 'powered only by', 'the official key'}, ink, 5.6);
fk_box(ax, 69, 5, 28, 21, 'w', edge, {'\bfLedger', 'commits payment', 'burns used code'}, ink, 5.6);
fk_arrow(ax, 31, 15.5, 36, 15.5, ink, 0.8, 0.02);
fk_arrow(ax, 64, 15.5, 69, 15.5, ink, 0.8, 0.02);
fk_arrow(ax, 47, 40, 47, 26, ink, 0.8, 0.02);
title(ax, '(a) Architecture: power at both ends', 'FontWeight', 'normal');

% ======================= (b) sequence =======================
ax = axes(f, 'Position', [0.48 0.05 0.51 0.88]);  hold(ax, 'on');
axis(ax, [0 100 0 100]);  axis(ax, 'off');
lanes = [13 31 49 67 85];
names = {'User FinKey', 'Fin Domain', 'Network', 'Bank Gate', 'Official Key'};
fills = {accF, 'w', 'w', 'w', accF};
for k = 1:5
    fk_box(ax, lanes(k) - 8.3, 91, 16.6, 7, fills{k}, edge, names{k}, ink, 5.6, 'bold', 0.2);
    plot(ax, [lanes(k) lanes(k)], [4 91], ':', 'Color', [0.6 0.6 0.65], 'LineWidth', 0.6);
end
steps = { ...
    1, 2, 'insert key: real power on Fin Pins', 'p';
    1, 1, 'password on FinKey', 's';
    2, 1, 'request shown on trusted display', 'd';
    1, 2, 'random presses = power pulses', 'p';
    2, 2, 'tag with one-time code i', 's';
    2, 3, 'tagged packet', 'd';
    3, 4, 'packet (may be copied/altered)', 'd';
    5, 4, 'official key powers the gate', 'p';
    4, 4, 'code i unused? tag valid?', 's';
    5, 5, 'confirm if high', 's';
    4, 1, 'commit, burn code i, confirm', 'd'};
y = 86;  dy = 7.4;
for k = 1:size(steps, 1)
    a = lanes(steps{k, 1});  b = lanes(steps{k, 2});  s = steps{k, 3};  ty = steps{k, 4};
    if ty == 'p', col = C.good; lw = 1.5; else, col = ink; lw = 0.8; end
    if a == b
        if a > 80, sg = -1; ha = 'right'; else, sg = 1; ha = 'left'; end
        plot(ax, a + sg * [0 3.5 3.5 0], y + [0 0 -2.2 -2.2], '-', 'Color', col, 'LineWidth', lw);
        fk_arrow(ax, a + sg * 1.8, y - 2.2, a, y - 2.2, col, lw, 0.012);
        text(ax, a + sg * 4.5, y - 1.1, s, 'FontSize', 5.4, 'Color', ink, 'VerticalAlignment', 'middle', 'HorizontalAlignment', ha);
    else
        fk_arrow(ax, a, y - 1.1, b, y - 1.1, col, lw, 0.014);
        mid = (a + b) / 2;
        text(ax, mid, y + 0.9, s, 'FontSize', 5.4, 'Color', ink, 'HorizontalAlignment', 'center');
    end
    text(ax, 1.5, y - 1.1, sprintf('%d', k), 'FontSize', 6, 'FontWeight', 'bold', 'Color', C.grey);
    y = y - dy;
end
plot(ax, [60 65], [1.2 1.2], '-', 'Color', C.good, 'LineWidth', 1.5);
text(ax, 66, 1.2, 'physical power event', 'FontSize', 5.8, 'Color', ink);
title(ax, '(b) Protocol: 11 steps, 3 physical power events', 'FontWeight', 'normal');
fk_save(f, 'fig2_architecture');
end
