function report = run_q23_v2_validation()
%RUN_Q23_V2_VALIDATION Execute V1 regression and formal extended gates only.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23V2Config();
paths = ensureQ23V2Directories(projectRoot);
report = runQ23V2Validation(cfg, paths);
end
