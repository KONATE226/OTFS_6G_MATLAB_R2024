function opsPerSymbol = mp_complexity_model(params)
%MP_COMPLEXITY_MODEL Estimate MP detector operations per symbol.
% Purpose:
%   Provide complexity reference for OTFS Message Passing detection.
% Inputs:
%   params - simulation parameter structure with P, Ni, qamOrder, nIterMP.
% Outputs:
%   opsPerSymbol - approximate operations per detected symbol.
% Assumptions:
%   Complexity O(nIter * S * |A|), with S=P(2Ni+1).
% Dependencies:
%   MATLAB base functions only.

if ~isfield(params, 'nIterMP') || isempty(params.nIterMP)
    params.nIterMP = 20;
end
S = params.P * (2*params.Ni + 1);
opsPerSymbol = params.nIterMP * S * params.qamOrder;
end
