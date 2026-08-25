function [delays_s, powers_lin] = eva_profile(P, tauMaxUs)
%EVA_PROFILE Return an EVA-like delay/power profile.
% Purpose:
%   Provide manual EVA profile and support reduced path subsets.
% Inputs:
%   P - number of paths to retain: 1, 3, 6, or 9.
%   tauMaxUs - optional maximum delay spread in microseconds.
% Outputs:
%   delays_s - P-by-1 path delays in seconds.
%   powers_lin - P-by-1 normalized linear powers.
% Assumptions:
%   Reduced subsets use the first P EVA taps and are renormalized.
% Dependencies:
%   MATLAB base functions only.

if nargin < 1 || isempty(P), P = 9; end
if nargin < 2 || isempty(tauMaxUs), tauMaxUs = 2.51; end

delays_ns_all = [0 30 150 310 370 710 1090 1730 2510].';
powers_db_all = [0 -1.5 -1.4 -3.6 -0.6 -9.1 -7.0 -12.0 -16.9].';
if P > numel(delays_ns_all)
    error('P must not exceed 9 for the EVA profile.');
end

delays_ns = delays_ns_all(1:P);
powers_db = powers_db_all(1:P);
if max(delays_ns) > 0
    delays_ns = delays_ns * (tauMaxUs * 1000 / max(delays_ns));
end

delays_s = delays_ns * 1e-9;
powers_lin = 10.^(powers_db / 10);
powers_lin = powers_lin / sum(powers_lin);
end
