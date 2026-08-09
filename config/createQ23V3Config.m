function cfg = createQ23V3Config()
%CREATEQ23V3CONFIG Extend frozen V2 settings from 3000 to 5000 Trials.

cfg = createQ23V2Config();
cfg.FormalTrials = 5000;
cfg.V2ImportedTrials = 3000;
cfg.BootstrapSamples = 5000;
cfg.BootstrapSeed = 50260809;
cfg.ConvergenceFullM = [100 200 500 1000 1500 2000 3000 5000];
cfg.ConvergencePaperM = [100 200 500 1000 1500 2000 5000];
end
