function [trials, summary] = runQ23PilotTrials(cfg)
%RUNQ23PILOTTRIALS Run the configured serial Monte Carlo Pilot.

template = struct('Seed', 0, 'Nc', Inf, 'MediumCount', 0, 'PieceCount', 0, ...
    'TotalPossiblePairs', 0, 'AABBCandidates', 0, 'AxisCandidates', 0, ...
    'GJKCalls', 0, 'TrueEdges', 0, 'LeftContacts', 0, 'RightContacts', 0, ...
    'TimeGenerate', 0, 'TimeWrap', 0, 'TimeSAP', 0, 'TimeAxis', 0, ...
    'TimeGJK', 0, 'TimeElectrode', 0, 'TimeDSU', 0, 'TotalTime', 0);
trials = repmat(template, cfg.PilotTrials, 1);

fprintf(1, 'Starting serial Pilot: trials=%d Nmax=%d\n', ...
    cfg.PilotTrials, cfg.Nmax);
pilotTimer = tic;
for trialIndex = 1:cfg.PilotTrials
    seed = cfg.BaseSeed + trialIndex;
    fullResult = runSingleQ23Trial(seed, cfg, false);
    trials(trialIndex) = compactTrialResult(fullResult);
    clear fullResult;
    if mod(trialIndex, 10) == 0 || trialIndex == 1
        elapsed = toc(pilotTimer);
        fprintf(1, 'Pilot progress %d/%d elapsed=%.3f s mean=%.3f s/trial\n', ...
            trialIndex, cfg.PilotTrials, elapsed, elapsed / trialIndex);
    end
end
summary = summarizePilotResults(trials, cfg);
summary.PilotWallTime = toc(pilotTimer);
end
