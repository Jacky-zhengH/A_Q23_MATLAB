function result = run_q23_v3_compute()
%RUN_Q23_V3_COMPUTE Import V2, compute only Trials 3001..5000, write data.
%   No graphics calls are permitted in this compute entry.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23V3Config();
paths = ensureQ23V3Directories(projectRoot);

[state, resumed] = migrateV2StateToV3(projectRoot, cfg, paths); %#ok<ASGLU>
if ~all(state.CompletedFlag(1:cfg.V2ImportedTrials)) || ...
        any(state.CompletedFlag(cfg.V2ImportedTrials+1:end) & ...
        isnan(state.Nc(cfg.V2ImportedTrials+1:end)))
    error('run_q23_v3_compute:MigrationStateFailure', ...
        'V3 migration or resume state is inconsistent.');
end
clear state;
state = runQ23FormalTrials(cfg, paths);
result = finalizeQ23V3Results(state, cfg, paths, projectRoot);
fprintf(1, 'Q23 V3 COMPUTE COMPLETE\n');
fprintf(1, 'Q23 V3 FORMAL 5000 COMPLETE\n');
end
