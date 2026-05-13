% Save each Fourier pattern as an individual PDF to a nested folder structure:
%   figures/individual_{source,detector}_patterns/fourier/
%     Nfreq_<X>/Nshift_<Y>/fx_<F>_fy_<G>/phase_<PPP>_<H>x<W>pixels.pdf
%
% The 16x16 logical pattern is nearest-neighbor upscaled to upsample_to x upsample_to
% so the DMD-style pixel blocks remain crisp at print resolution.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_root    = fullfile(here, '..', 'figures');
N           = 16;
upsample_to = 48;
configs     = {[16 1], [16 3], [32 1], [32 3]};
roles       = {'source', 'detector'};

scale = upsample_to / N;
assert(mod(scale, 1) == 0, 'upsample_to must be a multiple of N=%d', N);

% Reuse a single hidden figure for all prints (much faster than recreating).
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
for i = 1:numel(configs)
    Nfreq  = configs{i}(1);
    Nshift = configs{i}(2);
    [P, info] = patterns_fourier(N, Nfreq, Nshift);
    Npat = size(P, 3);

    for k = 1:Npat
        freq_idx  = ceil(k / Nshift);
        shift_idx = mod(k - 1, Nshift) + 1;
        phase_deg = round((shift_idx - 1) * 360 / Nshift);
        fx = info.fx(freq_idx);
        fy = info.fy(freq_idx);

        Pimg = kron(P(:, :, k), ones(scale));
        set(hImg, 'CData', Pimg);
        set(hTitle, 'String', sprintf('(f_x, f_y) = (%d, %d), \\phi = %d^\\circ', ...
                                       fx, fy, phase_deg));

        base_name = sprintf('phase_%d_%dx%dpixels', phase_deg, upsample_to, upsample_to);
        for r = 1:numel(roles)
            outdir = fullfile(fig_root, ...
                              sprintf('individual_%s_patterns', roles{r}), ...
                              'fourier', ...
                              sprintf('Nfreq_%d', Nfreq), ...
                              sprintf('Nshift_%d', Nshift), ...
                              sprintf('fx_%d_fy_%d', fx, fy));
            if ~exist(outdir, 'dir'), mkdir(outdir); end
            base_path = fullfile(outdir, base_name);
            print(fig, [base_path '.pdf'], '-dpdf');
            print(fig, [base_path '.svg'], '-dsvg');
            print(fig, [base_path '.png'], '-dpng', '-r150');
            total = total + 3;
        end
    end
    fprintf('  config Nfreq=%d Nshift=%d: %d patterns x 2 roles (%.0fs cumulative)\n', ...
            Nfreq, Nshift, Npat, toc(t0));
end
close(fig);
fprintf('Total files written: %d in %.1fs\n', total, toc(t0));
