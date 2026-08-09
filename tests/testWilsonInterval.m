function [passed, lines] = testWilsonInterval()
%TESTWILSONINTERVAL Formula and endpoint regressions.

interval50 = wilsonInterval(50, 100, 1.96);
interval0 = wilsonInterval(0, 100, 1.96);
interval100 = wilsonInterval(100, 100, 1.96);
passed = max(abs(interval50 - [0.4038298286 0.5961701714])) < 1e-9 && ...
    abs(interval0(1)) < 1e-14 && interval0(2) > 0 && ...
    abs(interval100(2) - 1) < 1e-14 && interval100(1) < 1;
lines = {sprintf('Wilson K=50 N=100 [%.10f %.10f] PASS=%d', ...
    interval50(1), interval50(2), passed)};
end
