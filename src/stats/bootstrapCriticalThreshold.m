function result = bootstrapCriticalThreshold(nc, sampleCount, cfg)
%BOOTSTRAPCRITICALTHRESHOLD Fixed-seed percentile bootstrap of the 90% point.

nc = nc(:);
trialCount = numel(nc);
orderIndex = ceil(0.90 * trialCount);
rng(cfg.BootstrapSeed, 'twister');
n90Samples = Inf(sampleCount, 1);
for sample = 1:sampleCount
    indices = randi(trialCount, trialCount, 1);
    sortedNc = sort(nc(indices));
    if sortedNc(orderIndex) <= cfg.Nmax
        n90Samples(sample) = sortedNc(orderIndex);
    end
end
phiPercentSamples = 100 * n90Samples * cfg.MediumVolume / cfg.CubeVolume;
result.Samples = sampleCount;
result.Seed = cfg.BootstrapSeed;
result.N90Samples = n90Samples;
result.PhiPercentSamples = phiPercentSamples;
result.FiniteRate = mean(isfinite(n90Samples));
result.N90Median = empiricalPercentile(n90Samples, 0.50);
result.N90Low = empiricalPercentile(n90Samples, 0.025);
result.N90High = empiricalPercentile(n90Samples, 0.975);
result.PhiPercentMedian = empiricalPercentile(phiPercentSamples, 0.50);
result.PhiPercentLow = empiricalPercentile(phiPercentSamples, 0.025);
result.PhiPercentHigh = empiricalPercentile(phiPercentSamples, 0.975);
end

function value = empiricalPercentile(values, probability)
values = sort(values(:));
count = numel(values);
position = 1 + (count - 1) * probability;
lower = floor(position);
upper = ceil(position);
if lower == upper
    value = values(lower);
elseif isinf(values(upper))
    value = Inf;
else
    weight = position - lower;
    value = (1 - weight) * values(lower) + weight * values(upper);
end
end
