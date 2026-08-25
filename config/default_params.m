function params = default_params(mode)
%DEFAULT_PARAMS Create default simulation parameters.
% Purpose:
%   Centralize all numerical parameters for reproducible simulations.
% Inputs:
%   mode - "fast_test" or "publication".
% Outputs:
%   params - structure containing system, channel and output parameters.
% Assumptions:
%   Uncoded transmission and perfect CSI for main scenarios.
% Dependencies:
%   MATLAB base functions only.

if nargin < 1
    mode = "fast_test";
end

params = struct();
params.mode = string(mode);
params.seed = 2026;
rng(params.seed, 'twister');

params.N = 16;              % Doppler bins
params.Msc = 32;            % subcarriers / delay bins
params.deltaF = 15e3;       % Hz
params.fc = 4e9;            % Hz
params.c = 299792458;       % m/s
params.T = 1 / params.deltaF;
params.Tf = params.N * params.T;
params.B = params.Msc * params.deltaF;
params.qamOrders = [4 16 64];
params.qamOrder = 4;
params.EbN0dB = 0:2:20;
params.includeCpInNoiseCalibration = false;

params.channelProfile = 'EVA';
params.P = 9;
params.speedKmh = 120;
params.tauMaxUs = 2.51;
params.Ni = 1;
params.forceIntegerDoppler = false;
params.csiErrorStd = 0;
params.cpMode = 'CP';
params.lCP = max(1, ceil(params.tauMaxUs * 1e-6 * params.B));

params.detector = 'LMMSE';
params.waveform = 'OTFS';
params.equalizer = 'MMSE';
params.useParallel = license('test', 'Distrib_Computing_Toolbox');
params.EopJ = 1e-12;
params.nIterMP = 20;

switch lower(string(mode))
    case "fast_test"
        params.numFrames = 100;
        params.stopAtErrors = 300;
    case "publication"
        params.numFrames = 30000;
        params.stopAtErrors = inf;
    otherwise
        error('Unknown mode. Use "fast_test" or "publication".');
end

projectRoot = fileparts(fileparts(mfilename('fullpath')));
params.projectRoot = projectRoot;
params.runId = char(datetime('now', 'Format', 'yyyyMMdd_HHmmss'));
params.resultsDir = fullfile(projectRoot, 'results');
params.resultsMatDir = fullfile(params.resultsDir, 'mat');
params.resultsCsvDir = fullfile(params.resultsDir, 'csv');
params.resultsFigDir = fullfile(params.resultsDir, 'figures');

if ~exist(params.resultsMatDir, 'dir'), mkdir(params.resultsMatDir); end
if ~exist(params.resultsCsvDir, 'dir'), mkdir(params.resultsCsvDir); end
if ~exist(params.resultsFigDir, 'dir'), mkdir(params.resultsFigDir); end
end
