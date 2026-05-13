function [P, info] = patterns_fourier(N, Nfreq, Nshift)
% 2D cosine fringes: P(x,y) = 0.5 + 0.5 cos(2*pi*(fx*x + fy*y)/N + phi)
% Frequencies (fx,fy) ordered by fx^2+fy^2 ascending, excluding DC.
% Nfreq distinct (fx,fy) pairs, Nshift evenly spaced phases per pair.
% Returns N x N x (Nfreq*Nshift).
if nargin < 3 || isempty(Nshift), Nshift = 3; end
[gx, gy] = meshgrid(0:N - 1, 0:N - 1);

fxlist = []; fylist = []; fmag = [];
for fx = 0:N / 2
    for fy = 0:N / 2
        if fx == 0 && fy == 0, continue; end
        fxlist(end + 1) = fx; %#ok<AGROW>
        fylist(end + 1) = fy; %#ok<AGROW>
        fmag(end + 1)   = fx * fx + fy * fy; %#ok<AGROW>
    end
end
[~, idx] = sort(fmag);
fxlist = fxlist(idx); fylist = fylist(idx);
assert(Nfreq <= numel(fxlist), 'Nfreq exceeds available frequencies');

phases = (0:Nshift - 1) * (2 * pi / Nshift);
P = zeros(N, N, Nfreq * Nshift);
k = 0;
for i = 1:Nfreq
    for s = 1:Nshift
        k = k + 1;
        P(:, :, k) = 0.5 + 0.5 * cos(2 * pi * (fxlist(i) * gx + fylist(i) * gy) / N + phases(s));
    end
end
info = struct('basis', 'fourier', 'N', N, 'Nfreq', Nfreq, 'Nshift', Nshift, ...
              'fx', fxlist(1:Nfreq), 'fy', fylist(1:Nfreq));
end
