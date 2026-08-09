function [passed, lines] = testBootstrapCriticalThreshold(cfg)
%TESTBOOTSTRAPCRITICALTHRESHOLD Determinism and retained-Inf regressions.

localCfg = cfg;
localCfg.BootstrapSeed = 123456;
nc = [(1:90)'; Inf(10, 1)];
first = bootstrapCriticalThreshold(nc, 100, localCfg);
second = bootstrapCriticalThreshold(nc, 100, localCfg);
deterministic = isequal(first.N90Samples, second.N90Samples);
retainedInf = any(isinf(first.N90Samples));
validFinite = all(first.N90Samples(isfinite(first.N90Samples)) >= 1 & ...
    first.N90Samples(isfinite(first.N90Samples)) <= localCfg.Nmax);
passed = deterministic && retainedInf && validFinite;
lines = {sprintf( ...
    'Bootstrap deterministic=%d retainedInf=%d finiteRate=%.6f PASS=%d', ...
    deterministic, retainedInf, first.FiniteRate, passed)};
end
