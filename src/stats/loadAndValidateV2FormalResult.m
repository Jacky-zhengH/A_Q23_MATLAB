function v2Result = loadAndValidateV2FormalResult(projectRoot)
%LOADANDVALIDATEV2FORMALRESULT Enforce the frozen V2 migration contract.

path = fullfile(projectRoot, 'output', 'V2', 'q23_v2_formal_results.mat');
if exist(path, 'file') ~= 2
    error('loadAndValidateV2FormalResult:MissingV2Result', ...
        'Missing frozen V2 result: %s', path);
end
loaded = load(path, 'result');
v2Result = loaded.result;
requiredK = [225 648 1426 2986];
if v2Result.Config.FormalTrials ~= 3000
    error('loadAndValidateV2FormalResult:TrialCountMismatch', ...
        'V2 FormalTrials must equal 3000.');
end
state = v2Result.State;
if numel(state.CompletedFlag) ~= 3000 || ~all(state.CompletedFlag)
    error('loadAndValidateV2FormalResult:IncompleteV2', ...
        'V2 must contain 3000/3000 completed Trials.');
end
k = zeros(1, 4);
for index = 1:4
    k(index) = sum(state.Nc <= v2Result.Config.TargetCounts(index));
end
if ~isequal(k, requiredK)
    error('loadAndValidateV2FormalResult:Q2Mismatch', ...
        'Frozen V2 Q2 counts do not match [225 648 1426 2986].');
end
if v2Result.Q3.N90 ~= 609
    error('loadAndValidateV2FormalResult:Q3Mismatch', 'Frozen V2 N90 must equal 609.');
end
expectedSeeds = v2Result.Config.BaseSeedFormal + (1:3000)';
if ~isequal(state.Seed(:), expectedSeeds) || numel(unique(state.Seed)) ~= 3000
    error('loadAndValidateV2FormalResult:SeedMismatch', ...
        'V2 Trial seeds are not the required unique continuous sequence.');
end
end
