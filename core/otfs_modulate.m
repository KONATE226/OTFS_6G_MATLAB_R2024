function [tx, state] = otfs_modulate(Xdd, params)
%OTFS_MODULATE Build an MC-OTFS time-domain block from a DD grid.
% Purpose:
%   Implement ISFFT, OFDM/Heisenberg modulation and CP insertion.
% Inputs:
%   Xdd - N-by-Msc delay-Doppler grid.
%   params - simulation parameter structure.
% Outputs:
%   tx - transmit samples with CP.
%   state - structure with intermediate Xtf and time grid.
% Assumptions:
%   Rectangular pulses and row-wise OFDM symbols.
% Dependencies:
%   MATLAB base FFT functions.

Xtf = isfft2_otfs(Xdd);
timeGrid = ifft(Xtf, params.Msc, 2) * sqrt(params.Msc);

switch upper(string(params.cpMode))
    case "CP"
        txMat = add_cp(timeGrid, params.lCP);
        tx = reshape(txMat.', [], 1);
    case "RCP"
        block = reshape(timeGrid.', [], 1);
        tx = add_cp(block, params.lCP);
    otherwise
        error('Unsupported cpMode: %s', params.cpMode);
end

state = struct('Xtf', Xtf, 'timeGrid', timeGrid);
end
