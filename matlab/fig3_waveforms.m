function fig3_waveforms(RES)
%FIG3_WAVEFORMS  Fig. 3: real power vs a copied logic signal on the Fin Pins.
C = fk_style();
P = RES.P;  T = RES.E4.trace;
tm = T.t * 1e3;
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.dblW 4.3], 'Color', 'w');
tl = tiledlayout(f, 5, 2, 'TileSpacing', 'tight', 'Padding', 'compact');
cases = {T.genuine, T.attack};
heads = {'(a) Genuine FinKey (3.3 V, 0.5 A capable)', ...
         '(b) Copied logic signal (3.3 V, 25 mA driver)'};
cols = {C.fk, C.bad};
press = T.press;
for c = 1:2
    G = cases{c};  col = cols{c};
    % row 1: pin voltage
    ax = nexttile(tl, c);  hold(ax, 'on');
    shade(ax, tm, T.testOn, [0 4]);
    plot(ax, tm, G.V, '-', 'Color', col, 'LineWidth', 0.8);
    yline(ax, P.Vgood, '--', 'Color', C.grey, 'LineWidth', 0.6);
    ylim(ax, [0 4]);  ylabel(ax, 'V_{pin} (V)');
    title(ax, heads{c}, 'FontWeight', 'normal');
    if c == 1
        text(ax, 39.5, 1.6, 'dashed: V_{good} = 3.0 V', 'FontSize', 6, 'Color', C.grey, 'HorizontalAlignment', 'right');
    else
        text(ax, 39.5, 0.5, 'shaded: test-load pulses', 'FontSize', 6, 'Color', C.grey, 'HorizontalAlignment', 'right');
    end
    % row 2: test-load current
    ax = nexttile(tl, c + 2);  hold(ax, 'on');
    shade(ax, tm, T.testOn, [0 120]);
    plot(ax, tm, G.I * 1e3, '-', 'Color', col, 'LineWidth', 0.8);
    yline(ax, P.Igood * 1e3, '--', 'Color', C.grey, 'LineWidth', 0.6);
    ylim(ax, [0 120]);  ylabel(ax, 'I_{test} (mA)');
    % row 3: power-good
    ax = nexttile(tl, c + 4);  hold(ax, 'on');
    area(ax, tm, double(G.pg), 'FaceColor', C.good, 'FaceAlpha', 0.35, 'EdgeColor', C.good);
    ylim(ax, [-0.1 1.3]);  yticks(ax, [0 1]);  yticklabels(ax, {'low', 'high'});
    ylabel(ax, 'Power-good');
    if ~any(G.pg)
        text(ax, 20, 0.6, 'never asserts', 'Color', C.bad, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    end
    % row 4: button line
    ax = nexttile(tl, c + 6);  hold(ax, 'on');
    shade(ax, tm, press, [0 4], [0.95 0.93 0.85]);
    plot(ax, tm, G.btnV, '-', 'Color', col, 'LineWidth', 0.8);
    reg = find(diff([0 G.btnReg(:)']) == 1);
    plot(ax, tm(reg), 3.65 * ones(size(reg)), 'v', 'MarkerFaceColor', C.good, 'MarkerEdgeColor', 'none', 'MarkerSize', 4);
    ylim(ax, [0 4]);  ylabel(ax, 'V_{button} (V)');
    if isempty(reg)
        text(ax, 24, 2.6, 'no press registers', 'Color', C.bad, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    else
        text(ax, 39.5, 1.5, '\downarrow press registered', 'FontSize', 6, 'Color', C.good, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');
    end
    % row 5: Fin Domain state
    ax = nexttile(tl, c + 8);  hold(ax, 'on');
    st = domain_state(tm, G, P);
    stairs(ax, tm, st, '-', 'Color', col, 'LineWidth', 1.1);
    ylim(ax, [-0.3 4.3]);  yticks(ax, 0:4);
    yticklabels(ax, {'OFF', 'CHECK', 'READY', 'PATTERN', 'TAGGED'});
    xlabel(ax, 'Time (ms)');
end
for ax = findobj(f, 'Type', 'axes')'
    xlim(ax, [0 40]);
    ax.XGrid = 'off';
end
fk_save(f, 'fig3_waveforms');
end

function shade(ax, tm, on, yl, col)
if nargin < 5, col = [0.92 0.94 0.97]; end
d = diff([0 on(:)' 0]);
s = find(d == 1);  e = find(d == -1) - 1;
for k = 1:numel(s)
    patch(ax, tm([s(k) e(k) e(k) s(k)]), [yl(1) yl(1) yl(2) yl(2)], col, 'EdgeColor', 'none');
end
end

function st = domain_state(tm, G, P) %#ok<INUSD>
% derived Fin Domain state for display: OFF, CHECK (key connected, waiting
% for power-good), READY, PATTERN (presses), TAGGED (all presses registered)
st = zeros(size(tm));
conn = G.conn(:)';
pg = G.pg(:)';
reg = cumsum(diff([0 G.btnReg(:)']) == 1);
st(conn) = 1;
st(pg) = 2;
st(pg & reg >= 1) = 3;
st(pg & reg >= 3) = 4;
end
