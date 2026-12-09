function fig4_attacks(RES)
%FIG4_ATTACKS  Fig. 4: unauthorized commit rate by attacker level.
C = fk_style();
S = RES.E1.finkey;
names = {'A1 Replay', 'A2 Forger', 'A3 Predictor', 'A4 Malware', 'A5 Injector', 'A6 Omniscient'};
nL = 6;
[fkR, fkU] = deal(zeros(1, nL));
for k = 1:nL
    if k == 5, n = RES.E4.n_attack; s = RES.E4.pass_attack;
    else, n = S(k).n; s = S(k).s; end
    fkR(k) = s / n;  fkU(k) = 1 - 0.05 ^ (1 / n);
end
B1 = RES.E1.B1;  B2 = RES.E1.B2;
b1 = [rate(B1.A1) rate(B1.A2) NaN rate(B1.A4) 1 rate(B1.A6)];
b2 = [rate(B2.A1) rate(B2.A2) rate(B2.A3) rate(B2.A4) 1 rate(B2.A6)];
b1U = [ub(B1.A1) ub(B1.A2) NaN ub(B1.A4) NaN ub(B1.A6)];
b2U = [ub(B2.A1) ub(B2.A2) ub(B2.A3) ub(B2.A4) NaN ub(B2.A6)];

f = figure('Units', 'inches', 'Position', [0.5 0.5 C.colW 2.6], 'Color', 'w');
ax = axes(f, 'Position', [0.17 0.31 0.80 0.50]);  hold(ax, 'on');
set(ax, 'YScale', 'log');
floorY = 1e-9;
w = 0.25;  x = 1:nL;
series = {b1, b2, fkR};  ubs = {b1U, b2U, fkU};  cols = {C.b1, C.b2, C.fk};
off = [-w 0 w];
for s = 1:3
    r = series{s};  u = ubs{s};
    for k = 1:nL
        xk = x(k) + off(s);
        if isnan(r(k))
            text(ax, xk, 3e-9, 'n/a', 'FontSize', 5.5, 'Color', C.grey, 'HorizontalAlignment', 'left', 'Rotation', 90);
        elseif r(k) > 0
            if k == 5 && s < 3
                % no physical check exists in B1/B2: passes by design, not simulated
                patch(ax, xk + w / 2 * [-0.9 0.9 0.9 -0.9], [floorY floorY r(k) r(k)], 'w', ...
                    'EdgeColor', cols{s}, 'LineWidth', 0.9, 'LineStyle', '--');
            else
                patch(ax, xk + w / 2 * [-0.9 0.9 0.9 -0.9], [floorY floorY r(k) r(k)], cols{s}, 'EdgeColor', 'none');
            end
        else
            % zero observed: plot the 95% upper bound as an open marker
            plot(ax, xk, u(k), 'o', 'MarkerEdgeColor', cols{s}, 'MarkerFaceColor', 'w', 'MarkerSize', 4, 'LineWidth', 1);
            plot(ax, [xk xk], [floorY u(k)], ':', 'Color', cols{s}, 'LineWidth', 0.8);
        end
    end
end
ylim(ax, [floorY 3]);
xlim(ax, [0.4 nL + 0.6]);
xticks(ax, x);  xticklabels(ax, names);  xtickangle(ax, 30);
yticks(ax, 10 .^ (-9:0));
yticklabels(ax, {'10^{-9}', '', '10^{-7}', '', '10^{-5}', '', '10^{-3}', '', '10^{-1}', '1'});
ylabel(ax, 'Unauthorized commit rate');
h(1) = patch(ax, NaN, NaN, C.b1, 'EdgeColor', 'none');
h(2) = patch(ax, NaN, NaN, C.b2, 'EdgeColor', 'none');
h(3) = patch(ax, NaN, NaN, C.fk, 'EdgeColor', 'none');
h(4) = plot(ax, NaN, NaN, 'o', 'MarkerEdgeColor', 'k', 'MarkerFaceColor', 'w', 'MarkerSize', 4);
lg = legend(ax, h, {'B1 static key', 'B2 rolling code', 'FinKey', '0 observed (95% UB)'}, ...
    'NumColumns', 2, 'Box', 'off');
lg.Position = [0.17 0.84 0.80 0.12];
text(ax, 5, 2.2, 'dashed: no check', 'FontSize', 5.3, 'Color', C.grey, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
ax.YGrid = 'on';  ax.GridAlpha = 0.12;  ax.YMinorGrid = 'off';
fk_save(f, 'fig4_attacks');
end

function r = rate(v), r = v(2) / v(1); end
function u = ub(v)
if v(2) == 0, u = 1 - 0.05 ^ (1 / v(1)); else, u = NaN; end
end
