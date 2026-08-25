function ch = generate_dd_channel(params)
%GENERATE_DD_CHANNEL Generate a sparse delay-Doppler channel description.
% Purpose:
%   Draw EVA-like path delays, gains and Doppler shifts.
% Inputs:
%   params - simulation parameter structure.
% Outputs:
%   ch - channel structure with physical and discrete parameters.
% Assumptions:
%   Jakes-like Doppler nu_i = nu_max*cos(theta_i), theta_i uniform in [0, pi].
% Dependencies:
%   MATLAB base random functions.

[delays_s, powers_lin] = eva_profile(params.P, params.tauMaxUs);
P = numel(delays_s);
speed_mps = params.speedKmh / 3.6;
nuMax = speed_mps / params.c * params.fc;
theta = pi * rand(P, 1);
doppler_hz = nuMax * cos(theta);

if isfield(params, 'forceIntegerDoppler') && params.forceIntegerDoppler
    dopplerBinHz = 1 / params.Tf;
    doppler_hz = round(doppler_hz / dopplerBinHz) * dopplerBinHz;
end

gains = sqrt(powers_lin/2) .* (randn(P,1) + 1j*randn(P,1));
gains = gains / sqrt(sum(abs(gains).^2));

lDelay = mod(round(delays_s * params.B), params.Msc);
kDopplerFloat = doppler_hz * params.Tf;
kDopplerInt = round(kDopplerFloat);
kDopplerFrac = kDopplerFloat - kDopplerInt;

ch = struct();
ch.P = P;
ch.delays_s = delays_s(:);
ch.powers_lin = powers_lin(:);
ch.gains = gains(:);
ch.nuMax = nuMax;
ch.doppler_hz = doppler_hz(:);
ch.lDelay = lDelay(:);
ch.kDopplerFloat = kDopplerFloat(:);
ch.kDopplerInt = kDopplerInt(:);
ch.kDopplerFrac = kDopplerFrac(:);
end
