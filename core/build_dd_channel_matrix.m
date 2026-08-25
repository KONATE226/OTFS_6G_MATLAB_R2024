function H = build_dd_channel_matrix(ch, params)
%BUILD_DD_CHANNEL_MATRIX Build sparse delay-Doppler input-output matrix.
% Purpose:
%   Approximate the OTFS effective channel with circular DD shifts and
%   fractional Doppler spreading over q=-Ni:Ni.
% Inputs:
%   ch - channel structure from generate_dd_channel.
%   params - simulation parameter structure.
% Outputs:
%   H - sparse NM-by-NM delay-Doppler channel matrix.
% Assumptions:
%   Vectorization is column-major: Xdd(:), where Xdd is N-by-Msc.
% Dependencies:
%   MATLAB sparse matrix support.

N = params.N;
Msc = params.Msc;
NM = N * Msc;
Ni = params.Ni;
maxEntries = NM * ch.P * (2*Ni + 1);
rows = zeros(maxEntries, 1);
cols = zeros(maxEntries, 1);
vals = complex(zeros(maxEntries, 1));
idx = 0;

for p = 1:ch.P
    k0 = ch.kDopplerInt(p);
    frac = ch.kDopplerFrac(p);
    l0 = ch.lDelay(p);
    for q = -Ni:Ni
        w = fractional_doppler_weight(q, frac, Ni);
        coeff = ch.gains(p) * w * exp(-1j*2*pi*ch.doppler_hz(p)*ch.delays_s(p));
        if abs(coeff) < 1e-14
            continue;
        end
        for l = 0:Msc-1
            for k = 0:N-1
                outK = mod(k + k0 + q, N);
                outL = mod(l + l0, Msc);
                outIndex = outK + 1 + outL * N;
                inIndex = k + 1 + l * N;
                idx = idx + 1;
                rows(idx) = outIndex;
                cols(idx) = inIndex;
                vals(idx) = coeff;
            end
        end
    end
end

H = sparse(rows(1:idx), cols(1:idx), vals(1:idx), NM, NM);
rowEnergy = full(mean(sum(abs(H).^2, 2)));
if rowEnergy > 0
    H = H / sqrt(rowEnergy);
end
end

function w = fractional_doppler_weight(q, frac, Ni)
%FRACTIONAL_DOPPLER_WEIGHT Compact normalized sinc-like Doppler leakage.
if abs(frac) < 1e-12
    w = double(q == 0);
else
    qs = (-Ni:Ni).';
    raw = local_sinc(qs - frac);
    raw = raw / norm(raw);
    w = raw(qs == q);
end
end

function y = local_sinc(x)
%LOCAL_SINC sin(pi*x)/(pi*x), avoiding toolbox dependency.
y = ones(size(x));
idx = abs(x) > 1e-12;
y(idx) = sin(pi*x(idx)) ./ (pi*x(idx));
end
