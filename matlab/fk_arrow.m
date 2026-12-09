function fk_arrow(ax, x1, y1, x2, y2, col, lw, hs, ls)
%FK_ARROW  Draw a 2-D arrow in data coordinates with a filled head.
if nargin < 6 || isempty(col), col = [0.3 0.3 0.3]; end
if nargin < 7 || isempty(lw), lw = 0.9; end
if nargin < 8 || isempty(hs), hs = 0.018; end
if nargin < 9 || isempty(ls), ls = '-'; end
xl = xlim(ax);  yl = ylim(ax);
pos = getpixelposition(ax);
sx = diff(xl) / pos(3);  sy = diff(yl) / pos(4);       % data units per pixel
dx = (x2 - x1) / sx;  dy = (y2 - y1) / sy;
L = hypot(dx, dy);
if L == 0, return; end
ux = dx / L;  uy = dy / L;
h = hs * max(pos(3:4));                                % head length (px)
w = 0.45 * h;
bx = x2 - ux * h * sx;  by = y2 - uy * h * sy;
plot(ax, [x1 bx], [y1 by], ls, 'Color', col, 'LineWidth', lw);
px = [x2, bx - uy * w * sx, bx + uy * w * sx];
py = [y2, by + ux * w * sy, by - ux * w * sy];
patch(ax, px, py, col, 'EdgeColor', 'none');
end
