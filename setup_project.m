function projectRoot = setup_project()
%SETUP_PROJECT Add Q23 project folders to the current MATLAB session.
%   The permanent MATLAB path is not modified.

projectRoot = fileparts(mfilename('fullpath'));
addpath(projectRoot);
addpath(genpath(fullfile(projectRoot, 'config')));
addpath(genpath(fullfile(projectRoot, 'src')));
addpath(genpath(fullfile(projectRoot, 'scripts')));
addpath(genpath(fullfile(projectRoot, 'tests')));

directories = { ...
    fullfile(projectRoot, 'output', 'V1'), ...
    fullfile(projectRoot, 'output', 'V1', 'logs'), ...
    fullfile(projectRoot, 'output', 'V1', 'tables'), ...
    fullfile(projectRoot, 'output', 'V1', 'figures')};
for index = 1:numel(directories)
    if exist(directories{index}, 'dir') ~= 7
        mkdir(directories{index});
    end
end
end
