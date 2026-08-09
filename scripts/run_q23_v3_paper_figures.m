function figureReport = run_q23_v3_paper_figures()
%RUN_Q23_V3_PAPER_FIGURES Generate paper figures after 5000/5000 completion.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
paths = ensureQ23V3Directories(projectRoot);
resultPath = fullfile(paths.Root, 'q23_v3_formal_results.mat');
if exist(resultPath, 'file') ~= 2
    error('run_q23_v3_paper_figures:MissingV3Result', ...
        'Run run_q23_v3_compute successfully before paper figures.');
end
loaded = load(resultPath, 'result');
result = loaded.result;
validateFormalState(result.State, result.Config);
if result.Config.FormalTrials ~= 5000 || sum(result.State.CompletedFlag) ~= 5000
    error('run_q23_v3_paper_figures:IncompleteV3', 'V3 must be 5000/5000 complete.');
end
if ~isfield(result, 'V2PrefixVerified') || ~result.V2PrefixVerified
    error('run_q23_v3_paper_figures:UnverifiedV2Prefix', ...
        'Final V3 result does not contain a verified frozen V2 prefix.');
end
figureReport = generateQ23V3PaperFigures(result, paths);
fprintf(1, 'Q23 V3 PAPER FIGURES COMPLETE\n');
end
