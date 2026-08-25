function [rxBits, meta] = ofdm_chain(txBits, ch, params, EbN0dB)
%OFDM_CHAIN Simulate one uncoded OFDM frame with per-symbol FDE.
% Purpose:
%   Provide OFDM reference under the same EVA-like time-varying channel.
%   CORRECTION : l'egaliseur utilise une reponse de canal calculee AU CENTRE
%   DE CHAQUE SYMBOLE OFDM (CSI parfaite par symbole, incluant le Doppler).
%   Cela rend la comparaison symetrique a OTFS (qui dispose d'une CSI
%   parfaite Doppler-aware via la matrice H), et supprime le plancher
%   d'erreur non-physique du a la derive de phase inter-symboles.
% Inputs:
%   txBits - transmitted bit column vector.
%   ch - channel structure (doit contenir ch.doppler_hz et ch.lDelay).
%   params - simulation parameters.
%   EbN0dB - Eb/N0 value.
% Outputs:
%   rxBits - detected bit column vector.
%   meta - structure with noise variance.
% Dependencies:
%   Communications Toolbox for QAM.

symbols = qam_mod_bits(txBits, params.qamOrder);
X = reshape(symbols, params.N, params.Msc);
timeGrid = ifft(X, params.Msc, 2) * sqrt(params.Msc);
txMat = add_cp(timeGrid, params.lCP);
tx = reshape(txMat.', [], 1);

rxChan = apply_doubly_dispersive_channel(tx, ch, params);
rxChan = rxChan(1:numel(tx));
[rxNoisy, sigma2] = add_awgn_ebn0(rxChan, EbN0dB, log2(params.qamOrder), ...
    params.includeCpInNoiseCalibration, params.N*params.Msc, numel(tx));

rowLen = params.Msc + params.lCP;
rxMatCp = reshape(rxNoisy(1:params.N*rowLen), rowLen, params.N).';
rxMat = remove_cp(rxMatCp, params.lCP);
Y = fft(rxMat, params.Msc, 2) / sqrt(params.Msc);

% ----------------------------------------------------------------------
% CSI Doppler-aware PAR SYMBOLE OFDM (symetrique a la CSI parfaite d'OTFS)
% ----------------------------------------------------------------------
fs   = params.B;
Xhat = complex(zeros(params.N, params.Msc));
for n = 0:params.N-1
    tn = (n*rowLen + params.lCP + params.Msc/2) / fs;   % temps central du symbole n
    hTime = complex(zeros(params.Msc, 1));
    for p = 1:ch.P
        d = mod(ch.lDelay(p), params.Msc);
        hTime(d+1) = hTime(d+1) + ch.gains(p) * exp(1j*2*pi*ch.doppler_hz(p)*tn);
    end
    Hf = fft(hTime, params.Msc).';
    if strcmpi(params.equalizer, 'ZF')
        Xhat(n+1,:) = Y(n+1,:) ./ (Hf + 1e-12);
    else
        Xhat(n+1,:) = Y(n+1,:) .* conj(Hf) ./ (abs(Hf).^2 + sigma2);
    end
end

rxBits = qam_demod_bits(Xhat(:), params.qamOrder);
meta = struct('sigma2', sigma2);
end