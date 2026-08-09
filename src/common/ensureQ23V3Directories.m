function paths = ensureQ23V3Directories(projectRoot)
%ENSUREQ23V3DIRECTORIES Create only V3-owned output directories.

paths.Root = fullfile(projectRoot, 'output', 'V3');
paths.Validation = fullfile(paths.Root, 'validation');
paths.Checkpoints = fullfile(paths.Root, 'checkpoints');
paths.Logs = fullfile(paths.Root, 'logs');
paths.Tables = fullfile(paths.Root, 'tables');
paths.Figures = fullfile(paths.Root, 'figures');
paths.PaperFigures = fullfile(paths.Figures, 'paper');
paths.AppendixFigures = fullfile(paths.Figures, 'appendix');
names = fieldnames(paths);
for index = 1:numel(names)
    path = paths.(names{index});
    if exist(path, 'dir') ~= 7
        mkdir(path);
    end
end
end
