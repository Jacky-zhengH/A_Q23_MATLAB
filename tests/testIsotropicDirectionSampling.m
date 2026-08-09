function [passed, lines, statistics] = testIsotropicDirectionSampling(cfg)
%TESTISOTROPICDIRECTIONSAMPLING Statistical moment checks for sphere samples.

rng(cfg.BaseSeed - 1000, 'twister');
directions = sampleIsotropicDirections(cfg.DirectionTestSamples);
componentMean = mean(directions, 1);
secondMoment = mean(directions.^2, 1);
normError = max(abs(sqrt(sum(directions.^2, 2)) - 1));
meanTolerance = 0.01;
momentTolerance = 0.01;
passed = all(abs(componentMean) < meanTolerance) && ...
    all(abs(secondMoment - 1/3) < momentTolerance) && normError < 1e-12;
statistics.Mean = componentMean;
statistics.SecondMoment = secondMoment;
statistics.MaximumNormError = normError;
lines = { ...
    sprintf('Direction mean=[%.6g %.6g %.6g]', componentMean), ...
    sprintf('Direction E[u^2]=[%.6g %.6g %.6g]', secondMoment), ...
    sprintf('Direction max norm error=%.6g PASS=%d', normError, passed)};
end
