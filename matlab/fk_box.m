function fk_box(ax, x, y, w, h, face, edge, txt, txtCol, fs, weight, curv, lw)
%FK_BOX  Rounded box with centred (multi-line) label, data coordinates.
if nargin < 9 || isempty(txtCol), txtCol = [0.1 0.1 0.1]; end
if nargin < 10 || isempty(fs), fs = 7.5; end
if nargin < 11 || isempty(weight), weight = 'normal'; end
if nargin < 12 || isempty(curv), curv = 0.15; end
if nargin < 13 || isempty(lw), lw = 0.8; end
rectangle(ax, 'Position', [x y w h], 'Curvature', curv, 'FaceColor', face, ...
    'EdgeColor', edge, 'LineWidth', lw);
if iscell(txt) && ~isempty(txt) && startsWith(txt{1}, '\bf')
    txt{1} = [txt{1} '\rm'];
end
if ~isempty(txt)
    text(ax, x + w / 2, y + h / 2, txt, 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', 'Color', txtCol, 'FontSize', fs, ...
        'FontWeight', weight);
end
end
