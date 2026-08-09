function [fontName, fontRole] = selectChinesePaperFont()
%SELECTCHINESEPAPERFONT Require SimSun, Microsoft YaHei, or SimHei.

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
index = find(strcmpi(fonts, 'SimHei'), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'SimHei';
    return;
end
simheiLocalized = char([40657 20307]);
index = find(strcmpi(fonts, simheiLocalized), 1, 'first');
if ~isempty(index)
    fontName = fonts{index};
    fontRole = 'SimHei';
    return;
end
error('selectChinesePaperFont:NoChineseFont', ...
    ['SimSun, Microsoft YaHei, and SimHei are unavailable; ' ...
    'Chinese figures are blocked.']);
end
