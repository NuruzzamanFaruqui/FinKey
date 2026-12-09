function fk_save(f, name, raster)
%FK_SAVE  Export a figure as PDF and 300 dpi PNG into figures/.
if nargin < 3, raster = false; end
if ~exist('figures', 'dir'), mkdir figures; end
drawnow;
if raster
    exportgraphics(f, fullfile('figures', [name '.pdf']), 'ContentType', 'image', 'Resolution', 600);
else
    exportgraphics(f, fullfile('figures', [name '.pdf']), 'ContentType', 'vector');
end
exportgraphics(f, fullfile('figures', [name '.png']), 'Resolution', 300);
fprintf('saved figures/%s.pdf and .png\n', name);
end
