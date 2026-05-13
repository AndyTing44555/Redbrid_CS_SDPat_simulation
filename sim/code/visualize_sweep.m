% Visualize reconstructed mua from ../data/sweep_results.mat.
% Renders an axial cut (z=20) for each completed case; saves PNG to ../figures/.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

data_dir = fullfile(here, '..', 'data');
fig_dir  = fullfile(here, '..', 'figures');

load(fullfile(data_dir, 'sweep_results.mat'));

ok  = cellfun(@(r) isfield(r, 'ok') && r.ok, results);
idx = find(ok);

ncols = 3;
nrows = ceil(numel(idx) / ncols);

figure('position', [50 50 1200 350 * nrows]);
for ii = 1:numel(idx)
    r = results{idx(ii)};
    subplot(nrows, ncols, ii);
    plotmesh([r.node, r.mua], r.elem, 'z=20', ...
             'facecolor', 'interp', 'linestyle', 'none');
    view(2);
    axis equal tight;
    caxis([min(r.mua) max(r.mua)]);
    colorbar;
    pstr = sprintf('%d ', r.case.params{:});
    title(sprintf('%s (%s)\nNpat=%d peak1=%.3f peak2=%.3f', ...
                  r.case.basis, strtrim(pstr), r.Npat, ...
                  r.metrics.peak_mua{1}, r.metrics.peak_mua{2}));
end
saveas(gcf, fullfile(fig_dir, 'sweep_axial.png'));

fprintf('\n%-10s %-10s %6s %8s %8s %8s %8s %8s %6s\n', ...
        'basis', 'params', 'Npat', 'peak1', 'peak2', 'cnt1', 'cnt2', 'loc1', 'CNR');
for ii = 1:numel(idx)
    r = results{idx(ii)};
    pstr = sprintf('%d ', r.case.params{:});
    fprintf('%-10s %-10s %6d %8.4f %8.4f %8.3f %8.3f %8.2f %6.2f\n', ...
            r.case.basis, strtrim(pstr), r.Npat, ...
            r.metrics.peak_mua{1}, r.metrics.peak_mua{2}, ...
            r.metrics.contrast{1}, r.metrics.contrast{2}, ...
            r.metrics.loc_err{1}, r.metrics.cnr);
end
