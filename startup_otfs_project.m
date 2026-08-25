function startup_otfs_project()
%STARTUP_OTFS_PROJECT Add project folders to the MATLAB path.
% Purpose:
%   Initialize the OTFS_6G_MATLAB_R2024 project path.
% Inputs:
%   None.
% Outputs:
%   None.
% Assumptions:
%   This file is located at the project root.
% Dependencies:
%   MATLAB base functions only.

projectRoot = fileparts(mfilename('fullpath'));
addpath(projectRoot);
addpath(fullfile(projectRoot, 'config'));
addpath(fullfile(projectRoot, 'core'));
addpath(fullfile(projectRoot, 'scenarios'));
addpath(fullfile(projectRoot, 'plots'));
addpath(fullfile(projectRoot, 'tests'));

fprintf('OTFS 6G MATLAB project initialized. Root: %s\n', projectRoot);
end
