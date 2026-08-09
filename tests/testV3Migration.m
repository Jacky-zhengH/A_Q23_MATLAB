function [passed, lines, state] = testV3Migration(projectRoot, cfg, paths)
%TESTV3MIGRATION Verify exact 3000-to-5000 state import without computation.

smokePaths = makeSmokePaths(fullfile(paths.Validation, 'migration_smoke'));
[state, resumed] = migrateV2StateToV3(projectRoot, cfg, smokePaths);
v2Result = loadAndValidateV2FormalResult(projectRoot);
validateV3PrefixAgainstV2(state, v2Result.State);
prefixComplete = all(state.CompletedFlag(1:3000));
suffixEmpty = ~any(state.CompletedFlag(3001:5000)) && ...
    all(isnan(state.Nc(3001:5000)));
seedPass = isequal(state.Seed, cfg.BaseSeedFormal + (1:5000)') && ...
    numel(unique(state.Seed)) == 5000;
passed = prefixComplete && suffixEmpty && seedPass && ...
    state.CompletedTrialCount == 3000;
lines = {sprintf(['V3 migration resumed=%d completed=%d prefix=%d suffixEmpty=%d ' ...
    'seedSequence=%d PASS=%d'], resumed, state.CompletedTrialCount, ...
    prefixComplete, suffixEmpty, seedPass, passed)};
end

function paths = makeSmokePaths(root)
paths.Root = root;
paths.Validation = fullfile(root, 'validation');
paths.Checkpoints = fullfile(root, 'checkpoints');
paths.Logs = fullfile(root, 'logs');
paths.Tables = fullfile(root, 'tables');
paths.Figures = fullfile(root, 'figures');
paths.PaperFigures = fullfile(paths.Figures, 'paper');
paths.AppendixFigures = fullfile(paths.Figures, 'appendix');
names = fieldnames(paths);
for index = 1:numel(names)
    if exist(paths.(names{index}), 'dir') ~= 7, mkdir(paths.(names{index})); end
end
end
