function fig5_predictor(RES)
%FIG5_PREDICTOR  Fig. 5: deep networks learn the rolling code but not FinKey.
C = fk_style();
E = RES.E3;
f = figure('Units', 'inches', 'Position', [0.5 0.5 C.colW 2.2], 'Color', 'w');
ax = axes(f);  hold(ax, 'on');
sty = {'-', '--'};  mk = {'o', 's'};
models = {'LSTM', 'Transformer'};
h = gobjects(0);  lab = {};
for m = 1:2
    a = E.B2.(models{m}).acc;  e = E.B2.(models{m}).epochs;
    if ~all(isnan(a))
        h(end+1) = plot(ax, e, 100 * a, sty{m}, 'Color', C.b2, 'LineWidth', 1.2, ...
            'Marker', mk{m}, 'MarkerSize', 2.5, 'MarkerFaceColor', C.b2); %#ok<AGROW>
        lab{end+1} = ['B2 rolling code, ' models{m}]; %#ok<AGROW>
    end
end
for m = 1:2
    a = E.FinKey.(models{m}).acc;  e = E.FinKey.(models{m}).epochs;
    if ~all(isnan(a))
        h(end+1) = plot(ax, e, 100 * a, sty{m}, 'Color', C.fk, 'LineWidth', 1.2, ...
            'Marker', mk{m}, 'MarkerSize', 2.5, 'MarkerFaceColor', C.fk); %#ok<AGROW>
        lab{end+1} = ['FinKey, ' models{m}]; %#ok<AGROW>
    end
end
h(end+1) = yline(ax, 100 * E.chance, ':', 'Color', C.grey, 'LineWidth', 1);
lab{end+1} = 'Chance (1/16)';
ylim(ax, [0 105]);
xlabel(ax, 'Training epoch');  ylabel(ax, 'Next-code accuracy (%)');
legend(ax, h, lab, 'Location', 'east', 'Box', 'off');
ax.YGrid = 'on';  ax.GridAlpha = 0.12;
fk_save(f, 'fig5_predictor');
end
