function Xdd = sfft2_otfs(Xtf)
%SFFT2_OTFS Compute the inverse operation of ISFFT2_OTFS.
% Purpose:
%   Transform symbols from time-frequency domain back to delay-Doppler domain.
% Inputs:
%   Xtf - N-by-Msc time-frequency grid.
% Outputs:
%   Xdd - N-by-Msc delay-Doppler grid.
% Assumptions:
%   Must satisfy sfft2_otfs(isfft2_otfs(Xdd)) approximately Xdd.
% Dependencies:
%   MATLAB base FFT functions.

[N, Msc] = size(Xtf);
Xdd = ifft(fft(Xtf, [], 1), [], 2) .* sqrt(N * Msc);
end
