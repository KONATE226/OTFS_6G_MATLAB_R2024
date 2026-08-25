function save_scenario_result(T, params, scenarioId, figBaseName)
%SAVE_SCENARIO_RESULT Save scenario table to CSV and MAT files.
% Purpose:
%   Avoid result overwriting using timestamped run IDs.
% Inputs:
%   T - result table.
%   params - simulation parameter structure.
%   scenarioId - scenario identifier string.
%   figBaseName - optional figure base name used by callers.
% Outputs:
%   None.
% Assumptions:
%   Result folders exist in params.
% Dependencies:
%   MATLAB writetable and save.

if nargin < 4, figBaseName = scenarioId; end %#ok<NASGU>
csvFile = fullfile(params.resultsCsvDir, sprintf('%s_%s.csv', scenarioId, params.runId));
matFile = fullfile(params.resultsMatDir, sprintf('%s_%s.mat', scenarioId, params.runId));
writetable(T, csvFile);
results = T; %#ok<NASGU>
save(matFile, 'results', 'params');
fprintf('Saved %s results:\n  %s\n  %s\n', scenarioId, csvFile, matFile);
end
