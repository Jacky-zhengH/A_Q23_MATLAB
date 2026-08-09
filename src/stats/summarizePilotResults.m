function summary = summarizePilotResults(trials, cfg)
%SUMMARIZEPILOTRESULTS Q2 probabilities, Wilson intervals and Q3 pilot CDF.

trialCount = numel(trials);
nc = zeros(trialCount, 1);
for index = 1:trialCount
    nc(index) = trials(index).Nc;
end

pointCount = numel(cfg.TargetCounts);
conductingTrials = zeros(pointCount, 1);
probability = zeros(pointCount, 1);
wilsonLow = zeros(pointCount, 1);
wilsonHigh = zeros(pointCount, 1);
for index = 1:pointCount
    conductingTrials(index) = sum(nc <= cfg.TargetCounts(index));
    probability(index) = conductingTrials(index) / trialCount;
    interval = wilsonInterval(conductingTrials(index), trialCount, cfg.WilsonZ);
    wilsonLow(index) = interval(1);
    wilsonHigh(index) = interval(2);
end

requiredOrder = ceil(0.90 * trialCount);
sortedNc = sort(nc);
if sortedNc(requiredOrder) <= cfg.Nmax
    criticalCount = sortedNc(requiredOrder);
    criticalPhi = criticalCount * cfg.MediumVolume / cfg.CubeVolume;
else
    criticalCount = Inf;
    criticalPhi = NaN;
end

summary.Nc = nc;
summary.ConductingTrials = conductingTrials;
summary.Probability = probability;
summary.WilsonLow = wilsonLow;
summary.WilsonHigh = wilsonHigh;
summary.PilotCriticalCount = criticalCount;
summary.PilotCriticalPhi = criticalPhi;
summary.FiniteNc = nc(isfinite(nc));
summary.NotReachedCount = sum(~isfinite(nc));
end
