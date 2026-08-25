function symbols = qam_mod_bits(bits, Mqam)
%QAM_MOD_BITS Map bits to unit-average-power square QAM symbols.
% Purpose:
%   Convert a column bit vector into complex QAM symbols.
% Inputs:
%   bits - column vector containing 0/1 bits.
%   Mqam - QAM order, e.g., 4, 16, 64.
% Outputs:
%   symbols - complex QAM column vector.
% Assumptions:
%   length(bits) is a multiple of log2(Mqam).
% Dependencies:
%   Communications Toolbox: qammod.

bits = bits(:);
bps = log2(Mqam);
if mod(numel(bits), bps) ~= 0
    error('Number of bits must be a multiple of log2(Mqam).');
end
symbols = qammod(bits, Mqam, 'InputType', 'bit', 'UnitAveragePower', true);
symbols = symbols(:);
end
