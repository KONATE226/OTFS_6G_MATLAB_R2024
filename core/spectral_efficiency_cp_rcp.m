function [eta, etaOh] = spectral_efficiency_cp_rcp(params, cpMode)
%SPECTRAL_EFFICIENCY_CP_RCP Compute CP/RCP spectral efficiency.
% Purpose:
%   Quantify cyclic-prefix overhead for CP-OTFS and RCP-OTFS.
% Inputs:
%   params - simulation parameter structure.
%   cpMode - 'CP' or 'RCP'.
% Outputs:
%   eta - spectral efficiency in bit/s/Hz for uncoded QAM.
%   etaOh - overhead efficiency factor.
% Assumptions:
%   No coding, no pilots, only CP overhead considered.
% Dependencies:
%   MATLAB base functions only.

bps = log2(params.qamOrder);
switch upper(string(cpMode))
    case "CP"
        etaOh = params.Msc / (params.Msc + params.lCP);
    case "RCP"
        etaOh = (params.N * params.Msc) / (params.N * params.Msc + params.lCP);
    otherwise
        error('Unsupported cpMode: %s', cpMode);
end
eta = bps * etaOh;
end
