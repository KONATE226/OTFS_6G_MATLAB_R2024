function [y, sigma2] = add_awgn_ebn0(x, EbN0dB, bitsPerSymbol, includeCpOverhead, usefulLength, totalLength)
%ADD_AWGN_EBN0 Add complex AWGN according to Eb/N0.
% Purpose:
%   Calibrate noise variance consistently for OTFS, OFDM and SC.
% Inputs:
%   x - signal vector/matrix.
%   EbN0dB - Eb/N0 in dB.
%   bitsPerSymbol - log2(Mqam).
%   includeCpOverhead - true to include CP overhead in Eb/N0 calibration.
%   usefulLength - useful sample count, optional.
%   totalLength - transmitted sample count including CP, optional.
% Outputs:
%   y - noisy signal.
%   sigma2 - complex noise variance E{|n|^2}.
% Assumptions:
%   Average symbol energy is normalized close to one.
% Dependencies:
%   MATLAB base random functions.

if nargin < 4 || isempty(includeCpOverhead), includeCpOverhead = false; end
if nargin < 5 || isempty(usefulLength), usefulLength = numel(x); end
if nargin < 6 || isempty(totalLength), totalLength = numel(x); end
EbN0lin = 10.^(EbN0dB / 10);
overheadFactor = 1;
if includeCpOverhead
    overheadFactor = totalLength / usefulLength;
end
sigPower = mean(abs(x(:)).^2);
sigma2 = sigPower * overheadFactor / (bitsPerSymbol * EbN0lin);
noise = sqrt(sigma2/2) * (randn(size(x)) + 1j*randn(size(x)));
y = x + noise;
end
