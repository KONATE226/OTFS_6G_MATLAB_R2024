function run_all_tests()
%RUN_ALL_TESTS  Tests unitaires du projet OTFS_6G_MATLAB_R2024.
%
%  BUT
%    Verifier les briques elementaires de la chaine avant toute simulation :
%    mapping QAM, inversibilite ISFFT/SFFT, insertion/retrait du prefixe
%    cyclique, coherence dimensionnelle des trois chaines, et conformite du
%    BER AWGN a la courbe theorique 4-QAM.
%
%  UTILISATION
%    >> startup_otfs_project
%    >> run_all_tests
%
%  NOTE
%    Cette version regroupe les cinq tests en sous-fonctions locales d'un
%    fichier unique. La version precedente appelait cinq fichiers separes
%    (test_qam_mapping.m, test_isfft_sfft_inverse.m, test_cp_insert_remove.m,
%    test_dimensions_all_chains.m, test_awgn_theory_s1.m) ; le regroupement
%    supprime toute possibilite d'appel vers un fichier absent.
%
%  Auteur : KONATE Abdoul Kayoum — Memoire de Master, UJKZ/LAMI, 2026

fprintf('\n');
fprintf('==============================================================\n');
fprintf(' TESTS UNITAIRES — OTFS_6G_MATLAB_R2024\n');
fprintf('==============================================================\n\n');

tests = { ...
    'Mapping / demapping QAM',            @test_qam_mapping
    'Inversibilite ISFFT / SFFT',         @test_isfft_sfft_inverse
    'Prefixe cyclique CP et RCP',         @test_cp_insert_remove
    'Dimensions des trois chaines',       @test_dimensions_all_chains
    'BER AWGN contre theorie 4-QAM',      @test_awgn_theory_s1
    };

nPass = 0;
nFail = 0;
for k = 1:size(tests, 1)
    fprintf('  [%d/%d] %-38s ', k, size(tests,1), tests{k,1});
    try
        tests{k,2}();
        fprintf('OK\n');
        nPass = nPass + 1;
    catch ME
        fprintf('ECHEC\n');
        fprintf('        %s\n', ME.message);
        nFail = nFail + 1;
    end
end

fprintf('\n--------------------------------------------------------------\n');
if nFail == 0
    fprintf(' RESULTAT : %d tests reussis.\n', nPass);
else
    fprintf(' RESULTAT : %d reussis, %d echoue(s).\n', nPass, nFail);
    error('run_all_tests:failed', '%d test(s) en echec.', nFail);
end
fprintf('--------------------------------------------------------------\n\n');
end


%% =====================================================================
function test_qam_mapping()
%  Le demapping doit restituer exactement les bits emis en l'absence de bruit.
for M = [4 16 64]
    nb   = log2(M);
    bits = randi([0 1], 512 * nb, 1);
    sym  = qam_mod_bits(bits, M);
    rec  = qam_demod_bits(sym, M);
    assert(numel(rec) == numel(bits), ...
        'QAM M=%d : longueur restituee %d au lieu de %d', M, numel(rec), numel(bits));
    assert(isequal(rec(:), bits(:)), ...
        'QAM M=%d : bits non restitues a l''identique.', M);
    p = mean(abs(sym).^2);
    assert(abs(p - 1) < 0.05, ...
        'QAM M=%d : puissance moyenne %.4f, attendue ~1 (UnitAveragePower).', M, p);
end
end


%% =====================================================================
function test_isfft_sfft_inverse()
%  SFFT doit etre l'inverse exacte de l'ISFFT.
N = 16; Msc = 32;
X    = randn(N, Msc) + 1j * randn(N, Msc);
Xrec = sfft2_otfs(isfft2_otfs(X));
err  = max(abs(X(:) - Xrec(:)));
assert(err < 1e-10, ...
    'ISFFT/SFFT : erreur de reconstruction %.3e, seuil 1e-10.', err);
end


%% =====================================================================
function test_cp_insert_remove()
%  Le retrait du prefixe cyclique doit restituer le bloc d'origine,
%  dans les deux modes CP (par symbole) et RCP (par trame).
lCP = 2;

% Mode CP : matrice N x Msc, un prefixe par ligne
N = 16; Msc = 32;
Xm  = randn(N, Msc) + 1j * randn(N, Msc);
Ym  = add_cp(Xm, lCP);
assert(size(Ym, 2) == Msc + lCP, ...
    'CP : largeur %d apres insertion, attendue %d.', size(Ym,2), Msc + lCP);
Xr  = remove_cp(Ym, lCP);
assert(max(abs(Xm(:) - Xr(:))) < 1e-12, 'CP : bloc non restitue.');

% Mode RCP : vecteur, un seul prefixe pour toute la trame
v  = randn(N * Msc, 1) + 1j * randn(N * Msc, 1);
w  = add_cp(v, lCP);
assert(numel(w) == numel(v) + lCP, ...
    'RCP : longueur %d apres insertion, attendue %d.', numel(w), numel(v) + lCP);
vr = remove_cp(w, lCP, numel(v));
assert(max(abs(v(:) - vr(:))) < 1e-12, 'RCP : bloc non restitue.');
end


%% =====================================================================
function test_dimensions_all_chains()
%  Les trois chaines doivent restituer un vecteur de bits de la bonne taille.
params = default_params("fast_test");
params = validate_params(params);
params.P        = 9;
params.speedKmh = 120;
params.Ni       = 1;

nBits  = params.numBitsPerFrame;
txBits = randi([0 1], nBits, 1);
ch     = generate_dd_channel(params);

% Chaine OTFS : passage par la matrice DD equivalente
Xdd = qam_mod_bits(txBits, params.qamOrder);
H   = build_dd_channel_matrix(ch, params);
assert(all(size(H) == [params.N * params.Msc, params.N * params.Msc]), ...
    'OTFS : matrice H de taille %dx%d, attendue %dx%d.', ...
    size(H,1), size(H,2), params.N * params.Msc, params.N * params.Msc);
y    = H * Xdd;
xh   = lmmse_detector(y, H, 1e-6);
rxO  = qam_demod_bits(xh, params.qamOrder);
assert(numel(rxO) >= nBits, 'OTFS : %d bits restitues, attendus >= %d.', numel(rxO), nBits);

% Chaine OFDM
rxF = ofdm_chain(txBits, ch, params, 20);
assert(numel(rxF) >= nBits, 'OFDM : %d bits restitues, attendus >= %d.', numel(rxF), nBits);

% Chaine SC-FDE
rxS = sc_fde_chain(txBits, ch, params, 20);
assert(numel(rxS) >= nBits, 'SC-FDE : %d bits restitues, attendus >= %d.', numel(rxS), nBits);

% Modulateur / demodulateur OTFS explicite (non utilise dans la boucle BER,
% mais valide ici car documente au chapitre Implementation du memoire)
Xgrid = reshape(Xdd, params.N, params.Msc);
tx    = otfs_modulate(Xgrid, params);
Ydd   = otfs_demodulate(tx, params);
assert(all(size(Ydd) == [params.N, params.Msc]), ...
    'OTFS mod/demod : grille %dx%d, attendue %dx%d.', ...
    size(Ydd,1), size(Ydd,2), params.N, params.Msc);
assert(max(abs(Xgrid(:) - Ydd(:))) < 1e-9, ...
    'OTFS mod/demod : la chaine n''est pas transparente en canal ideal.');
end


%% =====================================================================
function test_awgn_theory_s1()
%  En AWGN mono-trajet, le BER OTFS doit suivre la courbe theorique 4-QAM.
params = default_params("fast_test");
params.scenario_id = "TEST";
params.waveform    = 'OTFS';
params.cpMode      = 'CP';
params.qamOrder    = 4;
params.P           = 1;
params.speedKmh    = 0;
params.tauMaxUs    = 0;
params.Ni          = 0;
params.numFrames   = 200;
params.stopAtErrors = inf;

for eb = [4 6]
    params.EbN0dBPoint = eb;
    row  = simulate_ber_point(params);
    theo = theoretical_qpsk_ber(eb);
    if row.BER == 0
        continue;   % sous le plancher : rien a conclure
    end
    ratio = row.BER / theo;
    assert(ratio > 0.5 && ratio < 2.0, ...
        ['AWGN a %g dB : BER simule %.3e contre theorique %.3e ' ...
         '(rapport %.2f, tolerance [0,5 ; 2,0]).'], eb, row.BER, theo, ratio);
end
end
