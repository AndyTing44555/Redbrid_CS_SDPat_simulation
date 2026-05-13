% Render the sliding-bar pattern bases used in the sweep.
% One figure per Npos config, saved to ../figures/patterns/bar/.
% Patterns are 0/1; lit bar = white (1), background = black (0).
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_dir = fullfile(here, '..', 'figures', 'patterns', 'bar');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

N = 16;
configs = {4, 8, 16};   % matches sweep cases

for c = 1:numel(configs)
    Npos = configs{c};
    [P, info] = patterns_bar(N, Npos);
    Npat = size(P, 3);  % 2 * Npos
    positions = info.positions;

    % Layout: 2 rows (vertical / horizontal), Npos cols
    ncols = Npos;
    nrows = 2;

    figure('position', [50 50 ncols * 130 + 60, nrows * 130 + 80]);
    for k = 1:Npat
        subplot(nrows, ncols, k);
        imagesc(P(:, :, k), [0 1]);
        axis image off;
        colormap gray;
        if k <= Npos
            ttl = sprintf('V, col=%d', positions(k));
        else
            ttl = sprintf('H, row=%d', positions(k - Npos));
        end
        title(ttl, 'FontSize', 8);
    end

    annotation('textbox', [0 0.95 1 0.05], ...
               'String', sprintf('Bar patterns: Npos=%d (Npat=%d = %d vertical + %d horizontal, N=%d, width=%d)', ...
                                 Npos, Npat, Npos, Npos, N, info.bar_width), ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
               'FontSize', 11, 'FontWeight', 'bold');

    base = fullfile(fig_dir, sprintf('bar_Npos%d', Npos));
    set(gcf, 'PaperPositionMode', 'auto');
    print(gcf, [base '.png'], '-dpng', '-r150');
    print(gcf, [base '.pdf'], '-dpdf');
    print(gcf, [base '.svg'], '-dsvg');
    close(gcf);
    fprintf('Saved %s.{png,pdf,svg}\n', base);
end
