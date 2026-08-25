function ok = check_environment()
%CHECK_ENVIRONMENT  Verifie que l'environnement permet de rejouer le projet.
%
%  BUT
%    Premiere commande a lancer apres le clonage du depot. Controle la
%    version de MATLAB, la presence des toolboxes, l'integrite de
%    l'arborescence et la presence des neuf fichiers CSV de reference,
%    AVANT toute tentative de simulation ou de trace.
%
%  UTILISATION
%    >> startup_otfs_project
%    >> check_environment
%
%  SORTIE
%    ok - true si aucun probleme bloquant n'a ete detecte.
%
%  Auteur : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

projectRoot = fileparts(mfilename('fullpath'));
ok       = true;
warnings = 0;

fprintf('\n');
fprintf('==============================================================\n');
fprintf(' VERIFICATION DE L''ENVIRONNEMENT — OTFS_6G_MATLAB_R2024\n');
fprintf('==============================================================\n');
fprintf(' Racine du projet : %s\n\n', projectRoot);

%% -- 1. Version de MATLAB ----------------------------------------------
v = version('-release');
fprintf('  MATLAB %s', v);
refYear = 2024;
thisYear = str2double(v(1:4));
if isnan(thisYear)
    fprintf('   [?] version non reconnue\n'); warnings = warnings + 1;
elseif thisYear < refYear
    fprintf('   [!] anterieur a R2024a — resultats non garantis\n'); warnings = warnings + 1;
else
    fprintf('   [OK] (reference : R2024a)\n');
end

%% -- 2. Toolboxes -------------------------------------------------------
fprintf('\n  Toolboxes :\n');
required = {
    'Communications Toolbox',                'Communication_Toolbox',   true
    'Signal Processing Toolbox',             'Signal_Toolbox',          true
    'Statistics and Machine Learning Toolbox','Statistics_Toolbox',     false
    'Parallel Computing Toolbox',            'Distrib_Computing_Toolbox', false
    };
for k = 1:size(required, 1)
    name  = required{k,1};
    feat  = required{k,2};
    isReq = required{k,3};
    has   = license('test', feat) == 1;
    if has
        fprintf('    [OK]   %s\n', name);
    elseif isReq
        fprintf('    [MANQUE] %s  <-- OBLIGATOIRE\n', name);
        ok = false;
    else
        fprintf('    [absent] %s  (facultatif)\n', name);
        warnings = warnings + 1;
    end
end

%% -- 3. Arborescence ----------------------------------------------------
fprintf('\n  Arborescence :\n');
folders = {'config', 'core', 'scenarios', 'plots', 'tests', ...
           fullfile('results','csv'), fullfile('results','figures')};
for k = 1:numel(folders)
    p = fullfile(projectRoot, folders{k});
    if exist(p, 'dir')
        fprintf('    [OK]   %s/\n', folders{k});
    else
        fprintf('    [MANQUE] %s/\n', folders{k});
        ok = false;
    end
end

%% -- 4. Fonctions essentielles sur le path ------------------------------
fprintf('\n  Fonctions sur le path MATLAB :\n');
funcs = {'default_params', 'validate_params', 'simulate_ber_point', ...
         'lmmse_detector', 'build_dd_channel_matrix', 'eva_profile', ...
         'plot_ber_curves', 'plot_ber_histograms', ...
         'plot_S9_complexity_energy', 'plot_spectral_efficiency', ...
         'plot_all_from_csv', 'main_run_all'};
for k = 1:numel(funcs)
    if exist(funcs{k}, 'file') == 2
        fprintf('    [OK]   %s\n', funcs{k});
    else
        fprintf('    [MANQUE] %s  <-- lancez startup_otfs_project\n', funcs{k});
        ok = false;
    end
end

%% -- 5. Fichiers CSV de la campagne de reference ------------------------
fprintf('\n  Donnees de reference (campagne publiee) :\n');
csvDir = fullfile(projectRoot, 'results', 'csv');
refCsv = { ...
    'S1_awgn_validation_20260614_212717.csv',            11
    'S2_eva_reference_120kmh_20260614_212717.csv',       11
    'S3_waveform_speed_comparison_20260629_160548.csv',  99
    'S4_path_count_impact_20260629_160548.csv',         132
    'S5_delay_spread_impact_20260629_160548.csv',       132
    'S6_extreme_doppler_leo_20260629_160548.csv',        99
    'S7_qam_order_impact_20260629_160548.csv',           99
    'S8_cp_vs_rcp_otfs_20260629_160548.csv',             44
    'S9_complexity_energy_20260629_160548.csv',           4
    };
for k = 1:size(refCsv, 1)
    f = fullfile(csvDir, refCsv{k,1});
    if ~isfile(f)
        fprintf('    [MANQUE] %s\n', refCsv{k,1});
        ok = false;
        continue;
    end
    T = readtable(f);
    if height(T) == refCsv{k,2}
        fprintf('    [OK]   %-52s %3d lignes\n', refCsv{k,1}, height(T));
    else
        fprintf('    [!]    %-52s %3d lignes (attendu : %d)\n', ...
            refCsv{k,1}, height(T), refCsv{k,2});
        warnings = warnings + 1;
    end
end

%% -- 6. Conclusion ------------------------------------------------------
fprintf('\n--------------------------------------------------------------\n');
if ok && warnings == 0
    fprintf(' RESULTAT : environnement complet.\n');
    fprintf(' Vous pouvez lancer :  plot_all_from_csv   (figures, ~1 min)\n');
    fprintf('                  ou :  main_run_all("publication")  (~12 h)\n');
elseif ok
    fprintf(' RESULTAT : utilisable, %d avertissement(s) non bloquant(s).\n', warnings);
    fprintf(' Vous pouvez lancer :  plot_all_from_csv\n');
else
    fprintf(' RESULTAT : environnement INCOMPLET — corrigez les [MANQUE]\n');
    fprintf(' ci-dessus avant de continuer.\n');
end
fprintf('--------------------------------------------------------------\n\n');
end
