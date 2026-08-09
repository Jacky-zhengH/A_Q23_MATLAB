function pilot = run_q23_pilot(testsAlreadyPassed)
%RUN_Q23_PILOT Run tests (unless gated by caller), then the 200-Trial Pilot.

if nargin < 1
    testsAlreadyPassed = false;
end
projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23Config();
outputRoot = fullfile(projectRoot, 'output', 'V1');

if ~testsAlreadyPassed
    report = runAllQ23Tests(cfg, outputRoot);
    if ~report.Passed
        error('run_q23_pilot:TestsFailed', 'Pilot blocked by failed tests.');
    end
end

[trials, summary] = runQ23PilotTrials(cfg);
if any(diff(summary.Probability) < 0)
    error('run_q23_pilot:ProbabilityNotMonotone', ...
        'Nested Q2 Pilot probabilities are not monotone.');
end
writeQ23CsvOutputs(trials, summary, cfg, outputRoot);
writePilotSummaryMarkdown(trials, summary, cfg, outputRoot);
figureReport = generateQ23Figures(trials, summary, cfg, outputRoot);

pilot.Trials = trials;
pilot.Summary = summary;
pilot.FigureReport = figureReport;
fprintf(1, 'Pilot wall time %.6f s; mean Trial %.6f s\n', ...
    summary.PilotWallTime, mean([trials.TotalTime]));
end
