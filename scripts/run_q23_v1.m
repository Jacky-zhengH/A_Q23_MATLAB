function result = run_q23_v1()
%RUN_Q23_V1 Complete Q23 V1 workflow: setup, gates, Pilot, tables and plots.

projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(projectRoot);
setup_project();
cfg = createQ23Config();

fprintf(1, '[1] SETUP root=%s\n', projectRoot);
fprintf(1, '[2] PDF-derived physics: Lbox=%.12g LA=%.12g R=%.12g gap=%.12g\n', ...
    cfg.BoxSide, cfg.CylinderLength, cfg.CylinderRadius, cfg.ConductionGap);
for index = 1:numel(cfg.TargetCounts)
    fprintf(1, 'TargetPhi=%.8f MediumCount=%d ActualPhi=%.12g\n', ...
        cfg.TargetPhi(index), cfg.TargetCounts(index), cfg.TargetActualPhi(index));
end
fprintf(1, '[3-4] TESTS AND BRUTE-FORCE VALIDATION\n');
testReport = run_q23_tests();
fprintf(1, '[5-8] PILOT, STATISTICS, FIGURES, SUMMARY\n');
pilot = run_q23_pilot(true);
result.Config = cfg;
result.TestReport = testReport;
result.Pilot = pilot;
fprintf(1, 'Q23 V1 COMPLETE\n');
end
