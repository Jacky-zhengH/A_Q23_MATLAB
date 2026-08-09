function report = runQ23V2Validation(cfg, paths)
%RUNQ23V2VALIDATION V1 regression plus all formal V2 hard gates.

v1Root = fullfile(paths.Validation, 'v1_regression');
v1Logs = fullfile(v1Root, 'logs');
v1Tables = fullfile(v1Root, 'tables');
if exist(v1Logs, 'dir') ~= 7, mkdir(v1Logs); end
if exist(v1Tables, 'dir') ~= 7, mkdir(v1Tables); end

v1cfg = createQ23Config();
v1Report = runAllQ23Tests(v1cfg, v1Root);
[edgePassed, edgeLines, edgeDetails] = testSpatialFilterEdgeCases(cfg);
for index = 1:numel(edgeLines), fprintf(1, '%s\n', edgeLines{index}); end
[bootstrapPassed, bootstrapLines] = testBootstrapCriticalThreshold(cfg);
for index = 1:numel(bootstrapLines), fprintf(1, '%s\n', bootstrapLines{index}); end
[formalIOPassed, formalIOLines] = testFormalCheckpointAndFinalization(cfg, paths);
for index = 1:numel(formalIOLines), fprintf(1, '%s\n', formalIOLines{index}); end

extendedPath = fullfile(paths.Validation, 'extended_fast_vs_brute.csv');
[extendedPassed, extendedLines, extendedDetails] = ...
    testSpatialFilterAgainstBruteForceExtended(cfg, extendedPath);
for index = 1:numel(extendedLines), fprintf(1, '%s\n', extendedLines{index}); end

report.V1RegressionPassed = v1Report.Passed;
report.EdgeCasesPassed = edgePassed;
report.BootstrapPassed = bootstrapPassed;
report.FormalIOPassed = formalIOPassed;
report.ExtendedPassed = extendedPassed;
report.EdgeCaseDetails = edgeDetails;
report.ExtendedDetails = extendedDetails;
report.Passed = v1Report.Passed && edgePassed && bootstrapPassed && ...
    formalIOPassed && extendedPassed;

logPath = fullfile(paths.Validation, 'formal_validation.log');
fileID = fopen(logPath, 'w');
if fileID < 0, error('Cannot write %s.', logPath); end
fprintf(fileID, 'V1_REGRESSION_PASS=%d\r\n', report.V1RegressionPassed);
for index = 1:numel(edgeLines), fprintf(fileID, '%s\r\n', edgeLines{index}); end
for index = 1:numel(bootstrapLines), fprintf(fileID, '%s\r\n', bootstrapLines{index}); end
for index = 1:numel(formalIOLines), fprintf(fileID, '%s\r\n', formalIOLines{index}); end
for index = 1:numel(extendedLines), fprintf(fileID, '%s\r\n', extendedLines{index}); end
fprintf(fileID, 'FORMAL_MONTE_CARLO_GATE=%s\r\n', passText(report.Passed));
fclose(fileID);
fprintf(1, 'FORMAL_MONTE_CARLO_GATE = %s\n', passText(report.Passed));
if ~report.Passed
    error('runQ23V2Validation:HardGateFailed', ...
        'V2 formal Monte Carlo is blocked by validation failure.');
end
end

function value = passText(passed)
if passed, value = 'PASS'; else, value = 'FAIL'; end
end
