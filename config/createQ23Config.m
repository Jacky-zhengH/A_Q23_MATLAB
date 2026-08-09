function cfg = createQ23Config()
%CREATEQ23CONFIG Fixed physics and reproducible V1 execution parameters.

cfg.BoxSide = 10000;
cfg.BoxHalf = cfg.BoxSide / 2;
cfg.CylinderLength = 5000;
cfg.CylinderRadius = 30;
cfg.ConductionGap = 1.8;
cfg.BroadPhaseAxisThreshold = 2 * cfg.CylinderRadius + cfg.ConductionGap;
cfg.AABBMargin = cfg.CylinderRadius + cfg.ConductionGap;

cfg.CubeVolume = cfg.BoxSide^3;
cfg.MediumVolume = pi * cfg.CylinderRadius^2 * cfg.CylinderLength;
cfg.TargetPhi = [0.005 0.006 0.007 0.010];
cfg.TargetCounts = round(cfg.TargetPhi * cfg.CubeVolume / cfg.MediumVolume);
cfg.TargetActualPhi = cfg.TargetCounts * cfg.MediumVolume / cfg.CubeVolume;

cfg.Nmax = max(cfg.TargetCounts);
cfg.PilotTrials = 200;
cfg.BaseSeed = 20260809;
cfg.WrapTolerance = 1e-8;
% At 10^3--10^4 nm coordinate scales, 1e-9 nm can stagnate in the copied
% Q1 GJK reducer. 1e-8 nm preserves ample margin below the 1.8 nm rule.
cfg.GJKTolerance = 1e-8;
cfg.GJKMaxIterations = 100;
cfg.ContactTolerance = 1e-9;
cfg.WilsonZ = 1.96;

cfg.DirectionTestSamples = 100000;
cfg.BruteForceSamples = 20;
cfg.BruteForceMinimumMedia = 30;
cfg.BruteForceMaximumMedia = 80;
end
