function [P, info] = patterns_hadamard(N, spec)
% Walsh-Hadamard 2D basis on N x N grid, signed +/-1.
% Two calling conventions for the second argument:
%   spec = scalar Npat       : first Npat patterns in (i, j) row-major order
%                              (legacy; i sweeps slowest)
%   spec = [imax, jmax]      : every (i, j) in [1..imax] x [1..jmax];
%                              Npat = imax * jmax
% Rows of hadamard(N) are in Sylvester order (NOT sequency-sorted).
% Linear FEM is linear in source amplitude, so signed patterns produce the
% same measurement vector as a two-shot positive realization up to noise.
if nargin < 2 || isempty(spec), spec = N * N; end
H = hadamard(N);

if numel(spec) == 1
    Npat = spec;
    assert(Npat <= N * N, 'Npat exceeds N*N');
    P = zeros(N, N, Npat);
    k = 0;
    for i = 1:N
        for j = 1:N
            k = k + 1;
            if k > Npat, break; end
            P(:, :, k) = H(i, :)' * H(j, :);
        end
        if k > Npat, break; end
    end
    imax = NaN; jmax = NaN; inner_max = N;
elseif numel(spec) == 2
    imax = spec(1);
    jmax = spec(2);
    assert(imax <= N && jmax <= N, 'imax/jmax must be <= N=%d', N);
    Npat = imax * jmax;
    P = zeros(N, N, Npat);
    k = 0;
    for i = 1:imax
        for j = 1:jmax
            k = k + 1;
            P(:, :, k) = H(i, :)' * H(j, :);
        end
    end
    inner_max = jmax;
else
    error('patterns_hadamard: spec must be scalar Npat or [imax jmax]');
end

info = struct('basis', 'hadamard', 'N', N, 'Npat', Npat, ...
              'imax', imax, 'jmax', jmax, 'inner_max', inner_max);
end
