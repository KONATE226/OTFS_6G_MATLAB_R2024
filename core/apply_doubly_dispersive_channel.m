function y = apply_doubly_dispersive_channel(x, ch, params)
%APPLY_DOUBLY_DISPERSIVE_CHANNEL Apply time-varying multipath channel.
% Purpose:
%   Generate received samples from path delays, gains and Doppler shifts.
% Inputs:
%   x - transmit sample vector.
%   ch - channel structure.
%   params - simulation parameter structure.
% Outputs:
%   y - received sample vector.
% Assumptions:
%   Integer delay samples are used; Doppler phase is sample-dependent.
% Dependencies:
%   MATLAB base functions only.

x = x(:);
fs = params.B;
L = numel(x);
maxDelay = max(ch.lDelay);
y = zeros(L + maxDelay, 1);
n = (0:L-1).';
t = n / fs;
for p = 1:ch.P
    d = ch.lDelay(p);
    phase = exp(1j * 2*pi * ch.doppler_hz(p) * t);
    xp = ch.gains(p) * x .* phase;
    y(d+1:d+L) = y(d+1:d+L) + xp;
end
end
