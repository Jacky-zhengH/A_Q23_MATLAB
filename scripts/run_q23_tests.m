function report = run_q23_tests()
%RUN_Q23_TESTS Set up and execute only the Q23 V1 hard-gate tests.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23Config();
outputRoot = fullfile(projectRoot, 'output', 'V1');
report = runAllQ23Tests(cfg, outputRoot);
end
