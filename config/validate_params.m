function params = validate_params(params)
%VALIDATE_PARAMS Validate and complete simulation parameters.
% Purpose:
%   Ensure consistent parameter values before simulations start.
% Inputs:
%   params - parameter structure.
% Outputs:
%   params - validated and completed structure.
% Assumptions:
%   N and Msc are positive integers; qamOrder is a power of two.
% Dependencies:
%   MATLAB base functions only.

requiredFields = {'N','Msc','deltaF','fc','qamOrder','EbN0dB','numFrames'};
for i = 1:numel(requiredFields)
    if ~isfield(params, requiredFields{i})
        error('Missing parameter field: %s', requiredFields{i});
    end
end

assert(params.N > 0 && params.Msc > 0, 'N and Msc must be positive.');
assert(abs(log2(params.qamOrder) - round(log2(params.qamOrder))) < eps, 'qamOrder must be a power of two.');
assert(params.deltaF > 0 && params.fc > 0, 'deltaF and fc must be positive.');

params.bitsPerSymbol = log2(params.qamOrder);
params.numQamSymbols = params.N * params.Msc;
params.numBitsPerFrame = params.numQamSymbols * params.bitsPerSymbol;
params.B = params.Msc * params.deltaF;
params.T = 1 / params.deltaF;
params.Tf = params.N * params.T;
if ~isfield(params, 'tauMaxUs') || isempty(params.tauMaxUs)
    params.tauMaxUs = 2.51;
end
params.lCP = max(1, ceil(params.tauMaxUs * 1e-6 * params.B));

if params.lCP >= params.Msc
    warning('CP length lCP=%d is large relative to Msc=%d. Check tauMaxUs and deltaF.', params.lCP, params.Msc);
end

if params.speedKmh >= 27000 && params.deltaF == 15e3
    warning(['LEO/high-speed case with DeltaF=15 kHz is exploratory. ', ...
        'Operational NTN studies should use adapted numerology and Doppler compensation.']);
end
end
