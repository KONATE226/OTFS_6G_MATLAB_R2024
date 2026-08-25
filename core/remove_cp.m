function x = remove_cp(y, lCP, originalLength)
%REMOVE_CP Remove a cyclic prefix from a vector or each row of a matrix.
% Purpose:
%   Recover the useful block after CP insertion.
% Inputs:
%   y - vector or matrix with CP.
%   lCP - cyclic prefix length.
%   originalLength - optional useful length for vector output.
% Outputs:
%   x - signal without cyclic prefix.
% Assumptions:
%   CP length matches the transmitter configuration.
% Dependencies:
%   MATLAB base functions only.

if nargin < 3
    originalLength = [];
end
if lCP < 0
    error('lCP must be non-negative.');
end
if isvector(y)
    y = y(:);
    if isempty(originalLength)
        x = y(lCP+1:end);
    else
        x = y(lCP+1:lCP+originalLength);
    end
else
    x = y(:, lCP+1:end);
end
end
