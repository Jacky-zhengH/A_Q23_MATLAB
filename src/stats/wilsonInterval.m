function interval = wilsonInterval(successCount, trialCount, z)
%WILSONINTERVAL Two-sided Wilson score interval for a binomial proportion.

if nargin < 3 || isempty(z)
    z = 1.96;
end
if trialCount <= 0 || successCount < 0 || successCount > trialCount
    error('wilsonInterval:InvalidCounts', 'Require 0 <= K <= N and N > 0.');
end
p = successCount / trialCount;
denominator = 1 + z^2 / trialCount;
center = (p + z^2 / (2 * trialCount)) / denominator;
half = z / denominator * sqrt(p * (1 - p) / trialCount + ...
    z^2 / (4 * trialCount^2));
interval = [max(0, center - half), min(1, center + half)];
end
