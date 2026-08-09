function [fontName, fontRole] = selectChinesePaperFont()
%SELECTCHINESEPAPERFONT Require SimSun, otherwise Microsoft YaHei.

fonts = listfonts;
if ischar(fonts)
    fonts = cellstr(fonts);
end
index = find(strcmpi(fonts, 'SimSun'), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'SimSun';
    return;
end
simsunLocalized = char([23435 20307]);
index = find(strcmpi(fonts, simsunLocalized), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'SimSun';
    return;
end
index = find(strcmpi(fonts, 'Microsoft YaHei'), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'Microsoft YaHei';
    return;
end
yaheiLocalized = char([24494 36719 38597 40657]);
index = find(strcmpi(fonts, yaheiLocalized), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'Microsoft YaHei';
    return;
end
error('selectChinesePaperFont:NoChineseFont', ...
    'Neither SimSun nor Microsoft YaHei is available; Chinese figures are blocked.');
end
