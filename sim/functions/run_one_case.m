function out = run_one_case(cfg0_template, cfg_template, recon_template, P, varargin)
% out = run_one_case(cfg0, cfg, recon, P, name, value, ...)
% Args:
%   P: Nx x Ny x Npat illumination/detection pattern stack (signed allowed)
% Options:
%   'lambda'      Tikhonov regularization (default 1e-4)
%   'noise_pct'   Gaussian noise as percent of |measurement| (default 0)
%   'maxiter'     Gauss-Newton iterations (default 10)

p = inputParser;
p.addParameter('lambda',    1e-4);
p.addParameter('noise_pct', 0);
p.addParameter('maxiter',   10);
p.parse(varargin{:});
opt = p.Results;

cfg0 = cfg0_template;
cfg0.srcpattern = P;
cfg0.detpattern = P;
cfg0 = rbmeshprep(cfg0);

t0 = tic;
detphi0 = rbrun(cfg0);
out.t_forward = toc(t0);

if opt.noise_pct > 0
    sigma = opt.noise_pct / 100 * abs(detphi0);
    detphi0 = detphi0 + sigma .* randn(size(detphi0));
end

cfg = cfg_template;
cfg.srcpattern = P;
cfg.detpattern = P;
cfg = rbsetmesh(cfg, cfg.node, cfg.elem, ...
    [0 0 1 1; recon_template.bulk.mua recon_template.bulk.musp 0 1.37], ...
    ones(size(cfg.node, 1), 1));

recon = recon_template;
[recon.mapid, recon.mapweight] = tsearchn(recon.node, recon.elem, cfg.node);

t0 = tic;
[newrecon, resid] = rbrun(cfg, recon, detphi0, ...
    'lambda', opt.lambda, 'maxiter', opt.maxiter);
out.t_recon = toc(t0);

out.newrecon = newrecon;
out.resid    = resid;
out.Nmeas    = numel(detphi0);
out.Npat     = size(P, 3);
end
