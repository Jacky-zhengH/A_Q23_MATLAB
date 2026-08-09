function result = run_q23_v2_compute()
%RUN_Q23_V2_COMPUTE Validation, resume-safe formal computation and CSV only.
%   This function intentionally contains no figure or plotting call.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23V2Config();
paths = ensureQ23V2Directories(projectRoot);

fprintf(1, 'Q23 V2 FORMAL COMPUTE SETUP\n');
[preflightState, resumeDetected, checkpointSource] = ...
    loadFormalCheckpoint(paths, cfg); %#ok<ASGLU>
if resumeDetected
    fprintf(1, 'CHECKPOINT PREFLIGHT completed=%d/%d source=%s\n', ...
        sum(preflightState.CompletedFlag), cfg.FormalTrials, checkpointSource);
else
    fprintf(1, 'CHECKPOINT PREFLIGHT no existing formal checkpoint\n');
end
clear preflightState;
validation = runQ23V2Validation(cfg, paths);
if ~validation.Passed
    error('run_q23_v2_compute:ValidationFailed', 'Formal gate did not pass.');
end
state = runQ23FormalTrials(cfg, paths);
result = finalizeQ23V2Results(state, cfg, paths);
result.Validation = validation;
save(fullfile(paths.Root, 'q23_v2_formal_results.mat'), 'result', '-v7');
fprintf(1, 'Q23 V2 COMPUTE COMPLETE\n');
fprintf(1, 'Q23 V2 FORMAL 3000 COMPLETE\n');
end
