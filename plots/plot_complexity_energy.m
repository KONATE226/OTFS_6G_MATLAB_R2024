function fig = plot_complexity_energy(T, titleText, outBase)
%PLOT_COMPLEXITY_ENERGY Plot complexity and energy estimates.
% Purpose:
%   Generate a two-panel figure: operations/symbol (left) and
%   energy/bit (right), grouped bar, multicolor by system, log scale,
%   with value labels above each bar.
% Inputs:
%   T - complexity table or standard S9 table. Must contain either
%       'system' or 'waveform' column, plus 'complexity_ops_per_symbol'
%       and (optionally) 'energy_per_bit_J'.
%   titleText - plot title (used as sgtitle).
%   outBase - output path without extension, optional.
% Outputs:
%   fig - MATLAB figure handle.
% Assumptions:
%   Table contains waveform/system and complexity_ops_per_symbol;
%   energy_per_bit_J is optional (right panel is skipped if absent).
% Dependencies:
%   MATLAB plotting functions only.

if nargin < 2, titleText = 'Complexity and energy'; end
if nargin < 3, outBase = ''; end

if any(strcmp(T.Properties.VariableNames, 'system'))
    labels = string(T.system);
else
    labels = string(T.waveform);
end
ops = T.complexity_ops_per_symbol;
hasEnergy = any(strcmp(T.Properties.VariableNames, 'energy_per_bit_J')) ...
            && ~all(isnan(T.energy_per_bit_J));
if hasEnergy
    energy = T.energy_per_bit_J * 1e12; % J -> pJ for readability
end

% ── Couleur fixe par système (OTFS=vert, OFDM=bleu, SC=rouge) ────────────
nBars = numel(labels);
colors = zeros(nBars, 3);
for i = 1:nBars
    lab = labels(i);
    if contains(lab, "LMMSE")
        colors(i,:) = [0.05 0.45 0.15];   % vert foncé
    elseif contains(lab, "MP")
        colors(i,:) = [0.13 0.65 0.30];   % vert clair
    elseif contains(lab, "OFDM")
        colors(i,:) = [0.00 0.20 0.80];   % bleu
    elseif contains(lab, "SC")
        colors(i,:) = [0.80 0.05 0.05];   % rouge
    else
        colors(i,:) = [0.5 0.5 0.5];      % gris par défaut
    end
end

% ── Création de la figure ──────────────────────────────────────────────
% IMPORTANT : 'Visible','on' + renderer 'painters' évite les exports noirs
% qui surviennent parfois avec 'Visible','off' sur certaines configs
% Windows/OpenGL. La figure n'apparaît pas à l'écran dans un script batch,
% mais elle est visible si la fonction est appelée depuis la console MATLAB.

fig = figure('Visible', 'on', 'Position', [100 100 1300 480], ...
             'Color', 'w', 'Renderer', 'painters');

% ── Panneau 1 : complexité ────────────────────────────────────────────────
if hasEnergy, ax1 = subplot(1,2,1); else, ax1 = axes(fig); end
b1 = bar(ax1, ops, 'FaceColor', 'flat');
b1.CData = colors;
set(ax1, 'XTickLabel', cellstr(labels), 'YScale', 'log', 'FontSize', 11, ...
         'Color', 'w');
ylim(ax1, [10^floor(log10(min(ops))-0.5), 10^ceil(log10(max(ops))+0.5)]);
ylabel(ax1, 'Opérations / symbole');
title(ax1, 'Complexité de détection', 'FontSize', 13, 'FontWeight', 'bold');
grid(ax1, 'on'); box(ax1, 'on');
for i = 1:nBars
    text(ax1, i, ops(i)*1.3, num2str(round(ops(i))), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 10);
end

% ── Panneau 2 : énergie  ───────────────────────────────────
if hasEnergy
    ax2 = subplot(1,2,2);
    b2 = bar(ax2, energy, 'FaceColor', 'flat');
    b2.CData = colors;
    set(ax2, 'XTickLabel', cellstr(labels), 'YScale', 'log', 'FontSize', 11, ...
             'Color', 'w');
    ylim(ax2, [10^floor(log10(min(energy))-0.5), 10^ceil(log10(max(energy))+0.5)]);
    ylabel(ax2, 'E_b (pJ / bit)');
    title(ax2, 'Énergie par bit', 'FontSize', 13, 'FontWeight', 'bold');
    grid(ax2, 'on'); box(ax2, 'on');
    for i = 1:nBars
        text(ax2, i, energy(i)*1.3, num2str(round(energy(i))), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 10);
    end
end

sgtitle(fig, titleText, 'Interpreter', 'none', 'FontSize', 14, 'FontWeight', 'bold');

% Force le rendu complet avant export (corrige les exports noirs/vides)
drawnow;

outBase = string(outBase);
if strlength(outBase) > 0
    savefig(fig, outBase + ".fig");
    exportgraphics(fig, outBase + ".png", 'Resolution', 300, ...
                   'BackgroundColor', 'white');
end

% Masquer la figure après export si on ne veut pas l'afficher à l'écran
set(fig, 'Visible', 'off');
end
