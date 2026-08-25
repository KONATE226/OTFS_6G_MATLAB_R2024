function fig = plot_ber_histograms(T, catVar, ebn0Ref, titleText, xLabelText, catFormat, outBase)
%PLOT_BER_HISTOGRAMS  Histogramme comparatif du BER a un Eb/N0 donne.
%
%  BUT
%    Produire les histogrammes du memoire (hist_S3_vitesses, hist_S4_trajets,
%    hist_S5_retard, hist_S6_doppler, hist_S7_modulation) STRICTEMENT a partir
%    de la table de resultats fournie. Aucune valeur n'est saisie a la main :
%    hauteurs de barres et etiquettes sont toutes lues dans T. 
%
%  ENTREES
%    T          - table de resultats (colonnes standard du projet)
%    catVar     - nom de la colonne portee en abscisse ('speed_kmh', 'P',
%                 'tau_max_us', 'qam_order')
%    ebn0Ref    - point Eb/N0 de comparaison, en dB (typiquement 20)
%    titleText  - titre de la figure
%    xLabelText - libelle de l'axe des abscisses
%    catFormat  - format sprintf des etiquettes de categorie (ex. '%g km/h').
%                 Les antislashs destines a l'interpreteur TeX doivent etre
%                 doubles ('%g \\mus'), car cette chaine est d'abord traitee
%                 comme une chaine de format par sprintf. La sous-fonction
%                 LOCAL_SAFE_SPRINTF rattrape le cas contraire sans emettre
%                 d'avertissement.
%    outBase    - chemin de sortie SANS extension ; ecrit .png et .fig
%
%  SORTIE
%    fig - handle de la figure creee
%
%  CONVENTIONS (identiques a plot_ber_curves.m)
%    Couleurs  : OTFS = vert, OFDM = bleu, SC = rouge
%    Echelle Y : logarithmique, [1e-8 , 1], commune a toutes les figures
%    Plancher  : ligne horizontale a 1/max(Nbits), calculee depuis la table
%
%  TRAITEMENT DES BER NULS
%    Un BER mesure a 0 signifie seulement "inferieur au plancher de
%    resolution Monte Carlo". La barre correspondante est donc tracee AU
%    NIVEAU du plancher et etiquetee "<plancher", jamais avec une valeur
%    numerique qui laisserait croire a une mesure.
%
%  Dependances : fonctions MATLAB de base.
%  Auteur      : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

if nargin < 3 || isempty(ebn0Ref),    ebn0Ref    = 20;                  end
if nargin < 4 || isempty(titleText),  titleText  = 'BER par categorie'; end
if nargin < 5 || isempty(xLabelText), xLabelText = catVar;              end
if nargin < 6 || isempty(catFormat),  catFormat  = '%g';                end
if nargin < 7,                        outBase    = '';                  end

%% -- Verifications ------------------------------------------------------
required = {'waveform', 'EbN0_dB', 'BER', catVar};
for k = 1:numel(required)
    if ~any(strcmp(required{k}, T.Properties.VariableNames))
        error('plot_ber_histograms:missingColumn', ...
            'Colonne absente de la table : %s', required{k});
    end
end

sel = abs(T.EbN0_dB - ebn0Ref) < 1e-9;
if ~any(sel)
    error('plot_ber_histograms:noPoint', ...
        'Aucune ligne a Eb/N0 = %g dB dans cette table.', ebn0Ref);
end

%% -- Plancher Monte Carlo (lu dans la table, jamais code en dur) --------
if any(strcmp('Nbits', T.Properties.VariableNames))
    valid = isfinite(T.Nbits) & T.Nbits > 0;
else
    valid = false;
end
if any(valid)
    mcFloor = 1 / max(T.Nbits(valid));
else
    mcFloor = 1/30720000;
end

%% -- Extraction des donnees --------------------------------------------
cats     = unique(T.(catVar)(sel));
waves    = ["OTFS" "OFDM" "SC"];
colors   = [0.20 0.63 0.17;    % OTFS  vert
            0.12 0.35 0.75;    % OFDM  bleu
            0.85 0.11 0.11];   % SC    rouge

nCat  = numel(cats);
nWave = numel(waves);

values = nan(nCat, nWave);     % hauteur des barres (remontee au plancher)
labels = strings(nCat, nWave); % etiquette affichee au-dessus de la barre

for i = 1:nCat
    for j = 1:nWave
        m = sel & T.(catVar) == cats(i) & strcmp(string(T.waveform), waves(j));
        if ~any(m)
            continue;
        end
        b = T.BER(find(m, 1));
        if isnan(b)
            continue;
        elseif b <= 0 || b < mcFloor
            values(i,j) = mcFloor;          % barre au niveau du plancher
            labels(i,j) = "<plancher";      % pas de valeur numerique trompeuse
        else
            values(i,j) = b;
            labels(i,j) = sprintf('%.2e', b);
        end
    end
end

%% -- Trace --------------------------------------------------------------
fig = figure('Visible', 'off', 'Position', [100 100 900 560], ...
             'Color', 'w', 'Renderer', 'painters');
ax  = axes(fig);
hold(ax, 'on');

b = bar(ax, 1:nCat, values, 'grouped', 'BaseValue', 1e-8);
for j = 1:min(nWave, numel(b))
    b(j).FaceColor = colors(j,:);
    b(j).EdgeColor = [0.15 0.15 0.15];
    b(j).LineWidth = 0.6;
    b(j).DisplayName = char(waves(j));
end

set(ax, 'YScale', 'log');
ylim(ax, [1e-8 1]);
xlim(ax, [0.4, nCat + 0.6]);
xticks(ax, 1:nCat);

catLabels = cell(1, nCat);
for i = 1:nCat
    catLabels{i} = local_safe_sprintf(catFormat, cats(i));
end
xticklabels(ax, catLabels);

grid(ax, 'on');
box(ax, 'on');
ax.YMinorGrid = 'on';
xlabel(ax, xLabelText, 'FontWeight', 'bold');
ylabel(ax, 'BER (echelle log)');
title(ax, titleText, 'FontSize', 12, 'FontWeight', 'bold');

%% -- Etiquettes de valeur au-dessus de chaque barre ---------------------
%  Deux precautions de lisibilite, ajoutees apres constat de chevauchements
%  sur les scenarios S4 (groupe P=1, trois barres au plancher) et S5
%  (0,5 et 1 us, ou OFDM et SC ont des BER quasi identiques) :
%
%   1) Lorsque TOUTES les formes d'onde d'un groupe sont sous le plancher
%      Monte Carlo, une seule etiquette « <plancher » est centree sur le
%      groupe, au lieu de trois etiquettes superposees.
%   2) Sinon, les etiquettes sont decalees verticalement en alternance :
%      deux barres de hauteurs voisines n'ecrivent plus l'une sur l'autre,
%      leurs etiquettes etant placees a des altitudes differentes.

LABEL_OFFSETS = [1.7, 5.0, 1.7];    % multiplicateur vertical, par serie
atFloor = (values <= mcFloor * 1.0001);

for i = 1:nCat
    present = ~isnan(values(i,:));

    % Cas 1 : groupe entierement sous le plancher -> etiquette unique
    if any(present) && all(atFloor(i, present))
        text(ax, i, mcFloor * 1.7, '<plancher', ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment',   'bottom', ...
            'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
        continue;
    end

    % Cas 2 : etiquettes individuelles, altitudes alternees
    for j = 1:min(nWave, numel(b))
        if isnan(values(i,j)), continue; end
        k = mod(j - 1, numel(LABEL_OFFSETS)) + 1;
        text(ax, b(j).XEndPoints(i), b(j).YEndPoints(i) * LABEL_OFFSETS(k), ...
            labels(i,j), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment',   'bottom', ...
            'FontSize', 8, 'FontWeight', 'bold', 'Interpreter', 'none');
    end
end

%% -- Ligne de plancher Monte Carlo --------------------------------------
yl = yline(ax, mcFloor, '--k', sprintf('Plancher Monte Carlo (%.2e)', mcFloor), ...
    'LineWidth', 1.2, 'FontSize', 8.5, 'Interpreter', 'none', ...
    'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
yl.Annotation.LegendInformation.IconDisplayStyle = 'off';   % hors legende

legend(ax, 'Location', 'northwest', 'Box', 'on', 'FontSize', 10);
hold(ax, 'off');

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


%% =====================================================================
function txt = local_safe_sprintf(fmt, value)
%LOCAL_SAFE_SPRINTF  sprintf tolerant aux antislashs destines a TeX.
%
%  PROBLEME RESOLU
%    sprintf interprete les sequences d'echappement de sa chaine de format.
%    Un format tel que '%g \mus' declenche donc l'avertissement
%    « Escaped character '\m' is not valid », car \m n'est pas une sequence
%    reconnue. Or \mu est une commande TeX legitime, que l'interpreteur des
%    etiquettes d'axe doit recevoir intacte.
%
%  METHODE
%    Les antislashs sont normalises puis remplaces par une sentinelle avant
%    l'appel a sprintf, et restaures apres. sprintf ne voit ainsi jamais
%    d'antislash : aucun avertissement n'est possible, et les commandes TeX
%    (\mu, \tau, \sigma, ...) traversent la fonction sans alteration.

    fmt      = char(fmt);
    SENTINEL = char(1);          % caractere de controle, jamais present dans un libelle

    fmt = strrep(fmt, '\\', '\');       % normalise les antislashs doubles
    fmt = strrep(fmt, '\',  SENTINEL);  % soustrait les antislashs a sprintf
    txt = sprintf(fmt, value);
    txt = strrep(txt, SENTINEL, '\');   % restaure les commandes TeX
end
