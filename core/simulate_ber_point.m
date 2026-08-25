function row = simulate_ber_point(params)
%SIMULATE_BER_POINT Simulate one BER point for a selected waveform.
% Purpose:
%   Estimate BER for OTFS, OFDM or SC at one Eb/N0 and scenario condition.
% Inputs:
%   params - simulation structure containing waveform and EbN0dB.
% Outputs:
%   row - one-row table with standard reporting columns.
% Assumptions:
%   Main OTFS uses an equivalent sparse delay-Doppler channel matrix and
%   perfect CSI. Detector selected by params.detector ('LMMSE' or 'MP').
% Dependencies:
%   Communications Toolbox; sparse linear algebra.
%
% MODIFICATION (test exploratoire MP) :
%   La ligne originale câblait lmmse_detector en dur.
%   Ce fichier ajoute un aiguillage params.detector = 'LMMSE' | 'MP'.
%   Le reste du code est IDENTIQUE à la version originale.

tStart = tic;
params = validate_params(params);
if ~isfield(params, 'scenario_id'), params.scenario_id = "SX"; end
if ~isfield(params, 'cpMode'), params.cpMode = 'CP'; end
if ~isfield(params, 'EbN0dBPoint'), params.EbN0dBPoint = params.EbN0dB(1); end

% Détecteur par défaut si non spécifié
if ~isfield(params, 'detector') || isempty(params.detector)
    params.detector = 'LMMSE';
end
detectorName = upper(string(params.detector));

nErr = 0;
nBits = 0;
for frame = 1:params.numFrames
    txBits = randi([0 1], params.numBitsPerFrame, 1);
    ch = generate_dd_channel(params);
    switch upper(string(params.waveform))
        case "OTFS"
            txSymbols = qam_mod_bits(txBits, params.qamOrder);
            H = build_dd_channel_matrix(ch, params);
            yClean = H * txSymbols;
            [y, sigma2] = add_awgn_ebn0(yClean, params.EbN0dBPoint, ...
                log2(params.qamOrder), false);
            if isfield(params, 'csiErrorStd') && params.csiErrorStd > 0
                density = max(nnz(H)/numel(H), 1e-4);
                Hdet = H + params.csiErrorStd * ...
                    sprandn(size(H,1), size(H,2), density);
            else
                Hdet = H;
            end
            % ── AIGUILLAGE DÉTECTEUR ──────────────────────────────────────
            switch detectorName
                case 'LMMSE'
                    xhat = lmmse_detector(y, Hdet, sigma2);
                case 'MP'
                    xhat = mp_detector(y, Hdet, sigma2, params);
                otherwise
                    warning('Détecteur inconnu "%s", LMMSE utilisé par défaut.', ...
                        detectorName);
                    xhat = lmmse_detector(y, Hdet, sigma2);
            end
            % ─────────────────────────────────────────────────────────────
            rxBits = qam_demod_bits(xhat, params.qamOrder);
        case "OFDM"
            [rxBits, ~] = ofdm_chain(txBits, ch, params, params.EbN0dBPoint);
        case {"SC", "SINGLECARRIER", "SINGLE_CARRIER"}
            [rxBits, ~] = sc_fde_chain(txBits, ch, params, params.EbN0dBPoint);
        otherwise
            error('Unsupported waveform: %s', params.waveform);
    end
    nErr  = nErr  + sum(txBits ~= rxBits(1:numel(txBits)));
    nBits = nBits + numel(txBits);
    if nErr >= params.stopAtErrors
        break;
    end
end

ber = nErr / max(nBits, 1);
[ciLow, ciHigh] = local_binomial_ci95(nErr, nBits);
[eta, ~] = spectral_efficiency_cp_rcp(params, params.cpMode);
if strcmpi(params.waveform, 'OTFS')
    S = params.P * (2*params.Ni + 1);
    complexityOps = (params.N * params.Msc) * S^2;
elseif strcmpi(params.waveform, 'OFDM')
    complexityOps = 5 * log2(params.Msc) * 2 + 10;
else
    complexityOps = 3 * (5 * log2(params.Msc) * 2 + 10);
end
energyBit = complexityOps * params.EopJ / log2(params.qamOrder);

row = table(string(params.scenario_id), string(params.waveform), ...
    string(params.cpMode), ...
    params.speedKmh, params.qamOrder, params.P, params.tauMaxUs, ...
    params.EbN0dBPoint, ...
    ber, nBits, nErr, ciLow, ciHigh, toc(tStart), eta, ...
    complexityOps, energyBit, ...
    'VariableNames', {'scenario_id','waveform','cp_mode','speed_kmh', ...
    'qam_order','P','tau_max_us','EbN0_dB','BER','Nbits','Nerrors', ...
    'CI95_low','CI95_high','runtime_s','spectral_efficiency', ...
    'complexity_ops_per_symbol','energy_per_bit_J'});
end

function [lo, hi] = local_binomial_ci95(k, n)
if n <= 0, lo = NaN; hi = NaN; return; end
p  = k / n;
z  = 1.96;
se = sqrt(max(p*(1-p), eps) / n);
lo = max(0, p - z*se);
hi = min(1, p + z*se);
end
