function [Ydd, state] = otfs_demodulate(rx, params)
%OTFS_DEMODULATE Demodulate an MC-OTFS block into DD observations.
% Purpose:
%   Implement CP removal, Wigner/FFT demodulation and SFFT.
% Inputs:
%   rx - received samples.
%   params - simulation parameter structure.
% Outputs:
%   Ydd - N-by-Msc delay-Doppler received grid.
%   state - structure with intermediate time and TF grids.
% Assumptions:
%   Perfect timing synchronization.
% Dependencies:
%   MATLAB base FFT functions.

switch upper(string(params.cpMode))
    case "CP"
        rowLen = params.Msc + params.lCP;
        rxMatCp = reshape(rx(1:params.N*rowLen), rowLen, params.N).';
        rxMat = remove_cp(rxMatCp, params.lCP);
    case "RCP"
        blockLen = params.N * params.Msc;
        block = remove_cp(rx(:), params.lCP, blockLen);
        rxMat = reshape(block, params.Msc, params.N).';
    otherwise
        error('Unsupported cpMode: %s', params.cpMode);
end

Ytf = fft(rxMat, params.Msc, 2) / sqrt(params.Msc);
Ydd = sfft2_otfs(Ytf);
state = struct('rxMat', rxMat, 'Ytf', Ytf);
end
