function fig = plot_ber_curves(T, groupVars, titleText, outBase, yUpperLimit)
%PLOT_BER_CURVES  Courbes BER semilogy avec conventions couleur/style fixes.
%
%  CORRECTION EXPORT NOIR :
%    La figure est creee avec 'Color','w' + 'Renderer','painters' et un
%    drawnow avant exportgraphics. Cela elimine les PNG entierement noirs
%    qui surviennent avec 'Visible','off' + rendu OpenGL sous Windows
%    (meme correctif que celui deja present dans plot_complexity_energy.m).
%
%  Explications des conventions de tracé :
%    1) ECHELLE VERTICALE IDENTIQUE POUR TOUTES LES FIGURES BER.
%       Auparavant, l'argument yUpperLimit variait selon le scenario
%       (0.5 par defaut, 1 pour S6 dans run_S6_extreme_doppler_leo.m),
%       ce qui produisait des figures BER a echelles differentes.
%       Desormais l'axe Y est FIXE a [1e-8, 1] pour TOUS les scenarios,
%       quel que soit l'argument yUpperLimit fourni (conserve uniquement
%       pour compatibilite ascendante avec les appels existants ; sa
%       valeur n'est plus utilisee pour le calcul des limites d'axe).
%    2) PLANCHER MONTE CARLO AFFICHE.
%       Une ligne horizontale pointillee indique desormais le plancher
%       de resolution Monte Carlo, calcule dynamiquement a partir du
%       nombre de bits simules (colonne Nbits de la table T), soit
%       floor = 1 / max(Nbits). Un "BER" mesure a 0 ne peut pas etre
%       distingue d'un BER reellement inferieur a ce plancher ; les
%       valeurs nulles ou sous le plancher sont donc remontees a ce
%       niveau avant tracer, et la ligne rend cette limite explicite
%       pour le lecteur (au lieu de laisser croire a un zero exact).
%    3) Couleurs, styles de trait et marqueurs INCHANGES (OTFS=vert,
%       OFDM=bleu, SC=rouge, CP=bleu, RCP=orange), conformement a la
%       demande de conserver des courbes en couleur.
%
%  yUpperLimit (optionnel, CONSERVE MAIS IGNORE POUR L'AXE) :
%    Conserve uniquement pour ne pas casser les appels existants
%    (ex. run_S6_extreme_doppler_leo.m passe 1 en 5e argument).
%    L'axe Y est desormais toujours [1e-8, 1] pour toutes les figures.
%
%  Conventions automatiques :
%    Couleur  -> OTFS=vert, OFDM=bleu, SC=rouge, CP=bleu, RCP=orange
%    Style    -> 1er solide, 2e tiret, 3e tiret-point, 4e pointille
%    Marqueur -> 'o' uniforme ; Legende 'southwest' ; Y semilogy [1e-8 1]
%    Plancher -> ligne horizontale = 1 / max(Nbits) simules

if nargin < 2 || isempty(groupVars), groupVars = {'waveform'}; end
if nargin < 3 || isempty(titleText), titleText = 'BER vs Eb/N0'; end
if nargin < 4, outBase = ''; end
if nargin < 5 || isempty(yUpperLimit), yUpperLimit = 5e-1; end %#ok<NASGU>
% yUpperLimit n'est plus utilise pour l'axe (voir point 1 ci-dessus) ;
% l'argument est conserve uniquement pour la compatibilite des appels.

%% -- Plancher Monte Carlo (point 2) ---------------------------------------
% Calcule dynamiquement a partir de la table fournie : floor = 1/Nbits_max.
% Repli sur 3.2552e-8 (soit 1/30 720 000, taille de trame utilisee dans ce
% memoire) si la colonne Nbits est absente ou invalide.
FALLBACK_FLOOR = 1/30720000;
if any(strcmp('Nbits', T.Properties.VariableNames)) && any(isfinite(T.Nbits) & T.Nbits > 0)
    mcFloor = 1 / max(T.Nbits(isfinite(T.Nbits) & T.Nbits > 0));
else
    mcFloor = FALLBACK_FLOOR;
end

%% -- Construire les cles de legende --------------------------------------
keys = strings(height(T), 1);
for i = 1:height(T)
    parts = strings(1, numel(groupVars));
    for k = 1:numel(groupVars)
        v = T{i, groupVars{k}};
        if iscell(v), v = v{1}; end
        parts(k) = string(v);
    end
    keys(i) = strjoin(parts, ' | ');
end
uniqueKeys = unique(keys, 'stable');

%% -- Palette couleur par mot-cle de forme d'onde -------------------------
% ATTENTION A L'ORDRE : la chaine "RCP" contient "CP" comme sous-chaine.
% Si 'CP' est teste avant 'RCP' (via contains()), toute cle "RCP | ..."
% correspond FAUSSEMENT a 'CP' avant meme d'atteindre le test 'RCP', et
% les deux series se retrouvent coloriees en bleu. D'ou l'ordre RCP AVANT
% CP ci-dessous (les champs de struct sont testes dans leur ordre de
% definition).
waveformColors = struct( ...
    'OTFS',  [0.20 0.63 0.17], ...   % vert
    'OFDM',  [0.12 0.47 0.71], ...   % bleu
    'SC',    [0.89 0.10 0.11], ...   % rouge
    'RCP',   [0.93 0.50 0.05], ...   % orange 
    'CP',    [0.12 0.47 0.71]);      % bleu 

defaultColors = [
    0.49 0.18 0.56;   % violet
    0.47 0.67 0.19;   % vert clair
    0.30 0.75 0.93;   % cyan
    0.64 0.08 0.18;   % bordeaux
    0.00 0.00 0.00;   % noir
];

%% -- Detecter le parametre secondaire (style de ligne) -------------------
lineStyles  = {'-', '--', '-.', ':'};
markers     = {'o', 's', '^', 'd'};

secValues = strings(numel(uniqueKeys), 1);
for g = 1:numel(uniqueKeys)
    keyParts = strsplit(uniqueKeys(g), ' | ');
    secPart = '';
    for kp = 1:numel(keyParts)
        tok = strtrim(keyParts{kp});
        if ~any(strcmp(tok, {'OTFS','OFDM','SC','CP','RCP'}))
            secPart = tok;
            break;
        end
    end
    secValues(g) = secPart;
end
uniqueSecValues = unique(secValues, 'stable');

%% -- Tracer les courbes --------------------------------------------------
% Figure VISIBLE + fond blanc + renderer painters => pas d'export noir.
fig = figure('Visible', 'on', 'Position', [100 100 760 520], ...
             'Color', 'w', 'Renderer', 'painters');
ax  = axes(fig);
set(ax, 'Color', 'w');
hold(ax, 'on');
grid(ax, 'on');
box(ax, 'on');

for g = 1:numel(uniqueKeys)
    key = uniqueKeys(g);

    idxGroup = keys == key;
    Tg = T(idxGroup, :);
    [xVec, idxSort] = sort(Tg.EbN0_dB);
    yVec = max(Tg.BER(idxSort), mcFloor);   % clip au plancher reel (point 2)

    lineColor = [];
    for fn = fieldnames(waveformColors)'
        tok = fn{1};
        if contains(key, tok)
            lineColor = waveformColors.(tok);
            break;
        end
    end
    if isempty(lineColor)
        lineColor = defaultColors(mod(g-1, size(defaultColors,1))+1, :);
    end

    secIdx = find(uniqueSecValues == secValues(g), 1);
    if isempty(secIdx), secIdx = 1; end
    lStyle  = lineStyles{min(secIdx, numel(lineStyles))};
    marker  = markers{min(secIdx, numel(markers))};

    semilogy(ax, xVec, yVec, ...
        [lStyle marker], ...
        'Color',       lineColor, ...
        'LineWidth',   2.2, ...
        'MarkerSize',  7, ...
        'MarkerFaceColor', lineColor, ...
        'DisplayName', char(key));
end

%% -- Mise en forme des axes ----------------------------------------------
xlabel(ax, 'E_b/N_0 (dB)', 'FontSize', 11);
ylabel(ax, 'BER',           'FontSize', 11);
title(ax, titleText, 'Interpreter', 'none', 'FontSize', 12, 'FontWeight', 'bold');

xlim(ax,[min(T.EbN0_dB) max(T.EbN0_dB)]);
xticks(min(T.EbN0_dB):2:max(T.EbN0_dB));
grid(ax,'on');
set(ax, 'FontSize', 10);

%% ======== Style IEEE (echelle FIXE pour tous les scenarios) ====

set(ax,'YScale','log');

xlim(ax,[min(T.EbN0_dB) max(T.EbN0_dB)]);
xticks(min(T.EbN0_dB):2:max(T.EbN0_dB));

% Point 1 : axe Y IDENTIQUE pour toutes les figures BER du memoire.
ylim(ax,[1e-8 1]);
yticks([1e-8 1e-7 1e-6 1e-5 1e-4 1e-3 1e-2 1e-1 1]);

grid(ax,'on');
grid(ax,'minor');

ax.YMinorTick='on';
ax.XMinorTick='on';
ax.TickDir='out';

set(ax,...
    'FontSize',12,...
    'LineWidth',1.2,...
    'GridAlpha',0.25,...
    'MinorGridAlpha',0.15);

%% -- Plancher Monte Carlo : ligne horizontale + etiquette (point 2) -------
% IMPORTANT : l'etiquette est placee AU-DESSUS de la ligne ('top'), jamais
% en dessous. Sur des scenarios comme S7, ou le plancher (~1.6e-8) est tres
% proche du bas de l'axe (1e-8), une etiquette placee "en dessous" n'a plus
% de place pour s'afficher et disparait (sort du cadre). En la mettant
% systematiquement au-dessus, elle reste toujours visible, quel que soit
% l'ecart entre le plancher et les courbes du scenario.
floorLabel = sprintf('Plancher Monte Carlo (%.2e)', mcFloor);
yl = yline(ax, mcFloor, '--k', floorLabel, ...
    'LineWidth', 1.3, ...
    'FontSize', 8.5, ...
    'LabelHorizontalAlignment', 'right', ...
    'LabelVerticalAlignment', 'top', ...
    'Interpreter', 'none');
uistack(yl, 'bottom');   % la ligne reste discrete, derriere les courbes

% CORRECTIF LEGENDE : yline() cree un objet ConstantLine qui apparait dans la
% legende sous le nom automatique "data1". On le masque explicitement pour que
% la legende ne contienne que les courbes reellement tracees.
yl.Annotation.LegendInformation.IconDisplayStyle = 'off';

%% ==================== LEGENDE IEEE ====================

lgd = legend(ax,...
    'Location','southwest',...
    'Interpreter','none',...
    'Box','on',...
    'FontSize',10);

lgd.NumColumns = 1;
%lgd.Units = 'normalized';
%lgd.Position = [0.13 0.16 0.24 0.19];

lgd.Color = 'white';
lgd.EdgeColor = [0.55 0.55 0.55];
lgd.LineWidth = 0.8;

uistack(lgd,'top');

hold(ax, 'off');

%% -- Sauvegarde ----------------------------------------------------------
outBase = string(outBase);
if strlength(outBase) > 0
    drawnow;                                   % garantit le rendu avant capture
    savefig(fig, outBase + ".fig");
    try
        exportgraphics(fig, outBase + ".png", 'Resolution', 300, ...
                       'BackgroundColor', 'white');
    catch
        print(fig, char(outBase + ".png"), '-dpng', '-r300', '-painters');
    end
end
set(fig, 'Visible', 'off');   % evite d'accumuler les fenetres pendant un run complet
end