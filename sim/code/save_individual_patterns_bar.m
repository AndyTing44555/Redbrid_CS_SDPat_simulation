% Save each sliding-bar pattern as PDF/SVG/PNG to:
%   figures/individual_{source,detector}_patterns/bar/
%     Npos_<X>/<orient>_<pos><P>/<H>x<W>pixels.{pdf,svg,png}
% e.g. .../Npos_8/vertical_col5/48x48pixels.pdf

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_root    = fullfile(here, '..', 'figures');
N           = 16;
upsample_to = 48;
configs     = {4, 8, 16};
roles       = {'source', 'detector'};

scale = upsample_to / N;
assert(mod(scale, 1) == 0, 'upsample_to must be a multiple of N=%d', N);

fig = figure('Visible', 'off', 'Color', 'w');
ax  = axes('Parent', fig, 'Position', [0.08 0.05 0.84 0.78]);
hImg = imagesc(zeros(upsample_to), [0 1], 'Parent', ax);
axis(ax, 'image', 'off');
colormap(ax, gray);
hTitle = title(ax, '');
set(hTitle, 'Visible', 'on', 'FontSize', 12, 'FontWeight', 'bold');
set(fig, 'PaperUnits', 'inches', 'PaperPosition', [0 0 3 3.3], 'PaperSize', [3 3.3]);

total = 0;
t0 = tic;
for c = 1:numel(configs)
    Npos = configs{c};
    [P, info] = patterns_bar(N, Npos);
    Npat = size(P, 3);
    positions = info.positions;

    for k = 1:Npat
        if k <= Npos
            orient = 'vertical';
            pos    = positions(k);
            pos_lbl = sprintf('col%d', pos);
            ttl    = sprintf('Vertical bar, col = %d', pos);
        else
            orient = 'horizontal';
            pos    = positions(k - Npos);
            pos_lbl = sprintf('row%d', pos);
            ttl    = sprintf('Horizontal bar, row = %d', pos);
        end

        Pimg = kron(P(:, :, k), ones(scale));
        set(hImg, 'CData', Pimg);
        set(hTitle, 'String', ttl);

        base_name = sprintf('%dx%dpixels', upsample_to, upsample_to);
        for r = 1:numel(roles)
            outdir = fullfile(fig_root, ...
                              sprintf('individual_%s_patterns', roles{r}), ...
                              'bar', ...
                              sprintf('Npos_%d', Npos), ...
                              sprintf('%s_%s', orient, pos_lbl));
            if ~exist(outdir, 'dir'), mkdir(outdir); end
            base_path = fullfile(outdir, base_name);
            print(fig, [base_path '.pdf'], '-dpdf');
            print(fig, [base_path '.svg'], '-dsvg');
            print(fig, [base_path '.png'], '-dpng', '-r150');
            total = total + 3;
        end
    end
    fprintf('  Npos=%d: %d patterns x 2 roles (%.0fs cumulative)\n', Npos, Npat, toc(t0));
end
close(fig);
fprintf('Total files: %d in %.1fs\n', total, toc(t0));
