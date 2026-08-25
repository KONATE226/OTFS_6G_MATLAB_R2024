function [rxBits, meta] = sc_fde_chain(txBits, ch, params, EbN0dB)
%SC_FDE_CHAIN Simulate one uncoded single-carrier frame with per-block FDE.
% Purpose:
%   Provide Single-Carrier reference using a per-sub-block, Doppler-aware FDE.
%   CORRECTION : au lieu d'egaliser tout le bloc de N*Msc echantillons (~1 ms)
%   avec une reponse de canal statique (t=0), on egalise par sous-blocs courts
%   de Msc echantillons, chacun avec une CSI calculee a son instant central
%   (incluant le Doppler). Cela supprime le plancher d'erreur non-physique
%   du a la derive de phase Doppler sur la duree du bloc.
% Inputs:
%   txBits - transmitted bit column vector.
%   ch - channel structure (doit contenir ch.doppler_hz et ch.lDelay).
%   params - simulation parameters.
%   EbN0dB - Eb/N0 value.
% Outputs:
%   rxBits - detected bit column vector.
%   meta - structure with noise variance.
% Note:
%   Avec un faible etalement de retard (lDelay petit), la convolution reste
%   quasi-circulaire par sous-bloc ; la fuite inter-sous-blocs est negligeable.
% Dependencies:
%   Communications Toolbox for QAM.

symbols = qam_mod_bits(txBits, params.qamOrder);
tx = add_cp(symbols, params.lCP);
rxChan = apply_doubly_dispersive_channel(tx, ch, params);
rxChan = rxChan(1:numel(tx));
[rxNoisy, sigma2] = add_awgn_ebn0(rxChan, EbN0dB, log2(params.qamOrder), ...
    params.includeCpInNoiseCalibration, params.N*params.Msc, numel(tx));
rxBlock = remove_cp(rxNoisy, params.lCP, params.N*params.Msc);

% ----------------------------------------------------------------------
% FDE par sous-bloc court (Msc echantillons) avec CSI Doppler-aware
% ----------------------------------------------------------------------
fs   = params.B;
Msc  = params.Msc;
L    = params.N * Msc;
xhat = complex(zeros(L, 1));
for n = 0:params.N-1
    idx = n*Msc + (1:Msc);
    tn  = (params.lCP + n*Msc + Msc/2) / fs;            % instant central du sous-bloc
    hTime = complex(zeros(Msc, 1));
    for p = 1:ch.P
        d = mod(ch.lDelay(p), Msc);
        hTime(d+1) = hTime(d+1) + ch.gains(p) * exp(1j*2*pi*ch.doppler_hz(p)*tn);
    end
    Hf = fft(hTime, Msc);
    Yb = fft(rxBlock(idx), Msc);
    xhat(idx) = ifft(Yb .* conj(Hf) ./ (abs(Hf).^2 + sigma2), Msc);
end

rxBits = qam_demod_bits(xhat, params.qamOrder);
meta = struct('sigma2', sigma2);
end