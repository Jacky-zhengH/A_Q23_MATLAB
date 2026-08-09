function cfg = createQ23V2Config()
%CREATEQ23V2CONFIG Formal V2 settings layered on the frozen V1 physics.

cfg = createQ23Config();
cfg.Nmax = 707;
cfg.FormalTrials = 3000;
cfg.BaseSeedFormal = 30260809;
cfg.CheckpointEvery = 25;
cfg.ProgressPrintEvery = 10;
cfg.SnapshotEvery = 100;
cfg.BootstrapSamples = 2000;
cfg.BootstrapSeed = 40260809;
cfg.DiagnosticGJKMaxIterations = 1000;

% Fixed V1 seeds with finite Nc near each requested validation density.
cfg.ExtendedMediumCounts = [500 525 550 600 650 707];
cfg.ExtendedSeeds = [20260832 20260860 20260942 ...
    20260821 20260839 20260937];
end
