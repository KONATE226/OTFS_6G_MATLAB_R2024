function ok = verify_results(newCsvDir)
%VERIFY_RESULTS  Compare des CSV regeneres aux CSV de reference du memoire.
%
%  BUT
%    Apres une nouvelle campagne (main_run_all("publication")), verifier que
%    les resultats obtenus sont statistiquement compatibles avec ceux publies
%    dans le memoire.
%
%  UTILISATION
%    >> verify_results                       % compare le run le plus recent
%    >> verify_results('chemin/vers/csv')     % compare un dossier precis
%
%  CRITERE DE COMPARAISON
%    La comparaison n'est PAS une egalite stricte. Le projet ne fixe la
%    graine du generateur pseudo-aleatoire qu'une seule fois, au demarrage
%    (rng(2026,'twister') dans config/default_params.m) : le tirage de chaque
%    point depend donc de l'ordre d'execution de la campagne. Deux executions
%    distinctes ne peuvent pas donner des CSV identiques bit a bit.
%
%    Le critere retenu est le recouvrement des intervalles de confiance
%    binomiaux a 95 %. Deux estimations de BER sont declarees compatibles si
%    [CI95_low_ref, CI95_high_ref] et [CI95_low_new, CI95_high_new] se
%    recouvrent. C'est le critere statistiquement correct pour deux
%    estimations Monte Carlo independantes de la meme quantite.
%
%  SORTIE
%    ok - true si tous les points compares sont compatibles.
%
%  Auteur : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

projectRoot = fileparts(mfilename('fullpath'));
refDir      = fullfile(projectRoot, 'results', 'csv');
if nargin < 1 || isempty(newCsvDir), newCsvDir = refDir; end

REF = { ...
    'S1_awgn_validation_20260614_212717.csv'
    'S2_eva_reference_120kmh_20260614_212717.csv'
    'S3_waveform_speed_comparison_20260629_160548.csv'
    'S4_path_count_impact_20260629_160548.csv'
    'S5_delay_spread_impact_20260629_160548.csv'
    'S6_extreme_doppler_leo_20260629_160548.csv'
    'S7_qam_order_impact_20260629_160548.csv'
    'S8_cp_vs_rcp_otfs_20260629_160548.csv'
    };

KEYS = {'waveform','cp_mode','speed_kmh','qam_order','P','tau_max_us','EbN0_dB'};

fprintf('\n');
fprintf('==============================================================\n');
fprintf(' VERIFICATION DES RESULTATS\n');
fprintf('==============================================================\n');
fprintf('  Reference : %s\n', refDir);
fprintf('  Compare a : %s\n', newCsvDir);
fprintf('  Critere   : recouvrement des intervalles de confiance a 95 %%\n\n');

ok        = true;
nTested   = 0;
nMismatch = 0;

for k = 1:numel(REF)
    refFile = fullfile(refDir, REF{k});
    if ~isfile(refFile)
        fprintf('  [MANQUE] reference : %s\n', REF{k});
        ok = false;
        continue;
    end

    prefix  = regexprep(REF{k}, '_\d{8}_\d{6}\.csv$', '');
    cand    = dir(fullfile(newCsvDir, [prefix '_*.csv']));
    cand    = cand(~strcmp({cand.name}, REF{k}));   % exclure la reference
    if isempty(cand)
        fprintf('  [ignore]  %s : aucun CSV a comparer\n', prefix);
        continue;
    end
    [~, iNew] = max([cand.datenum]);
    newFile   = fullfile(cand(iNew).folder, cand(iNew).name);

    Tref = readtable(refFile);
    Tnew = readtable(newFile);

    keys = intersect(KEYS, intersect(Tref.Properties.VariableNames, ...
                                     Tnew.Properties.VariableNames), 'stable');

    nBad = 0; nOk = 0;
    for r = 1:height(Tref)
        m = true(height(Tnew), 1);
        for kk = 1:numel(keys)
            cr = Tref.(keys{kk})(r);
            cn = Tnew.(keys{kk});
            if iscell(cr) || isstring(cr) || ischar(cr)
                m = m & strcmp(string(cn), string(cr));
            else
                m = m & (abs(cn - cr) < 1e-9);
            end
        end
        j = find(m, 1);
        if isempty(j), continue; end

        nTested = nTested + 1;
        aLo = Tref.CI95_low(r);  aHi = Tref.CI95_high(r);
        bLo = Tnew.CI95_low(j);  bHi = Tnew.CI95_high(j);

        if any(isnan([aLo aHi bLo bHi]))
            nOk = nOk + 1;
            continue;
        end
        if aLo <= bHi && bLo <= aHi
            nOk = nOk + 1;
        else
            nBad = nBad + 1;
            if nBad <= 5
                desc = strjoin(arrayfun(@(x) sprintf('%s=%s', keys{x}, ...
                    local_str(Tref.(keys{x})(r))), 1:numel(keys), ...
                    'UniformOutput', false), ' ');
                fprintf('      ECART  %s\n', desc);
                fprintf('             ref = %.3e [%.2e,%.2e]  |  nouveau = %.3e [%.2e,%.2e]\n', ...
                    Tref.BER(r), aLo, aHi, Tnew.BER(j), bLo, bHi);
            end
        end
    end

    nMismatch = nMismatch + nBad;
    if nBad == 0
        fprintf('  [OK]      %-38s %3d/%3d points compatibles\n', prefix, nOk, nOk + nBad);
    else
        fprintf('  [ECART]   %-38s %3d/%3d points compatibles, %d ecart(s)\n', ...
            prefix, nOk, nOk + nBad, nBad);
        ok = false;
        if nBad > 5
            fprintf('             (%d ecarts supplementaires non detailles)\n', nBad - 5);
        end
    end
end

fprintf('\n--------------------------------------------------------------\n');
if ok
    fprintf(' RESULTAT : %d points verifies, tous compatibles a 95 %%.\n', nTested);
else
    fprintf(' RESULTAT : %d ecart(s) sur %d points verifies.\n', nMismatch, nTested);
    fprintf(' Un ecart isole est possible aux tres faibles BER (comptage\n');
    fprintf(' d''erreurs inferieur a la trentaine). Un ecart systematique\n');
    fprintf(' signale une divergence reelle du modele ou des parametres.\n');
end
fprintf('--------------------------------------------------------------\n\n');
end


function s = local_str(v)
if iscell(v),        s = char(v{1});
elseif isstring(v),  s = char(v);
elseif ischar(v),    s = v;
else,                s = num2str(v);
end
end
