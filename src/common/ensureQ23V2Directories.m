function paths = ensureQ23V2Directories(projectRoot)
%ENSUREQ23V2DIRECTORIES Create only V2-owned output directories.

paths.Root = fullfile(projectRoot, 'output', 'V2');
paths.Validation = fullfile(paths.Root, 'validation');
paths.Checkpoints = fullfile(paths.Root, 'checkpoints');
paths.Logs = fullfile(paths.Root, 'logs');
paths.Tables = fullfile(paths.Root, 'tables');
paths.Figures = fullfile(paths.Root, 'figures');
names = fieldnames(paths);
for index = 1:numel(names)
    path = paths.(names{index});
    if exist(path, 'dir') ~= 7
        mkdir(path);
    end
end
end
