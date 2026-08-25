function y = add_cp(x, lCP)
%ADD_CP Add a cyclic prefix to a vector or each row of a matrix.
% Purpose:
%   Insert CP samples for OTFS/OFDM/SC simulations.
% Inputs:
%   x - vector or matrix. For a matrix, CP is added row-wise.
%   lCP - cyclic prefix length in samples.
% Outputs:
%   y - signal with cyclic prefix.
% Assumptions:
%   lCP is smaller than the dimension along which CP is added.
% Dependencies:
%   MATLAB base functions only.

if lCP < 0
    error('lCP must be non-negative.');
end
if isvector(x)
    x = x(:);
    if lCP == 0
        y = x;
    else
        if lCP > numel(x), error('lCP exceeds vector length.'); end
        y = [x(end-lCP+1:end); x];
    end
else
    if lCP == 0
        y = x;
    else
        if lCP > size(x,2), error('lCP exceeds row length.'); end
        y = [x(:, end-lCP+1:end), x];
    end
end
end
