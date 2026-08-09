function [state, resumed, sourcePath] = loadFormalCheckpoint(paths, cfg)
%LOADFORMALCHECKPOINT Load primary checkpoint with backup fallback.

primary = fullfile(paths.Checkpoints, 'formal_checkpoint.mat');
backup = fullfile(paths.Checkpoints, 'formal_checkpoint_backup.mat');
resumed = false;
sourcePath = '';

if exist(primary, 'file') == 2
    try
        loaded = load(primary, 'state', 'savedConfig');
        validateCheckpointConfig(loaded.savedConfig, cfg);
        state = loaded.state;
        resumed = true;
        sourcePath = primary;
        return;
    catch exception
        fprintf(1, 'Primary checkpoint load failed: %s\n', exception.message);
    end
end
if exist(backup, 'file') == 2
    loaded = load(backup, 'state', 'savedConfig');
    validateCheckpointConfig(loaded.savedConfig, cfg);
    state = loaded.state;
    resumed = true;
    sourcePath = backup;
    return;
end
state = initializeFormalState(cfg);
end

function validateCheckpointConfig(savedConfig, cfg)
if savedConfig.FormalTrials ~= cfg.FormalTrials || ...
        savedConfig.BaseSeedFormal ~= cfg.BaseSeedFormal || ...
        savedConfig.Nmax ~= cfg.Nmax
    error('loadFormalCheckpoint:ConfigMismatch', ...
        'Checkpoint FormalTrials/BaseSeedFormal/Nmax does not match V2 config.');
end
end
