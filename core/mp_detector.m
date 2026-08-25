function xhat = mp_detector(y, H, sigma2, params)
%MP_DETECTOR  Message Passing detector for OTFS DD observations.
% Purpose:
%   Iterative belief-propagation detector exploiting the sparsity of H.
%   Based on Raviteja et al. (2018) Gaussian approximation of interference.
% Inputs:
%   y      - received DD vector  (NM x 1, complex)
%   H      - sparse channel matrix (NM x NM)
%   sigma2 - noise variance (scalar, real)
%   params - simulation params struct; uses params.nIterMP and params.qamOrder
% Outputs:
%   xhat   - estimated complex QAM symbols before hard decision (NM x 1)
% Assumptions:
%   Perfect CSI; Gaussian approximation of inter-symbol interference.
%   Validity degrades when Doppler becomes highly fractional (dense H).
% Dependencies:
%   MATLAB sparse linear algebra.
% Reference:
%   Raviteja, P. et al. "Interference Cancellation and Iterative
%   Detection for Orthogonal Time Frequency Space Modulation." IEEE
%   Trans. Wireless Commun., 2018.

y = y(:);
N = size(H, 1);   % NM

% ── Paramètres ────────────────────────────────────────────────────────────
if nargin < 4 || ~isfield(params,'nIterMP'),   params.nIterMP   = 20; end
if nargin < 4 || ~isfield(params,'qamOrder'),  params.qamOrder  = 4;  end

nIter  = params.nIterMP;
qOrder = params.qamOrder;

% ── Constellation QAM (centrée, normalisée en puissance) ─────────────────
alphabet = qam_constellation(qOrder);   % vecteur (qOrder x 1)
nSym     = numel(alphabet);

% ── Pré-calcul de la structure creuse de H ────────────────────────────────
% Pour chaque symbole j, liste des équations i où H(i,j) ≠ 0
[Irows, Jcols, Hvals] = find(H);   % indices non nuls

% ── Initialisation des croyances ─────────────────────────────────────────
% Prior uniforme : P(x_j = a_k) = 1/|A|
beliefs = ones(N, nSym) / nSym;   % (N x |A|)

% Moyenne et variance initiales de chaque symbole
xMean = beliefs * alphabet;                 % (N x 1)
xVar  = beliefs * (abs(alphabet).^2) ...
        - abs(xMean).^2;                    % (N x 1)
xVar  = max(real(xVar), 1e-10);

% ── Boucle itérative ─────────────────────────────────────────────────────
for iter = 1:nIter

    % ── Calcul des résidus (interférence moyennée) ───────────────────────
    %  Pour l'équation i, l'interférence due à tous les symboles j≠j0 :
    %  y_i - sum_{j≠j0} H(i,j) * xMean(j) ≈ H(i,j0)*x_j0 + bruit_eff

    % Signal reconstruit complet : H * xMean
    yHat = H * xMean;

    newBeliefs = zeros(N, nSym);

    for k = 1:N
        % Trouver les équations i impliquant le symbole k
        eqs = Irows(Jcols == k);
        if isempty(eqs), continue; end

        hik = Hvals(Jcols == k);   % H(i,k) pour ces équations

        logL = zeros(1, nSym);
        for eq_idx = 1:numel(eqs)
            i   = eqs(eq_idx);
            hv  = hik(eq_idx);

            % Résidu : retirer la contribution de k puis réinjecter chaque hypothèse
            resid = y(i) - yHat(i) + hv * xMean(k);

            % Variance effective du bruit pour cette équation
            % sigma2_eff = sigma2 + sum_{j≠k} |H(i,j)|^2 * xVar(j)
            jNeq = Jcols(Irows == i & Jcols ~= k);
            hNeq = Hvals(Irows == i & Jcols ~= k);
            varEff = sigma2 + sum(abs(hNeq).^2 .* xVar(jNeq));
            varEff = max(varEff, sigma2);

            % Vraisemblance gaussienne pour chaque symbole candidat
            diff2 = abs(resid - hv * alphabet).^2;
            logL  = logL - real(diff2) / varEff;
        end

        % Mise à jour des croyances (softmax stable)
        logL  = logL - max(logL);
        prob  = exp(logL);
        prob  = prob / (sum(prob) + eps);
        newBeliefs(k, :) = prob;
    end

    beliefs = newBeliefs;

    % Mise à jour de la moyenne et variance
    xMean = beliefs * alphabet;
    xVar  = beliefs * (abs(alphabet).^2) - abs(xMean).^2;
    xVar  = max(real(xVar), 1e-10);

end

% ── Sortie : symbole de plus haute croyance ──────────────────────────────
[~, idx] = max(beliefs, [], 2);
xhat = alphabet(idx);

end


% ── Sous-fonction : constellation QAM centrée et normalisée ──────────────
function A = qam_constellation(M)
%QAM_CONSTELLATION  Retourne les M points QAM carrée, normalisés.
sqM = sqrt(M);
if sqM ~= floor(sqM)
    error('qam_constellation: M doit être un carré parfait (4,16,64...).');
end
x = (-(sqM-1):2:(sqM-1))';
[rI, rQ] = meshgrid(x, x);
A = rI(:) + 1j * rQ(:);
A = A / sqrt(mean(abs(A).^2));   % normalisation en puissance
end
