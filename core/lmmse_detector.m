function xhat = lmmse_detector(y, H, sigma2)
%LMMSE_DETECTOR Sparse LMMSE detector for OTFS DD observations.
% Purpose:
%   Solve xhat = (H'H + sigma2 I)^(-1) H' y.
% Inputs:
%   y - received DD vector.
%   H - sparse channel matrix.
%   sigma2 - complex noise variance.
% Outputs:
%   xhat - estimated complex QAM symbols before hard decision.
% Assumptions:
%   Perfect CSI; H dimensions are compatible with y.
% Dependencies:
%   MATLAB sparse linear algebra.

y = y(:);
A = H' * H + sigma2 * speye(size(H, 2));
b = H' * y;
xhat = A \ b;
end
