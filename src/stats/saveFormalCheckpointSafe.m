function saveFormalCheckpointSafe(state, cfg, paths)
%SAVEFORMALCHECKPOINTSAFE Save temp, preserve backup, then replace primary.

temporary = fullfile(paths.Checkpoints, 'formal_checkpoint_tmp.mat');
primary = fullfile(paths.Checkpoints, 'formal_checkpoint.mat');
backup = fullfile(paths.Checkpoints, 'formal_checkpoint_backup.mat');
savedConfig = cfg; %#ok<NASGU>
save(temporary, 'state', 'savedConfig', '-v7');

if exist(primary, 'file') == 2
    [copied, message] = copyfile(primary, backup, 'f');
    if ~copied
        error('saveFormalCheckpointSafe:BackupFailed', '%s', message);
    end
end
[moved, message] = movefile(temporary, primary, 'f');
if ~moved
    error('saveFormalCheckpointSafe:ReplaceFailed', '%s', message);
end
end
