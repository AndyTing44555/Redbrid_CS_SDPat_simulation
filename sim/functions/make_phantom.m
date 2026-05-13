function [cfg0, cfg, recon] = make_phantom(opts)
if nargin < 1, opts = struct(); end
def = struct( ...
    'mua_bg',    0.008, ...
    'mua_inc1',  0.032, ...
    'mua_inc2',  0.032, ...
    'musp',      1.0,   ...
    's1_center', [40 40 20], 's1_radius', 5,   ...
    's2_center', [90 20 20], 's2_radius', 7.5, ...
    'bbox',      [120 60 40], ...
    'fwd_msz',   1,  'fwd_etolsz', 20,  ...
    'recon_msz', 15);
fn = fieldnames(def);
for i = 1:numel(fn)
    if ~isfield(opts, fn{i}), opts.(fn{i}) = def.(fn{i}); end
end

[nobbx, fcbbx] = meshabox([0 0 0], opts.bbox, 4);
[nosp1, fcsp1] = meshasphere(opts.s1_center, opts.s1_radius, opts.fwd_msz);
[nosp2, fcsp2] = meshasphere(opts.s2_center, opts.s2_radius, opts.fwd_msz);
[no, fc] = mergemesh(nobbx, fcbbx, nosp1, fcsp1);
[no, fc] = mergemesh(no, fc(:, 1:3), nosp2, fcsp2);
[cfg0.node, cfg0.elem] = s2m(no, fc(:, 1:3), opts.fwd_msz, opts.fwd_etolsz, ...
    'tetgen', [11 1 1; opts.s1_center; opts.s2_center]);

cfg0.srctype   = 'pattern';
cfg0.srcpos    = [10 10 0];
cfg0.srcparam1 = [100 0 0 0];
cfg0.srcparam2 = [0 40 0 0];
cfg0.srcdir    = [0 0 1];

cfg0.dettype   = 'pattern';
cfg0.detpos    = [10 10 opts.bbox(3)];
cfg0.detparam1 = [100 0 0 0];
cfg0.detparam2 = [0 40 0 0];
cfg0.detdir    = [0 0 -1];

cfg0.prop = [
    0              0          1 1
    opts.mua_bg    opts.musp  0 1.37
    opts.mua_inc1  opts.musp  0 1.37
    opts.mua_inc2  opts.musp  0 1.37];
cfg0.omega = 0;

cfg = cfg0;

[recon.node, ~, recon.elem] = meshabox([0 0 0], opts.bbox, opts.recon_msz);
recon.bulk = struct('mua', opts.mua_bg, 'musp', opts.musp);
recon.truth = opts;
end
