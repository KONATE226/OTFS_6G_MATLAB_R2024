function T = complexity_energy_model(params)
%COMPLEXITY_ENERGY_MODEL Estimate operations and energy per bit.
% Purpose:
%   Compare OFDM-ZF, SC-FDE, OTFS-MP and OTFS-LMMSE complexity.
% Inputs:
%   params - simulation parameter structure.
% Outputs:
%   T - table with complexity and energy estimates.
% Assumptions:
%   Counts are analytical estimates for thesis comparison, not CPU profiling.
% Dependencies:
%   MATLAB table support.

N = params.N;
Msc = params.Msc;
S = params.P * (2*params.Ni + 1);
bps = log2(params.qamOrder);

ofdmOps = 5 * log2(Msc) * 2 + 10;
scOps = 3 * ofdmOps;
mpOps = mp_complexity_model(params);
lmmseOps = (N*Msc) * S^2;

systems = ["OFDM-ZF"; "SC-FDE"; "OTFS-MP"; "OTFS-LMMSE"];
ops = [ofdmOps; scOps; mpOps; lmmseOps];
relative = ops / ofdmOps;
energyPerBit = ops * params.EopJ / bps;
T = table(systems, ops, relative, energyPerBit, ...
    'VariableNames', {'system','complexity_ops_per_symbol','relative_to_ofdm','energy_per_bit_J'});
end
