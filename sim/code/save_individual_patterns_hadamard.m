% Save each Hadamard pattern individually as PDF/SVG/PNG to:
%   figures/individual_{source,detector}_patterns/hadamard/
%     <config_dir>/i_<I>_j_<J>/<H>x<W>pixels.{pdf,svg,png}
% where <config_dir> is "Npat_<X>" for scalar Npat (legacy) or
% "imax_<I>_jmax_<J>" for rectangular [imax, jmax] subsets.
%
% The N x N signed +/-1 pattern is nearest-neighbor upscaled to upsample_to
% pixels so the DMD-style pixel blocks remain crisp. The (1,1) DC pattern is
% inverted for display only so it appears black, not blank white.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_root    = fullfile(here, '..', 'figures');
N           = 16;
upsample_to = 48;
configs     = {[2, 8], [4, 8], [3, 16], [4, 16], [6, 16]};
roles       = {'source', 'detector'};

scale = upsample_to / N;
assert(mod(scale, 1) == 0, 'upsample_to must be a multiple of N=%d', N);

fig = figure('Visible', 'off', 'Color', 'w');
ax  = axes('Parent', fig, 'Position', [0.08 0.05 0.84 0.78]);
hImg = imagesc(zeros(upsample_to), [-1 1], 'Parent', ax);
axis(ax, 'image', 'off');
colormap(ax, gray);
hTitle = title(ax, '');
set(hTitle, 'Visible', 'on', 'FontSize', 12, 'FontWeight', 'bold');
set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0 0 3 3.3], 'PaperSize', [3 3.3]);

total = 0;
t0 = tic;
for c = 1:numel(configs)
    spec = configs{c};
    [P, info] = patterns_hadamard(N, spec);
    Npat = info.Npat;
    inner_max = info.inner_max;

    if isnan(info.imax)
        config_dir = sprintf('Npat_%d', Npat);
    else
        config_dir = sprintf('imax_%d_jmax_%d', info.imax, info.jmax);
    end

    for k = 1:Npat
        i_idx = ceil(k / inner_max);
        j_idx = mod(k - 1, inner_max) + 1;

        Pdisp = P(:, :, k);
        if i_idx == 1 && j_idx == 1
            Pdisp = -Pdisp;
        end
        Pimg = kron(Pdisp, ones(scale));
        set(hImg, 'CData', Pimg);
        set(hTitle, 'String', sprintf('(i, j) = (%d, %d)', i_idx, j_idx));

        base_name = sprintf('%dx%dpixels', upsample_to, upsample_to);
        for r = 1:numel(roles)
            outdir = fullfile(fig_root, ...
                              sprintf('individual_%s_patterns', roles{r}), ...
                              'hadamard', ...
                              config_dir, ...
                              sprintf('i_%d_j_%d', i_idx, j_idx));
            if ~exist(outdir, 'dir'), mkdir(outdir); end
            base_path = fullfile(outdir, base_name);
            print(fig, [base_path '.pdf'], '-dpdf');
            print(fig, [base_path '.svg'], '-dsvg');
            print(fig, [base_path '.png'], '-dpng', '-r150');
            total = total + 3;
        end
    end
    fprintf('  config %s: %d patterns x 2 roles (%.0fs cumulative)\n', ...
            config_dir, Npat, toc(t0));
end
close(fig);
fprintf('Total files: %d in %.1fs\n', total, toc(t0));
