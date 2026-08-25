function ber = theoretical_qpsk_ber(EbN0dB)
%THEORETICAL_QPSK_BER Theoretical BER for Gray-coded QPSK/4-QAM in AWGN.
% Purpose:
%   Reference curve for S1 validation.
% Inputs:
%   EbN0dB - vector of Eb/N0 values in dB.
% Outputs:
%   ber - theoretical BER values.
% Assumptions:
%   Coherent QPSK/4-QAM with Gray mapping.
% Dependencies:
%   MATLAB base erfc.

EbN0lin = 10.^(EbN0dB(:)/10);
ber = 0.5 * erfc(sqrt(EbN0lin));
end
