function figureReport = run_q23_v2_figures()
%RUN_Q23_V2_FIGURES Read completed formal MAT and generate five 2-D figures.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
paths = ensureQ23V2Directories(projectRoot);
resultPath = fullfile(paths.Root, 'q23_v2_formal_results.mat');
if exist(resultPath, 'file') ~= 2
    error('run_q23_v2_figures:MissingFormalResults', ...
        'Run run_q23_v2_compute successfully before generating figures.');
end
loaded = load(resultPath, 'result');
result = loaded.result;
validateFormalState(result.State, result.Config);

names = {'q2_formal_probability.png','q3_empirical_cdf.png', ...
    'nc_histogram.png','spatial_filter_compression_v2.png', ...
    'runtime_breakdown_v2.png'};
figureReport = repmat(struct('Name', '', 'Created', false, 'Message', ''), 5, 1);
for index = 1:5, figureReport(index).Name = names{index}; end

try
    h = figure('Visible', 'off');
    x = 100 * result.Q2.ActualPhi;
    y = result.Q2.Probability;
    errorbar(x, y, y-result.Q2.WilsonLow, result.Q2.WilsonHigh-y, ...
        'o-', 'LineWidth', 1.25, 'MarkerSize', 6);
    xlabel('Actual volume fraction (%)'); ylabel('Conduction probability');
    title('Q2 formal probability with Wilson 95% CI'); grid on; ylim([0 1]);
    print(h, fullfile(paths.Figures, names{1}), '-dpng', '-r150'); close(h);
    figureReport(1).Created = true;
catch exception
    safeClose(); figureReport(1).Message = exception.message;
end

try
    h = figure('Visible', 'off');
    counts = (1:result.Config.Nmax)';
    plot(counts, result.EmpiricalCDF, '-', 'LineWidth', 1.25); hold on;
    plot([1 result.Config.Nmax], [0.9 0.9], '--', 'LineWidth', 1);
    if isfinite(result.Q3.N90)
        plot([result.Q3.N90 result.Q3.N90], [0 1], ':', 'LineWidth', 1.25);
    end
    hold off; xlabel('Medium count n'); ylabel('P(Nc <= n)');
    title('Q3 empirical CDF'); grid on; ylim([0 1]);
    print(h, fullfile(paths.Figures, names{2}), '-dpng', '-r150'); close(h);
    figureReport(2).Created = true;
catch exception
    safeClose(); figureReport(2).Message = exception.message;
end

try
    h = figure('Visible', 'off');
    finiteNc = result.State.Nc(isfinite(result.State.Nc));
    histogram(finiteNc, min(50, max(10, ceil(sqrt(numel(finiteNc))))));
    xlabel('First percolation count Nc'); ylabel('Trials');
    title(sprintf('Formal Nc distribution (Inf: %d)', sum(isinf(result.State.Nc)))); grid on;
    print(h, fullfile(paths.Figures, names{3}), '-dpng', '-r150'); close(h);
    figureReport(3).Created = true;
catch exception
    safeClose(); figureReport(3).Message = exception.message;
end

try
    h = figure('Visible', 'off');
    values = [mean(result.State.TotalPairs), mean(result.State.AABBCandidates), ...
        mean(result.State.AxisCandidates), mean(result.State.GJKCalls), ...
        mean(result.State.TrueEdges)];
    bar(max(values, eps)); set(gca, 'YScale', 'log'); grid on;
    set(gca, 'XTickLabel', {'TotalPairs','SAP','Axis','GJK','TrueEdges'});
    ylabel('Mean pair count (log scale)'); title('V2 spatial filter compression');
    print(h, fullfile(paths.Figures, names{4}), '-dpng', '-r150'); close(h);
    figureReport(4).Created = true;
catch exception
    safeClose(); figureReport(4).Message = exception.message;
end

try
    h = figure('Visible', 'off');
    values = [mean(result.State.TimeWrap), mean(result.State.TimeSAP), ...
        mean(result.State.TimeAxis), mean(result.State.TimeGJK), ...
        mean(result.State.TimeDSU)];
    bar(values); grid on;
    set(gca, 'XTickLabel', {'Wrap','SAP','Axis','GJK','DSU'});
    ylabel('Mean seconds per Trial'); title('V2 runtime breakdown');
    print(h, fullfile(paths.Figures, names{5}), '-dpng', '-r150'); close(h);
    figureReport(5).Created = true;
catch exception
    safeClose(); figureReport(5).Message = exception.message;
end

fileID = fopen(fullfile(paths.Logs, 'v2_figure_generation.log'), 'w');
if fileID >= 0
    for index = 1:numel(figureReport)
        fprintf(fileID, '%s Created=%d Message=%s\r\n', figureReport(index).Name, ...
            figureReport(index).Created, figureReport(index).Message);
    end
    fclose(fileID);
end
end

function safeClose()
try, close(gcf); catch, end
end
