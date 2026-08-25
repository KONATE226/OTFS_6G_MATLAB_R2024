function bits = qam_demod_bits(symbols, Mqam)
%QAM_DEMOD_BITS Hard-demodulate QAM symbols into bits.
% Purpose:
%   Convert complex QAM symbols into a column bit vector.
% Inputs:
%   symbols - complex QAM symbols.
%   Mqam - QAM order.
% Outputs:
%   bits - column vector of demodulated bits.
% Assumptions:
%   UnitAveragePower=true was used at the transmitter.
% Dependencies:
%   Communications Toolbox: qamdemod.

symbols = symbols(:);
bits = qamdemod(symbols, Mqam, 'OutputType', 'bit', 'UnitAveragePower', true);
bits = bits(:);
end
