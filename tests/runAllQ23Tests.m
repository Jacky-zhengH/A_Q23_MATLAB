function report = runAllQ23Tests(cfg, outputRoot)
%RUNALLQ23TESTS Execute every V1 hard-gate test and write ASCII logs.

logPath = fullfile(outputRoot, 'logs', 'q23_tests.log');
fileID = fopen(logPath, 'w');
if fileID < 0
    error('runAllQ23Tests:LogOpenFailed', 'Cannot write %s.', logPath);
end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>

testNames = {'Counts', 'IsotropicDirection', 'Boundary', 'SegmentDistance', ...
    'GJK', 'IncrementalDSU', 'NestedMonotonicity', 'Wilson', 'Reproducibility'};
testPassed = false(numel(testNames) + 1, 1);
allLines = cell(0, 1);

[testPassed(1), lines] = testQ23Counts(cfg); allLines = appendLines(allLines, testNames{1}, lines);
[testPassed(2), lines, directionStats] = testIsotropicDirectionSampling(cfg); allLines = appendLines(allLines, testNames{2}, lines);
[testPassed(3), lines] = testBoundaryWrapping(cfg); allLines = appendLines(allLines, testNames{3}, lines);
[testPassed(4), lines] = testSegmentDistanceQ23(); allLines = appendLines(allLines, testNames{4}, lines);
[testPassed(5), lines] = testGJKCylinderDistanceQ23(cfg); allLines = appendLines(allLines, testNames{5}, lines);
[testPassed(6), lines] = testIncrementalPercolation(); allLines = appendLines(allLines, testNames{6}, lines);
[testPassed(7), lines] = testNestedMonotonicity(cfg); allLines = appendLines(allLines, testNames{7}, lines);
[testPassed(8), lines] = testWilsonInterval(); allLines = appendLines(allLines, testNames{8}, lines);
[testPassed(9), lines] = testReproducibility(cfg); allLines = appendLines(allLines, testNames{9}, lines);
[testPassed(10), lines, validation] = testSpatialFilterAgainstBruteForce(cfg);
allLines = appendLines(allLines, 'SpatialFastVsBrute', lines);

for index = 1:numel(allLines)
    fprintf(1, '%s\n', allLines{index});
    fprintf(fileID, '%s\r\n', allLines{index});
end
report.Passed = all(testPassed);
report.TestPassed = testPassed;
report.DirectionStatistics = directionStats;
report.BruteForceValidation = validation;
fprintf(1, 'Q23 ALL TESTS PASSED=%d\n', report.Passed);
fprintf(fileID, 'Q23 ALL TESTS PASSED=%d\r\n', report.Passed);

writeBruteForceValidation(validation, fullfile(outputRoot, 'tables', ...
    'bruteforce_validation.csv'));
if ~report.Passed
    error('runAllQ23Tests:HardGateFailed', 'At least one Q23 V1 hard-gate test failed.');
end
end

function output = appendLines(output, name, lines)
output{end + 1, 1} = sprintf('--- %s ---', name);
for index = 1:numel(lines)
    output{end + 1, 1} = lines{index}; %#ok<AGROW>
end
end

function writeBruteForceValidation(validation, path)
fileID = fopen(path, 'w');
if fileID < 0, error('Cannot write %s.', path); end
cleanup = onCleanup(@() fclose(fileID)); %#ok<NASGU>
fprintf(fileID, 'Sample,Seed,MediumCount,PieceCount,FastEdges,BruteEdges,MissingEdges,ExtraEdges,NcFast,NcBrute,Passed\r\n');
for index = 1:numel(validation)
    item = validation(index);
    fprintf(fileID, '%d,%d,%d,%d,%d,%d,%d,%d,%.12g,%.12g,%d\r\n', ...
        item.Sample, item.Seed, item.MediumCount, item.PieceCount, ...
        item.FastEdges, item.BruteEdges, item.MissingEdges, item.ExtraEdges, ...
        item.NcFast, item.NcBrute, item.Passed);
end
end
