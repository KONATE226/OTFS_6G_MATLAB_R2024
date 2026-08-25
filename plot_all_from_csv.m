function plot_all_from_csv(csvDir, figDir)
%PLOT_ALL_FROM_CSV  Regenere TOUTES les figures du memoire depuis les CSV.
%
%  BUT
%    Rejouer l'integralite des figures publiees dans le memoire a partir des
%    seuls fichiers CSV de resultats, SANS relancer la moindre simulation
%    Monte Carlo. Aucune valeur numerique n'est ecrite en dur dans ce
%    fichier : tout est lu depuis results/csv/. C'est la garantie que les
%    figures et les donnees brutes ne peuvent pas diverger.
%
%  UTILISATION
%    >> startup_otfs_project        % ajoute les dossiers au path MATLAB
%    >> plot_all_from_csv           % chemins par defaut (relatifs a ce fichier)
%    >> plot_all_from_csv('results/csv', 'results/figures')
%
%  SORTIES (dans results/figures/)
%    Courbes BER      : fig_S1_awgn, fig_S2_reference, fig_S3_vitesses,
%                       fig_S4_trajets, fig_S5_retard, fig_S6_doppler,
%                       fig_S7_modulation, fig_S8_cp_rcp
%    Histogrammes     : hist_S3_vitesses, hist_S4_trajets, hist_S5_retard,
%                       hist_S6_doppler, hist_S7_modulation
%    Efficacite spec. : fig_S8_cp_rcp_spectral_efficiency
%    Cout / energie   : fig_S9_complexite
%    Chaque figure est ecrite en .png (300 dpi) ET en .fig.
%
%  CAMPAGNE DE REFERENCE
%    Les noms de fichiers CSV sont FIGES ci-dessous (constante REF). Le
%    script ne prend jamais "le CSV le plus recent" : il exige exactement
%    les fichiers de la campagne publiee. Si un fichier manque, le script
%    s'arrete avec un message explicite plutot que de tracer autre chose.
%
%  CONTROLE DE COHERENCE
%    En fin d'execution, le script imprime un tableau des valeurs de BER a
%    Eb/N0 = 20 dB lues dans les CSV. Ce tableau doit etre compare
%    manuellement au texte du memoire. Toute divergence signalee ici est
%    une divergence reelle entre le document et les donnees.
%
%  Dependances : plot_ber_curves.m, plot_spectral_efficiency.m (dossier plots/)
%  Auteur      : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

%% ---------------------------------------------------------------------
%  0. Chemins par defaut : TOUJOURS relatifs a l'emplacement de ce fichier
%     (jamais de chemin absolu, pour que le depot fonctionne chez autrui)
%% ---------------------------------------------------------------------
projectRoot = fileparts(mfilename('fullpath'));

if nargin < 1 || isempty(csvDir), csvDir = fullfile(projectRoot, 'results', 'csv');     end
if nargin < 2 || isempty(figDir), figDir = fullfile(projectRoot, 'results', 'figures'); end

if ~exist(csvDir, 'dir')
    error('plot_all_from_csv:noCsvDir', 'Dossier CSV introuvable : %s', csvDir);
end
if ~exist(figDir, 'dir'), mkdir(figDir); end

if exist('plot_ber_curves', 'file') ~= 2
    error('plot_all_from_csv:noPath', ...
        ['plot_ber_curves.m est introuvable sur le path MATLAB.\n' ...
         'Lancez d''abord :  startup_otfs_project']);
end

%% ---------------------------------------------------------------------
%  1. Campagne de reference : noms de fichiers FIGES
%% ---------------------------------------------------------------------
REF = struct( ...
    'S1', 'S1_awgn_validation_20260614_212717.csv', ...
    'S2', 'S2_eva_reference_120kmh_20260614_212717.csv', ...
    'S3', 'S3_waveform_speed_comparison_20260629_160548.csv', ...
    'S4', 'S4_path_count_impact_20260629_160548.csv', ...
    'S5', 'S5_delay_spread_impact_20260629_160548.csv', ...
    'S6', 'S6_extreme_doppler_leo_20260629_160548.csv', ...
    'S7', 'S7_qam_order_impact_20260629_160548.csv', ...
    'S8', 'S8_cp_vs_rcp_otfs_20260629_160548.csv', ...
    'S9', 'S9_complexity_energy_20260629_160548.csv');

fprintf('\n');
fprintf('==============================================================\n');
fprintf(' REGENERATION DES FIGURES DU MEMOIRE DEPUIS LES CSV\n');
fprintf('==============================================================\n');
fprintf('  CSV     : %s\n', csvDir);
fprintf('  Figures : %s\n', figDir);
fprintf('  Aucune simulation Monte Carlo n''est relancee.\n\n');

% Verification prealable de la presence de TOUS les fichiers
ids = fieldnames(REF);
missing = {};
for i = 1:numel(ids)
    if ~isfile(fullfile(csvDir, REF.(ids{i})))
        missing{end+1} = REF.(ids{i}); %#ok<AGROW>
    end
end
if ~isempty(missing)
    error('plot_all_from_csv:missingCsv', ...
        'Fichier(s) CSV de reference manquant(s) :\n  %s', strjoin(missing, '\n  '));
end
fprintf('  [OK] Les 9 fichiers CSV de la campagne de reference sont presents.\n\n');

tGlobal  = tic;                    % chronometre global
figTimes = struct('name', {}, 'seconds', {});   % chronometre par figure

%% ---------------------------------------------------------------------
%  2. S1 — Validation AWGN : OTFS simule vs theorique 4-QAM
%% ---------------------------------------------------------------------
fprintf('--- S1 : validation AWGN ---\n');
tF = tic;
T1 = readtable(fullfile(csvDir, REF.S1));
local_plot_s1(T1, fullfile(figDir, 'fig_S1_awgn'));
dt = toc(tF);
figTimes(end+1) = struct('name', 'fig_S1_awgn', 'seconds', dt); %#ok<AGROW>
fprintf('    -> fig_S1_awgn.png / .fig   (%.2f s)\n', dt);

%% ---------------------------------------------------------------------
%  3. S2 a S8 — Courbes BER
%% ---------------------------------------------------------------------
%  Colonne 1 : identifiant du CSV de reference
%  Colonne 2 : variables de regroupement des courbes
%  Colonne 3 : titre de la figure
%  Colonne 4 : nom du fichier de sortie (identique au nom cite dans le memoire)
BER_JOBS = {
    'S2', {'waveform'},                 'S2 — Reference EVA a 120 km/h',                        'fig_S2_reference'
    'S3', {'waveform','speed_kmh'},     'S3 — OTFS/OFDM/SC selon la vitesse',                   'fig_S3_vitesses'
    'S4', {'waveform','P'},             'S4 — Impact du nombre de trajets P',                    'fig_S4_trajets'
    'S5', {'waveform','tau_max_us'},    'S5 — Impact du retard maximal',                        'fig_S5_retard'
    'S6', {'waveform','speed_kmh'},     'S6 — Doppler extreme / LEO exploratoire',              'fig_S6_doppler'
    'S7', {'waveform','qam_order'},     'S7 — Impact de l''ordre de modulation',                 'fig_S7_modulation'
    'S8', {'cp_mode','speed_kmh'},      'S8 — CP-OTFS contre RCP-OTFS',                          'fig_S8_cp_rcp'
    };

fprintf('\n--- S2 a S8 : courbes BER ---\n');
for j = 1:size(BER_JOBS, 1)
    id   = BER_JOBS{j,1};
    tF   = tic;
    T    = readtable(fullfile(csvDir, REF.(id)));
    fig  = plot_ber_curves(T, BER_JOBS{j,2}, BER_JOBS{j,3}, ...
                           fullfile(figDir, BER_JOBS{j,4}), 1);
    local_fix_floor_legend(fig);          % retire l'entree parasite "data1"
    local_resave(fig, fullfile(figDir, BER_JOBS{j,4}));
    close(fig);
    dt = toc(tF);
    figTimes(end+1) = struct('name', BER_JOBS{j,4}, 'seconds', dt); %#ok<AGROW>
    fprintf('    %-4s -> %-38s (%.2f s)\n', id, [BER_JOBS{j,4} '.png / .fig'], dt);
end

%% ---------------------------------------------------------------------
%  4. S3 a S7 — Histogrammes comparatifs a Eb/N0 = 20 dB
%% ---------------------------------------------------------------------
%  Colonne 1 : identifiant CSV
%  Colonne 2 : variable portee en abscisse (groupes de barres)
%  Colonne 3 : libelle de l'axe des abscisses
%  Colonne 4 : titre de la figure (ecrit explicitement, et non derive du
%              libelle d'axe : une derivation par lower() transformait
%              « Nombre de trajets P » en « nombre de trajets p », alors que
%              P est un symbole mathematique qui doit rester majuscule)
%  Colonne 5 : format d'affichage des categories (sprintf)
%              ATTENTION : ce texte est passe a sprintf comme CHAINE DE
%              FORMAT. Tout antislash destine a l'interpreteur TeX doit
%              donc etre DOUBLE ('\\mus' et non '\mus'), sinon sprintf
%              tente d'interpreter '\m' comme une sequence d'echappement
%              et emet un avertissement.
%  Colonne 6 : nom du fichier de sortie
HIST_JOBS = {
    'S3', 'speed_kmh',  'Vitesse de mobilite', ...
          'S3 — BER selon la vitesse de mobilite',        '%g km/h',  'hist_S3_vitesses'
    'S4', 'P',          'Nombre de trajets P', ...
          'S4 — BER selon le nombre de trajets P',        'P=%g',     'hist_S4_trajets'
    'S5', 'tau_max_us', 'Retard maximal \tau_{max}', ...
          'S5 — BER selon le retard maximal \tau_{max}',  '%g \\mus', 'hist_S5_retard'
    'S6', 'speed_kmh',  'Vitesse (dont LEO)', ...
          'S6 — BER selon la vitesse, jusqu''au regime LEO', '%g km/h', 'hist_S6_doppler'
    'S7', 'qam_order',  'Ordre de modulation QAM', ...
          'S7 — BER selon l''ordre de modulation',        '%g-QAM',   'hist_S7_modulation'
    };

EBN0_REF = 20;   % dB — point de comparaison des histogrammes

fprintf('\n--- S3 a S7 : histogrammes a Eb/N0 = %g dB ---\n', EBN0_REF);
for j = 1:size(HIST_JOBS, 1)
    id = HIST_JOBS{j,1};
    tF = tic;
    T  = readtable(fullfile(csvDir, REF.(id)));
    titleTxt = sprintf('%s  (E_b/N_0 = %g dB)', HIST_JOBS{j,4}, EBN0_REF);
    plot_ber_histograms(T, HIST_JOBS{j,2}, EBN0_REF, titleTxt, ...
        HIST_JOBS{j,3}, HIST_JOBS{j,5}, fullfile(figDir, HIST_JOBS{j,6}));
    dt = toc(tF);
    figTimes(end+1) = struct('name', HIST_JOBS{j,6}, 'seconds', dt); %#ok<AGROW>
    fprintf('    %-4s -> %-38s (%.2f s)\n', id, [HIST_JOBS{j,6} '.png / .fig'], dt);
end

%% ---------------------------------------------------------------------
%  5. S8 — Efficacite spectrale CP contre RCP
%% ---------------------------------------------------------------------
fprintf('\n--- S8 : efficacite spectrale ---\n');
tF = tic;
T8 = readtable(fullfile(csvDir, REF.S8));
figSE = plot_spectral_efficiency(T8, 'S8 — Efficacite spectrale CP-OTFS / RCP-OTFS', ...
    fullfile(figDir, 'fig_S8_cp_rcp_spectral_efficiency'));
if ishandle(figSE), close(figSE); end   % plot_spectral_efficiency laisse la fenetre ouverte
dt = toc(tF);
figTimes(end+1) = struct('name', 'fig_S8_cp_rcp_spectral_efficiency', 'seconds', dt); %#ok<AGROW>
fprintf('    -> fig_S8_cp_rcp_spectral_efficiency.png / .fig   (%.2f s)\n', dt);

%% ---------------------------------------------------------------------
%  6. S9 — Cout de calcul et energie par bit
%% ---------------------------------------------------------------------
fprintf('\n--- S9 : cout de calcul et energie ---\n');
tF = tic;
T9 = readtable(fullfile(csvDir, REF.S9));
plot_S9_complexity_energy(T9, fullfile(figDir, 'fig_S9_complexite'));
dt = toc(tF);
figTimes(end+1) = struct('name', 'fig_S9_complexite', 'seconds', dt); %#ok<AGROW>
fprintf('    -> fig_S9_complexite.png / .fig   (%.2f s)\n', dt);

%% ---------------------------------------------------------------------
%  7. Tableau de controle : valeurs a comparer au texte du memoire
%% ---------------------------------------------------------------------
fprintf('\n');
fprintf('==============================================================\n');
fprintf(' CONTROLE — VALEURS DE BER A Eb/N0 = %g dB (lues dans les CSV)\n', EBN0_REF);
fprintf(' A comparer une par une avec le texte du memoire.\n');
fprintf('==============================================================\n');
for j = 1:size(HIST_JOBS, 1)
    id = HIST_JOBS{j,1};
    T  = readtable(fullfile(csvDir, REF.(id)));
    local_print_check(T, id, HIST_JOBS{j,2}, EBN0_REF);
end
local_print_s8(T8, EBN0_REF);
local_print_s9(T9);

tTotal = toc(tGlobal);

fprintf('\n');
fprintf('==============================================================\n');
fprintf(' CHRONOMETRAGE — METHODE A (trace depuis les CSV)\n');
fprintf('==============================================================\n');
for k = 1:numel(figTimes)
    fprintf('  %-40s %7.2f s\n', figTimes(k).name, figTimes(k).seconds);
end
allT = [figTimes.seconds];
fprintf('  %s\n', repmat('-', 1, 50));
fprintf('  %-40s %7d\n',   'Nombre de figures', numel(figTimes));
fprintf('  %-40s %7.2f s\n', 'Temps moyen par figure', mean(allT));
fprintf('  %-40s %7.2f s\n', 'Figure la plus rapide', min(allT));
fprintf('  %-40s %7.2f s\n', 'Figure la plus lente', max(allT));
fprintf('  %-40s %7.2f s\n', 'TEMPS TOTAL (methode A)', tTotal);
fprintf('==============================================================\n');
fprintf(' Figures ecrites dans : %s\n', figDir);
fprintf('==============================================================\n\n');
end


%% =====================================================================
%  SOUS-FONCTIONS LOCALES
%% =====================================================================

function local_plot_s1(T, outBase)
%LOCAL_PLOT_S1  Trace S1 : BER OTFS simule contre BER theorique 4-QAM.
%  Correctif par rapport au trace d'origine de run_S1_awgn_validation.m :
%  celui-ci appelait deux fois semilogy() SANS hold on entre les deux, ce
%  qui effacait la premiere courbe. Le hold est ici explicite.

if ~any(strcmp('theoretical_BER', T.Properties.VariableNames))
    T.theoretical_BER = theoretical_qpsk_ber(T.EbN0_dB);
end

% Plancher Monte Carlo, calcule depuis la colonne Nbits (jamais code en dur)
valid = isfinite(T.Nbits) & T.Nbits > 0;
if any(valid), mcFloor = 1 / max(T.Nbits(valid)); else, mcFloor = 1/30720000; end

[x, idx] = sort(T.EbN0_dB);
ySim  = max(T.BER(idx),             mcFloor);
yTheo = max(T.theoretical_BER(idx), mcFloor);

fig = figure('Visible', 'off', 'Position', [100 100 760 560], ...
             'Color', 'w', 'Renderer', 'painters');
ax = axes(fig); hold(ax, 'on');

semilogy(ax, x, ySim,  '-o', 'Color', [0.20 0.63 0.17], 'LineWidth', 1.7, ...
    'MarkerSize', 6, 'MarkerFaceColor', [0.20 0.63 0.17], ...
    'DisplayName', 'OTFS simule');
semilogy(ax, x, yTheo, '--s', 'Color', [0.89 0.10 0.11], 'LineWidth', 1.7, ...
    'MarkerSize', 6, 'MarkerFaceColor', [0.89 0.10 0.11], ...
    'DisplayName', 'Theorique 4-QAM');

yl = yline(ax, mcFloor, '--k', sprintf('Plancher Monte Carlo (%.2e)', mcFloor), ...
    'LineWidth', 1.2, 'FontSize', 8.5, 'Interpreter', 'none', ...
    'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'top');
yl.Annotation.LegendInformation.IconDisplayStyle = 'off';   % pas de "data1"

set(ax, 'YScale', 'log');
ylim(ax, [1e-8 1]); xlim(ax, [min(x) max(x)]);
grid(ax, 'on'); box(ax, 'on');
xlabel(ax, 'E_b/N_0 (dB)');
ylabel(ax, 'BER');
title(ax, 'S1 — Validation AWGN : OTFS simule contre theorique 4-QAM', ...
    'FontSize', 12, 'FontWeight', 'bold');
legend(ax, 'Location', 'southwest', 'Box', 'on', 'FontSize', 10);
hold(ax, 'off');

local_resave(fig, outBase);
close(fig);
end


function local_fix_floor_legend(fig)
%LOCAL_FIX_FLOOR_LEGEND  Retire la ligne de plancher de la legende.
%  yline() cree un objet ConstantLine qui apparait dans la legende sous le
%  nom automatique "data1". Cette fonction le masque.
cl = findobj(fig, 'Type', 'constantline');
for k = 1:numel(cl)
    try
        cl(k).Annotation.LegendInformation.IconDisplayStyle = 'off';
    catch
    end
end
% Reconstruire la legende sans l'entree parasite
lg = findobj(fig, 'Type', 'legend');
for k = 1:numel(lg)
    try
        lg(k).String = lg(k).String(~strcmp(lg(k).String, 'data1'));
    catch
    end
end
drawnow;
end


function local_resave(fig, outBase)
%LOCAL_RESAVE  Export .fig + .png 300 dpi, fond blanc, rendu painters.
%  Le rendu 'painters' et le fond blanc explicite evitent les PNG
%  entierement noirs observes sous Windows avec 'Visible','off' + OpenGL.
outBase = string(outBase);
set(fig, 'Color', 'w', 'Renderer', 'painters');
drawnow;
savefig(fig, outBase + ".fig");
try
    exportgraphics(fig, outBase + ".png", 'Resolution', 300, 'BackgroundColor', 'white');
catch
    print(fig, char(outBase + ".png"), '-dpng', '-r300', '-painters');
end
end


function local_print_check(T, id, catVar, ebn0)
%LOCAL_PRINT_CHECK  Imprime les BER a Eb/N0 donne, par categorie et forme d'onde.
fprintf('\n  %s :\n', id);
sel  = abs(T.EbN0_dB - ebn0) < 1e-9;
cats = unique(T.(catVar)(sel));
for c = cats(:).'
    fprintf('    %-14s ', sprintf('%s=%g', catVar, c));
    for wf = ["OTFS" "OFDM" "SC"]
        m = sel & T.(catVar) == c & strcmp(string(T.waveform), wf);
        if any(m)
            b  = T.BER(find(m, 1));
            ne = T.Nerrors(find(m, 1));
            if b == 0
                fprintf('%s = <plancher (0 err)   ', wf);
            else
                fprintf('%s = %.3e (%d err)   ', wf, b, ne);
            end
        end
    end
    fprintf('\n');
end
end


function local_print_s8(T, ebn0)
fprintf('\n  S8 :\n');
sel = abs(T.EbN0_dB - ebn0) < 1e-9;
idx = find(sel);
for k = idx(:).'
    fprintf('    %-4s %4g km/h : BER = %.3e   IC95 = [%.2e , %.2e]   eta = %.5f bit/s/Hz\n', ...
        string(T.cp_mode(k)), T.speed_kmh(k), T.BER(k), ...
        T.CI95_low(k), T.CI95_high(k), T.spectral_efficiency(k));
end
end


function local_print_s9(T)
fprintf('\n  S9 (cout analytique, aucune simulation) :\n');
ref = T.complexity_ops_per_symbol(strcmp(string(T.waveform), "OFDM"));
if isempty(ref), ref = 60; else, ref = ref(1); end
for k = 1:height(T)
    fprintf('    %-12s : %8d op./symbole   %.4e J/bit   %6.0f x OFDM\n', ...
        string(T.waveform(k)), T.complexity_ops_per_symbol(k), ...
        T.energy_per_bit_J(k), T.complexity_ops_per_symbol(k)/ref);
end
end
