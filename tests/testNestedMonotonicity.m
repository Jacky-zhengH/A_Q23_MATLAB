function [passed, lines] = testNestedMonotonicity(cfg)
%TESTNESTEDMONOTONICITY Indicators derived from one Nc are nested.

sampleNc = [300; 400; 480; 650; Inf];
indicators = false(numel(sampleNc), numel(cfg.TargetCounts));
for index = 1:numel(cfg.TargetCounts)
    indicators(:, index) = sampleNc <= cfg.TargetCounts(index);
end
passed = all(all(diff(double(indicators), 1, 2) >= 0));
lines = {sprintf('Nested Y354<=Y424<=Y495<=Y707 PASS=%d', passed)};
end
