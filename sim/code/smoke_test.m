% Single-config smoke test: Hadamard, Npat=16, no noise.
here = fileparts(mfilename('fullpath'));        % .../sim/code
addpath(fullfile(here, '..', 'functions'));
setup_paths();

data_dir = fullfile(here, '..', 'data');

fprintf('Building phantom...\n');
[cfg0, cfg, recon] = make_phantom();

fprintf('Generating 16 Hadamard patterns...\n');
[P, info] = patterns_hadamard(16, 16);

fprintf('Running forward + recon (Npat=%d)...\n', size(P, 3));
out = run_one_case(cfg0, cfg, recon, P, 'lambda', 1e-4, 'maxiter', 10);

fprintf('Nmeas=%d, forward=%.1fs, recon=%.1fs\n', ...
        out.Nmeas, out.t_forward, out.t_recon);

m = metrics(out.newrecon, recon.truth);
fprintf('Inclusion 1: peak_mua=%.4f contrast=%.2f loc_err=%.2f mm\n', ...
        m.peak_mua{1}, m.contrast{1}, m.loc_err{1});
fprintf('Inclusion 2: peak_mua=%.4f contrast=%.2f loc_err=%.2f mm\n', ...
        m.peak_mua{2}, m.contrast{2}, m.loc_err{2});
fprintf('Background mua=%.4f +/- %.4f, CNR=%.2f\n', m.bg_mean, m.bg_std, m.cnr);

save(fullfile(data_dir, 'smoke_result.mat'), 'out', 'info', 'm', '-v7');
fprintf('Saved %s/smoke_result.mat\n', data_dir);
