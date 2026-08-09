function figureReport = generateQ23V3PaperFigures(result, paths)
%GENERATEQ23V3PAPERFIGURES Three Chinese 300-dpi conclusion figures.

[fontName, fontRole] = selectChinesePaperFont();
names = {'q2_probability_with_ci_cn.png', ...
    'q2_convergence_phi070_cn.png', 'q3_threshold_cdf_cn.png'};
figureReport.FontName = fontName;
figureReport.FontRole = fontRole;
figureReport.Files = names;
figureReport.Created = false(3, 1);

h = makeFigure();
x = result.Q2.ActualPhiPercent;
y = result.Q2.Probability;
errorbar(x, y, y-result.Q2.WilsonLow, result.Q2.WilsonHigh-y, ...
    'o-', 'LineWidth', 1.6, 'MarkerSize', 7, 'MarkerFaceColor', [0.1 0.45 0.75]);
formatAxes(fontName);
title(paperTextV3('q2_title'), 'FontName', fontName, 'FontSize', 14);
xlabel(paperTextV3('phi_x'), 'FontName', fontName, 'FontSize', 12);
ylabel(paperTextV3('prob_y'), 'FontName', fontName, 'FontSize', 12);
ylim([0 1]); grid on;
savePaperPng(h, fullfile(paths.PaperFigures, names{1})); close(h);
figureReport.Created(1) = true;

h = makeFigure();
m = result.ConvergenceFull.M;
p = result.ConvergenceFull.Probability;
plot(m, p, 'o-', 'LineWidth', 1.6, 'MarkerSize', 6); hold on;
finalP = p(end);
plot([min(m) max(m)], [finalP finalP], '--', 'LineWidth', 1.3);
hold off; formatAxes(fontName);
title(paperTextV3('conv_title'), 'FontName', fontName, 'FontSize', 14);
xlabel(paperTextV3('simulation_x'), 'FontName', fontName, 'FontSize', 12);
ylabel(paperTextV3('prob_y'), 'FontName', fontName, 'FontSize', 12);
legendHandle = legend({paperTextV3('cumulative'), paperTextV3('final_probability')}, ...
    'Location', 'best');
set(legendHandle, 'FontName', fontName, 'FontSize', 10);
ylim([0 1]); grid on;
savePaperPng(h, fullfile(paths.PaperFigures, names{2})); close(h);
figureReport.Created(2) = true;

h = makeFigure();
count = (1:result.Config.Nmax)';
phiPercent = 100 * count * result.Config.MediumVolume / result.Config.CubeVolume;
plot(phiPercent, result.EmpiricalCDF, '-', 'LineWidth', 1.7); hold on;
plot([phiPercent(1) phiPercent(end)], [0.90 0.90], '--', 'LineWidth', 1.2);
plot([result.Q3.ActualPhiPercent result.Q3.ActualPhiPercent], [0 1], ...
    '-', 'LineWidth', 1.4);
plot([result.Q3.Phi_CI_Low result.Q3.Phi_CI_Low], [0 1], ':', 'LineWidth', 1.2);
plot([result.Q3.Phi_CI_High result.Q3.Phi_CI_High], [0 1], ':', 'LineWidth', 1.2);
hold off; formatAxes(fontName);
title(paperTextV3('q3_title'), 'FontName', fontName, 'FontSize', 14);
xlabel(paperTextV3('phi_x'), 'FontName', fontName, 'FontSize', 12);
ylabel(paperTextV3('prob_y'), 'FontName', fontName, 'FontSize', 12);
legendHandle = legend({paperTextV3('empirical_cdf'), paperTextV3('probability_090'), ...
    paperTextV3('critical_phi'), paperTextV3('bootstrap_ci')}, 'Location', 'best');
set(legendHandle, 'FontName', fontName, 'FontSize', 10);
ylim([0 1]); grid on;
savePaperPng(h, fullfile(paths.PaperFigures, names{3})); close(h);
figureReport.Created(3) = true;

logPath = fullfile(paths.Logs, 'v3_paper_figure_generation.log');
fileID = fopen(logPath, 'w');
if fileID < 0, error('Cannot write %s.', logPath); end
fprintf(fileID, 'FontName=%s\r\n', fontName);
fprintf(fileID, 'FontRole=%s\r\n', fontRole);
for index = 1:numel(names)
    fprintf(fileID, '%s Created=%d\r\n', names{index}, figureReport.Created(index));
end
fclose(fileID);
end

function h = makeFigure()
h = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 900 650]);
set(h, 'PaperPositionMode', 'auto');
end

function formatAxes(fontName)
set(gca, 'FontName', fontName, 'FontSize', 11, 'Color', 'w', 'LineWidth', 1);
box on;
end

function savePaperPng(h, path)
print(h, path, '-dpng', '-r300');
end
