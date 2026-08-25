function benchmark_two_methods(mode)
%BENCHMARK_TWO_METHODS  Chronometre et compare les deux voies de production
%                       des figures du memoire.
%
%  BUT
%    Produire les chiffres a citer dans le memoire pour comparer :
%      Methode A — regeneration des figures depuis les CSV publies
%      Methode B — nouvelle campagne de simulation Monte Carlo
%
%  UTILISATION
%    >> startup_otfs_project
%    >> benchmark_two_methods("A")            % methode A seule (~1 min)
%    >> benchmark_two_methods("B_fast")       % methode B en mode fast_test
%    >> benchmark_two_methods("B_publication")% methode B complete (~12 h)
%    >> benchmark_two_methods("compare")      % A + B_fast, avec tableau final
%
%  CE QUE MESURE CHAQUE MODE
%    "A"              : temps de plot_all_from_csv, par figure et au total.
%    "B_fast"         : temps de main_run_all("fast_test"), 100 trames/point.
%                       Ne reproduit PAS les valeurs publiees : sert uniquement
%                       a mesurer le cout d'un point de simulation a budget
%                       reduit, et a verifier que la chaine s'execute.
%    "B_publication"  : temps de main_run_all("publication"), 30 000 trames.
%                       C'est le seul mode qui reproduit les resultats du
%                       memoire. Prevoir une nuit de calcul.
%
%  LECTURE DES RESULTATS
%    Le temps par point de la methode B est lu dans la colonne runtime_s des
%    CSV produits : c'est une mesure, pas une estimation. Le script imprime
%    moyenne, mediane, minimum et maximum. La mediane est plus representative
%    que la moyenne, car quelques points isoles peuvent etre allonges par une
%    charge concurrente de la machine.
%
%  Auteur : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

if nargin < 1 || isempty(mode), mode = "compare"; end
mode = string(mode);

projectRoot = fileparts(mfilename('fullpath'));
csvDir      = fullfile(projectRoot, 'results', 'csv');

resA = [];
resB = [];

%% ---------------------------------------------------------------------
if any(mode == ["A" "compare"])
    fprintf('\n##############################################################\n');
    fprintf('#  METHODE A — regeneration des figures depuis les CSV\n');
    fprintf('##############################################################\n');
    tA = tic;
    plot_all_from_csv();
    resA = toc(tA);
    fprintf('\n>> Methode A terminee en %.2f s\n', resA);
end

%% ---------------------------------------------------------------------
if any(mode == ["B_fast" "B_publication" "compare"])
    if mode == "B_publication"
        runMode = "publication";
    else
        runMode = "fast_test";
    end

    fprintf('\n##############################################################\n');
    fprintf('#  METHODE B — campagne de simulation, mode "%s"\n', runMode);
    fprintf('##############################################################\n');
    if runMode == "publication"
        fprintf('   ATTENTION : duree attendue de l''ordre de 12 heures.\n');
    end

    before = local_snapshot(csvDir);
    tB = tic;
    main_run_all(runMode);
    resB = toc(tB);
    fprintf('\n>> Methode B terminee en %.2f s (%.2f h)\n', resB, resB/3600);

    newFiles = local_new_files(csvDir, before);
    local_report_points(csvDir, newFiles, runMode);
end

%% ---------------------------------------------------------------------
%  Rappel : temps par point de la campagne PUBLIEE (mesure, colonne runtime_s)
%% ---------------------------------------------------------------------
fprintf('\n==============================================================\n');
fprintf(' REFERENCE — campagne publiee, mode "publication"\n');
fprintf(' (lecture directe de la colonne runtime_s des CSV du depot)\n');
fprintf('==============================================================\n');
refFiles = { ...
    'S1_awgn_validation_20260614_212717.csv'
    'S2_eva_reference_120kmh_20260614_212717.csv'
    'S3_waveform_speed_comparison_20260629_160548.csv'
    'S4_path_count_impact_20260629_160548.csv'
    'S5_delay_spread_impact_20260629_160548.csv'
    'S6_extreme_doppler_leo_20260629_160548.csv'
    'S7_qam_order_impact_20260629_160548.csv'
    'S8_cp_vs_rcp_otfs_20260629_160548.csv'
    'S9_complexity_energy_20260629_160548.csv'
    };
local_report_points(csvDir, refFiles, "publication");

%% ---------------------------------------------------------------------
if mode == "compare" && ~isempty(resA) && ~isempty(resB)
    fprintf('\n==============================================================\n');
    fprintf(' COMPARAISON DES DEUX METHODES\n');
    fprintf('==============================================================\n');
    fprintf('  Methode A (figures depuis CSV)  : %10.2f s\n', resA);
    fprintf('  Methode B (fast_test)           : %10.2f s\n', resB);
    fprintf('  Rapport B/A                     : %10.1f x\n', resB/resA);
    fprintf('==============================================================\n\n');
end
end


%% =====================================================================
function snap = local_snapshot(csvDir)
d = dir(fullfile(csvDir, '*.csv'));
snap = {d.name};
end

function newFiles = local_new_files(csvDir, before)
d = dir(fullfile(csvDir, '*.csv'));
newFiles = setdiff({d.name}, before);
newFiles = newFiles(:);
end

function local_report_points(csvDir, files, runMode)
%LOCAL_REPORT_POINTS  Statistiques de runtime_s sur une liste de fichiers CSV.
if isempty(files)
    fprintf('  (aucun fichier a analyser)\n');
    return;
end

fprintf('\n  %-46s %5s %10s %9s %9s\n', ...
    'Fichier', 'pts', 'total', 'moy/pt', 'med/pt');
fprintf('  %s\n', repmat('-', 1, 84));

allRt   = [];
totalS  = 0;
for k = 1:numel(files)
    f = fullfile(csvDir, files{k});
    if ~isfile(f), continue; end
    T = readtable(f);
    if ~any(strcmp('runtime_s', T.Properties.VariableNames)), continue; end
    rt = T.runtime_s(isfinite(T.runtime_s) & T.runtime_s > 0);
    if isempty(rt)
        fprintf('  %-46s %5d %10s %9s %9s\n', files{k}, height(T), '--', '--', '--');
        continue;
    end
    allRt  = [allRt; rt(:)]; %#ok<AGROW>
    totalS = totalS + sum(rt);
    fprintf('  %-46s %5d %8.1f m %7.2f s %7.2f s\n', ...
        files{k}, numel(rt), sum(rt)/60, mean(rt), median(rt));
end

if isempty(allRt), return; end
fprintf('  %s\n', repmat('-', 1, 84));
fprintf('  %-46s %5d %8.2f h %7.2f s %7.2f s\n', ...
    sprintf('TOTAL (mode %s)', runMode), numel(allRt), totalS/3600, ...
    mean(allRt), median(allRt));
fprintf('  Point le plus rapide : %.2f s   |   le plus lent : %.2f s\n', ...
    min(allRt), max(allRt));
end
