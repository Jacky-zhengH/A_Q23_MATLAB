function report = run_q23_v3_tests()
%RUN_Q23_V3_TESTS Migration, two-Trial resume, paper tables and figure smoke.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23V3Config();
paths = ensureQ23V3Directories(projectRoot);

[migrationPassed, migrationLines, migratedState] = ...
    testV3Migration(projectRoot, cfg, paths);
[resumePassed, resumeLines] = testV3SmallResume(projectRoot, cfg, paths);
[paperPassed, paperLines] = testV3PaperOutputs( ...
    projectRoot, cfg, paths, migratedState);
lines = [migrationLines(:); resumeLines(:); paperLines(:)];
for index = 1:numel(lines), fprintf(1, '%s\n', lines{index}); end
report.MigrationPassed = migrationPassed;
report.ResumePassed = resumePassed;
report.PaperOutputsPassed = paperPassed;
report.Passed = migrationPassed && resumePassed && paperPassed;

logPath = fullfile(paths.Validation, 'v3_tests.log');
fileID = fopen(logPath, 'w');
if fileID < 0, error('Cannot write %s.', logPath); end
for index = 1:numel(lines), fprintf(fileID, '%s\r\n', lines{index}); end
fprintf(fileID, 'Q23 V3 TESTS PASSED=%d\r\n', report.Passed);
fclose(fileID);
fprintf(1, 'Q23 V3 TESTS PASSED=%d\n', report.Passed);
if ~report.Passed
    error('run_q23_v3_tests:Failed', 'At least one V3 preparation test failed.');
end
end
