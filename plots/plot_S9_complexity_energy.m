function fig = plot_S9_complexity_energy(T, outBase, includeMP)
%PLOT_S9_COMPLEXITY_ENERGY  Figure S9 : cout de calcul et energie par bit.
%
%  BUT
%    Tracer la figure fig_S9_complexite du memoire a partir de la table de
%    resultats S9. Toutes les valeurs (nombre d'operations, energie par bit)
%    sont LUES DANS LA TABLE. Aucun nombre n'est ecrit en dur : c'est ce qui
%    distingue cette version de l'ancien script plots/plot_S9_complexity_energy.m,
%    qui contenait la ligne [373250, 2160, 60, 180] recopiee a la main — avec
%    au passage une valeur fausse (373250 au lieu de 373248).
%
%  ENTREES
%    T         - table S9 (colonnes waveform, complexity_ops_per_symbol,
%                energy_per_bit_J)
%    outBase   - chemin de sortie SANS extension ; ecrit .png et .fig
%    includeMP - true  : affiche les 4 systemes, dont OTFS-MP
%                false : affiche 3 systemes (OFDM, SC, OTFS-LMMSE)  [DEFAUT]
%
%  CHOIX PAR DEFAUT : includeMP = false
%    Le fichier CSV S9 contient bien quatre lignes, dont OTFS-MP. Mais le
%    detecteur employe pour l'INTEGRALITE des simulations de BER (S1 a S8)
%    est le LMMSE. La ligne OTFS-MP est un cout analytique de reference qui
%    ne correspond a aucune courbe de BER de ce memoire. Elle est donc
%    exclue de la figure par defaut, tout en restant presente dans le CSV
%    publie : les donnees brutes ne sont jamais amputees, seule la
%    representation est restreinte au perimetre effectivement simule.
%
%    Pour produire la version a quatre barres (discussion des perspectives) :
%       plot_S9_complexity_energy(T, outBase, true)
%
%  Dependances : fonctions MATLAB de base.
%  Auteur      : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

if nargin < 2,                        outBase   = '';    end
if nargin < 3 || isempty(includeMP),  includeMP = false; end

%% -- Selection des systemes a afficher ----------------------------------
names = string(T.waveform);
keep  = true(height(T), 1);
if ~includeMP
    keep = ~contains(names, "MP");
end
Tp = T(keep, :);

if isempty(Tp)
    error('plot_S9_complexity_energy:empty', 'Aucun systeme a afficher.');
end

% Ordre d'affichage : cout croissant, pour une lecture immediate
[~, order] = sort(Tp.complexity_ops_per_symbol, 'ascend');
Tp = Tp(order, :);

labels     = string(Tp.waveform);
complexity = Tp.complexity_ops_per_symbol;
energyJ    = Tp.energy_per_bit_J;
energyPJ   = energyJ * 1e12;                 % conversion J -> pJ/bit

% Couleur par systeme, robuste a l'ordre des lignes du CSV
colors = zeros(numel(labels), 3);
for k = 1:numel(labels)
    if     contains(labels(k), "OFDM"),  colors(k,:) = [0.12 0.35 0.75];  % bleu
    elseif contains(labels(k), "SC"),    colors(k,:) = [0.85 0.11 0.11];  % rouge
    elseif contains(labels(k), "MP"),    colors(k,:) = [0.45 0.75 0.35];  % vert clair
    else,                                colors(k,:) = [0.10 0.45 0.15];  % vert fonce
    end
end

%% -- Trace : deux sous-graphiques ---------------------------------------
fig = figure('Visible', 'off', 'Position', [100 100 1200 500], ...
             'Color', 'w', 'Renderer', 'painters');

% --- (a) Cout de calcul -------------------------------------------------
ax1 = subplot(1, 2, 1, 'Parent', fig);
b1 = bar(ax1, complexity, 'FaceColor', 'flat');
b1.CData     = colors;
b1.EdgeColor = [0.15 0.15 0.15];
set(ax1, 'YScale', 'log', 'XTickLabel', cellstr(labels), 'FontSize', 10);
ylim(ax1, [1e1, max(complexity) * 30]);
ylabel(ax1, 'Operations par symbole');
title(ax1, '(a) Cout de calcul de la detection', 'FontSize', 12, 'FontWeight', 'bold');
grid(ax1, 'on'); box(ax1, 'on');
for k = 1:numel(complexity)
    text(ax1, k, complexity(k) * 1.5, sprintf('%d', complexity(k)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end

% --- (b) Energie par bit ------------------------------------------------
ax2 = subplot(1, 2, 2, 'Parent', fig);
b2 = bar(ax2, energyPJ, 'FaceColor', 'flat');
b2.CData     = colors;
b2.EdgeColor = [0.15 0.15 0.15];
set(ax2, 'YScale', 'log', 'XTickLabel', cellstr(labels), 'FontSize', 10);
ylim(ax2, [1e0, max(energyPJ) * 30]);
ylabel(ax2, 'E_b estimee (pJ / bit)');
title(ax2, '(b) Energie estimee par bit', 'FontSize', 12, 'FontWeight', 'bold');
grid(ax2, 'on'); box(ax2, 'on');
for k = 1:numel(energyPJ)
    text(ax2, k, energyPJ(k) * 1.5, sprintf('%.4g', energyPJ(k)), ...
        'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
end

%% -- Sauvegarde ---------------------------------------------------------
outBase = string(outBase);
if strlength(outBase) > 0
    drawnow;
    savefig(fig, outBase + ".fig");
    try
        exportgraphics(fig, outBase + ".png", 'Resolution', 300, ...
                       'BackgroundColor', 'white');
    catch
        print(fig, char(outBase + ".png"), '-dpng', '-r300', '-painters');
    end
    close(fig);
end
end
