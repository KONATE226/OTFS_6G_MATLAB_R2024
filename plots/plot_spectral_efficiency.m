function fig = plot_spectral_efficiency(T, titleText, outBase)
%PLOT_SPECTRAL_EFFICIENCY Plot spectral efficiency values.
% Purpose:
%   Visualize CP/RCP spectral efficiency comparison.
% Inputs:
%   T - table with cp_mode and spectral_efficiency.
%   titleText - plot title.
%   outBase - output path without extension, optional.
% Outputs:
%   fig - MATLAB figure handle.
% Assumptions:
%   T contains cp_mode and spectral_efficiency columns.
% Dependencies:
%   MATLAB plotting functions only.

if nargin < 2, titleText = 'Spectral efficiency'; end
if nargin < 3, outBase = ''; end
modes = unique(string(T.cp_mode), 'stable');
vals = zeros(numel(modes),1);
for i = 1:numel(modes)
    vals(i) = mean(T.spectral_efficiency(string(T.cp_mode)==modes(i)), 'omitnan');
end
fig = figure( ...
    'Visible','on', ...
    'Position',[100 100 700 500], ...
    'Color','w', ...
    'Renderer','painters');

ax = axes(fig);
set(ax,'Color','w');
bar(vals);
set(gca, 'XTickLabel', cellstr(modes));
grid on;
ylabel('bit/s/Hz');
title(titleText, 'Interpreter', 'none');
outBase = string(outBase);
if strlength(outBase) > 0
    savefig(fig, outBase + ".fig");
    exportgraphics(fig, outBase + ".png", 'Resolution', 300);
end
end
