% Render the Hadamard pattern bases used in the sweep.
% One figure per config, saved to ../figures/patterns/hadamard/.
% Patterns are signed +/-1; displayed with caxis=[-1 1] so -1 -> black, +1 -> white.
% (1,1) DC pattern is inverted for display only so it appears black, not blank.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_dir = fullfile(here, '..', 'figures', 'patterns', 'hadamard');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

N = 16;
% Configs: scalar = first-N (legacy); 2-vector = [imax, jmax] rectangular subset.
configs = {[2, 8], [4, 8], [3, 16], [4, 16], [6, 16]};

for c = 1:numel(configs)
    spec = configs{c};
    [P, info] = patterns_hadamard(N, spec);
    Npat = info.Npat;
    inner_max = info.inner_max;

    ncols = ceil(sqrt(Npat));
    nrows = ceil(Npat / ncols);

    figure('position', [50 50 ncols * 130 + 60, nrows * 130 + 80]);
    for k = 1:Npat
        subplot(nrows, ncols, k);
        i_idx = ceil(k / inner_max);
        j_idx = mod(k - 1, inner_max) + 1;
        Pdisp = P(:, :, k);
        if i_idx == 1 && j_idx == 1
            Pdisp = -Pdisp;  % render DC pattern as black, not blank white
        end
        imagesc(Pdisp, [-1 1]);
        axis image off;
        colormap gray;
        title(sprintf('(i,j)=(%d,%d)', i_idx, j_idx), 'FontSize', 8);
    end

    if isnan(info.imax)
        label = sprintf('Npat=%d (first %d patterns, N=%d, signed \\pm1)', Npat, Npat, N);
        fname = sprintf('hadamard_Npat%d', Npat);
    else
        label = sprintf('Npat=%d (imax=%d x jmax=%d subset, N=%d, signed \\pm1)', ...
                        Npat, info.imax, info.jmax, N);
        fname = sprintf('hadamard_imax%d_jmax%d', info.imax, info.jmax);
    end
    annotation('textbox', [0 0.95 1 0.05], ...
               'String', ['Hadamard patterns: ' label], ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
               'FontSize', 11, 'FontWeight', 'bold');

    base = fullfile(fig_dir, fname);
    set(gcf, 'PaperPositionMode', 'auto');
    print(gcf, [base '.png'], '-dpng', '-r150');
    print(gcf, [base '.pdf'], '-dpdf');
    print(gcf, [base '.svg'], '-dsvg');
    close(gcf);
    fprintf('Saved %s.{png,pdf,svg}\n', base);
end
