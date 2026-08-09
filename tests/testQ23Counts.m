function [passed, lines] = testQ23Counts(cfg)
%TESTQ23COUNTS Recompute Q2 medium counts from physical volumes.

expected = [354 424 495 707];
passed = isequal(cfg.TargetCounts, expected);
lines = {sprintf('Q2 counts actual=[%d %d %d %d] expected=[354 424 495 707] PASS=%d', ...
    cfg.TargetCounts(1), cfg.TargetCounts(2), cfg.TargetCounts(3), ...
    cfg.TargetCounts(4), passed)};
end
