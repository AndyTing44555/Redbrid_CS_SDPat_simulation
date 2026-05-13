% Full Npat-matched ladder across pattern bases.
% Saves to ../data/sweep_results.mat after each case.
%
% Ladder (Npat per source/detector side):
%   Npat=16: hadamard [2,8], fourier (16,1), bar Npos=8
%   Npat=32: hadamard [4,8], fourier (32,1), bar Npos=16
%   Npat=48: hadamard [3,16], fourier (16,3)            (bars cap at 32 on N=16)
%   Npat=64: hadamard [4,16], fourier (32,2)
%   Npat=96: hadamard [6,16], fourier (32,3)
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

data_dir = fullfile(here, '..', 'data');

fprintf('Building phantom (shared across all cases)...\n');
[cfg0, cfg, recon] = make_phantom();

N = 16;  % pattern grid resolution

cases = {};
% Hadamard rectangular subsets (i in 1..imax, j in 1..jmax)
cases{end + 1} = struct('basis', 'hadamard', 'params', {{[2,  8]}});  % Npat=16
cases{end + 1} = struct('basis', 'hadamard', 'params', {{[4,  8]}});  % Npat=32
cases{end + 1} = struct('basis', 'hadamard', 'params', {{[3, 16]}});  % Npat=48
cases{end + 1} = struct('basis', 'hadamard', 'params', {{[4, 16]}});  % Npat=64
cases{end + 1} = struct('basis', 'hadamard', 'params', {{[6, 16]}});  % Npat=96
% Fourier (Nfreq, Nshift)
cases{end + 1} = struct('basis', 'fourier',  'params', {{16, 1}});    % Npat=16
cases{end + 1} = struct('basis', 'fourier',  'params', {{32, 1}});    % Npat=32
cases{end + 1} = struct('basis', 'fourier',  'params', {{16, 3}});    % Npat=48
cases{end + 1} = struct('basis', 'fourier',  'params', {{32, 2}});    % Npat=64
cases{end + 1} = struct('basis', 'fourier',  'params', {{32, 3}});    % Npat=96
% Bars (single-pixel width, capped by N at Npat=32)
cases{end + 1} = struct('basis', 'bar',      'params', {{8}});        % Npat=16
cases{end + 1} = struct('basis', 'bar',      'params', {{16}});       % Npat=32

results = cell(numel(cases), 1);

for i = 1:numel(cases)
    c = cases{i};
    pstr = '';
    for ipp = 1:numel(c.params)
        p = c.params{ipp};
        if ipp > 1, pstr = [pstr, ', ']; end
        if isscalar(p)
            pstr = [pstr, sprintf('%d', p)];
        else
            pstr = [pstr, '[', strtrim(sprintf('%d ', p)), ']'];
        end
    end
    fprintf('\n[%d/%d] basis=%s params=(%s)\n', i, numel(cases), c.basis, pstr);

    switch c.basis
        case 'hadamard'
            [P, info] = patterns_hadamard(N, c.params{1});
        case 'fourier'
            [P, info] = patterns_fourier(N, c.params{1}, c.params{2});
        case 'bar'
            [P, info] = patterns_bar(N, c.params{1});
    end

    try
        out = run_one_case(cfg0, cfg, recon, P, 'lambda', 1e-4, 'maxiter', 5);
        m = metrics(out.newrecon, recon.truth);
        r.ok        = true;
        r.case      = c;
        r.info      = info;
        r.Npat      = out.Npat;
        r.Nmeas     = out.Nmeas;
        r.t_forward = out.t_forward;
        r.t_recon   = out.t_recon;
        r.metrics   = m;
        r.mua       = out.newrecon.prop(:, 1);
        r.node      = out.newrecon.node;
        r.elem      = out.newrecon.elem;
        r.resid     = out.resid;
        fprintf('  Npat=%d Nmeas=%d t_recon=%.0fs | peak1=%.4f peak2=%.4f CNR=%.2f loc1=%.2f loc2=%.2f\n', ...
                r.Npat, r.Nmeas, r.t_recon, ...
                m.peak_mua{1}, m.peak_mua{2}, m.cnr, m.loc_err{1}, m.loc_err{2});
    catch err
        r = struct('ok', false, 'case', c, 'info', info, 'err', err.message);
        fprintf('  FAILED: %s\n', err.message);
    end

    results{i} = r;
    save(fullfile(data_dir, 'sweep_results.mat'), 'results', 'cases', '-v7');
end

fprintf('\nAll cases complete. Saved to %s/sweep_results.mat\n', data_dir);
