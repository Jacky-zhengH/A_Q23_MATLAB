function figureReport = generateQ23Figures(trials, summary, cfg, outputRoot)
%GENERATEQ23FIGURES Generate four lightweight, invisible 2-D Pilot plots.

figureRoot = fullfile(outputRoot, 'figures');
names = {'pilot_probability_curve.png','pilot_nc_distribution.png', ...
    'spatial_filter_compression.png','runtime_breakdown.png'};
figureReport = repmat(struct('Name', '', 'Created', false, 'Message', ''), 4, 1);
for index = 1:4, figureReport(index).Name = names{index}; end

try
    handle = figure('Visible', 'off');
    x = 100 * cfg.TargetActualPhi(:);
    y = summary.Probability(:);
    lower = y - summary.WilsonLow(:);
    upper = summary.WilsonHigh(:) - y;
    errorbar(x, y, lower, upper, 'o-', 'LineWidth', 1.25, 'MarkerSize', 6);
    xlabel('Actual volume fraction (%)'); ylabel('Conduction probability');
    title('Q2 Pilot probability with Wilson 95% CI'); grid on;
    xlim([min(x)-0.05 max(x)+0.05]); ylim([0 1]);
    print(handle, fullfile(figureRoot, names{1}), '-dpng', '-r150'); close(handle);
    figureReport(1).Created = true;
catch exception
    safeClose(); figureReport(1).Message = exception.message;
end

try
    handle = figure('Visible', 'off');
    if isempty(summary.FiniteNc)
        axis off; text(0.1, 0.5, 'No finite Nc within Nmax');
    else
        histogram(summary.FiniteNc, min(30, max(5, ceil(sqrt(numel(summary.FiniteNc))))));
        xlabel('First percolation count Nc'); ylabel('Trials'); grid on;
    end
    title(sprintf('Pilot Nc distribution (not reached: %d)', summary.NotReachedCount));
    print(handle, fullfile(figureRoot, names{2}), '-dpng', '-r150'); close(handle);
    figureReport(2).Created = true;
catch exception
    safeClose(); figureReport(2).Message = exception.message;
end

try
    handle = figure('Visible', 'off');
    values = [mean([trials.TotalPossiblePairs]), mean([trials.AABBCandidates]), ...
        mean([trials.AxisCandidates]), mean([trials.GJKCalls]), mean([trials.TrueEdges])];
    bar(max(values, eps)); set(gca, 'YScale', 'log'); grid on;
    set(gca, 'XTickLabel', {'TotalPairs','AABB','Axis','GJK','TrueEdges'});
    ylabel('Mean pair count (log scale)'); title('Spatial filter compression');
    print(handle, fullfile(figureRoot, names{3}), '-dpng', '-r150'); close(handle);
    figureReport(3).Created = true;
catch exception
    safeClose(); figureReport(3).Message = exception.message;
end

try
    handle = figure('Visible', 'off');
    values = [mean([trials.TimeGenerate]), mean([trials.TimeWrap]), ...
        mean([trials.TimeSAP]), mean([trials.TimeAxis]), ...
        mean([trials.TimeGJK]), mean([trials.TimeDSU])];
    bar(values); grid on;
    set(gca, 'XTickLabel', {'Generate','Wrap','SAP','Axis','GJK','DSU'});
    ylabel('Mean seconds per Trial'); title('Runtime breakdown');
    print(handle, fullfile(figureRoot, names{4}), '-dpng', '-r150'); close(handle);
    figureReport(4).Created = true;
catch exception
    safeClose(); figureReport(4).Message = exception.message;
end

logPath = fullfile(outputRoot, 'logs', 'figure_generation.log');
fileID = fopen(logPath, 'w');
if fileID >= 0
    for index = 1:numel(figureReport)
        fprintf(fileID, '%s Created=%d Message=%s\r\n', figureReport(index).Name, ...
            figureReport(index).Created, figureReport(index).Message);
    end
    fclose(fileID);
end
end

function safeClose()
try
    close(gcf);
catch
end
end
