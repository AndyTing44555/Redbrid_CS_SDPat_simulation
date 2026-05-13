function [P, info] = patterns_bar(N, Npos, bar_width)
% Sliding bars: Npos vertical bars (columns) + Npos horizontal bars (rows).
% Bar positions are evenly spaced across the N-pixel axis. Bar value = 1
% inside the bar, 0 outside. Returns N x N x (2*Npos).
if nargin < 3 || isempty(bar_width), bar_width = 1; end
P = zeros(N, N, 2 * Npos);
positions = round(linspace(1, N - bar_width + 1, Npos));
for k = 1:Npos
    p0 = positions(k);
    P(:, p0:p0 + bar_width - 1, k) = 1;       % vertical bar (columns lit)
    P(p0:p0 + bar_width - 1, :, Npos + k) = 1; % horizontal bar
end
info = struct('basis', 'bar', 'N', N, 'Npos', Npos, 'bar_width', bar_width, ...
              'positions', positions);
end
