function Xtf = isfft2_otfs(Xdd)
%ISFFT2_OTFS Compute the separable OTFS ISFFT.
% Purpose:
%   Transform symbols from delay-Doppler domain to time-frequency domain.
% Inputs:
%   Xdd - N-by-Msc delay-Doppler grid.
% Outputs:
%   Xtf - N-by-Msc time-frequency grid.
% Assumptions:
%   Rectangular pulses and unitary normalization.
% Dependencies:
%   MATLAB base FFT functions.

[N, Msc] = size(Xdd);
Xtf = ifft(fft(Xdd, [], 2), [], 1) ./ sqrt(N * Msc);
end
