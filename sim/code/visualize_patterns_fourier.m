% Render the Fourier fringe pattern bases used in the sweep.
% One figure per (Nfreq, Nshift) config, saved to ../figures/patterns/fourier/.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_dir = fullfile(here, '..', 'figures', 'patterns', 'fourier');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

N = 16;
configs = {[16 1], [16 3], [32 1], [32 3]};

for i = 1:numel(configs)
    Nfreq  = configs{i}(1);
    Nshift = configs{i}(2);
    [P, info] = patterns_fourier(N, Nfreq, Nshift);
    Npat = size(P, 3);

    % Layout: aim for ~1.6:1 aspect; force Nshift cols when Nshift > 1 so
    % rows correspond to a single frequency (easier visual scan).
    if Nshift > 1
        ncols = Nshift;
        nrows = Nfreq;
    else
        ncols = ceil(sqrt(Npat * 1.6));
        nrows = ceil(Npat / ncols);
    end

    figure('position', [50 50 ncols * 130 + 60, nrows * 130 + 80]);
    for k = 1:Npat
        subplot(nrows, ncols, k);
        imagesc(P(:, :, k), [0 1]);
        axis image off;
        colormap gray;
        freq_idx  = ceil(k / Nshift);
        shift_idx = mod(k - 1, Nshift) + 1;
        phase_deg = round((shift_idx - 1) * 360 / Nshift);
        if Nshift == 1
            ttl = sprintf('(f_x,f_y)=(%d,%d)', info.fx(freq_idx), info.fy(freq_idx));
        else
            ttl = sprintf('(%d,%d) \\phi=%d^\\circ', ...
                          info.fx(freq_idx), info.fy(freq_idx), phase_deg);
        end
        title(ttl, 'FontSize', 8);
    end

    % Single overall title via annotation (sgtitle is not in Octave)
    annotation('textbox', [0 0.95 1 0.05], ...
               'String', sprintf('Fourier patterns: Nfreq=%d, Nshift=%d, Npat=%d  (N=%d grid)', ...
                                 Nfreq, Nshift, Npat, N), ...
               'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
               'FontSize', 11, 'FontWeight', 'bold');

    base = fullfile(fig_dir, sprintf('fourier_Nf%d_Ns%d', Nfreq, Nshift));
    set(gcf, 'PaperPositionMode', 'auto');
    print(gcf, [base '.png'], '-dpng', '-r150');
    print(gcf, [base '.pdf'], '-dpdf');
    print(gcf, [base '.svg'], '-dsvg');
    close(gcf);
    fprintf('Saved %s.{png,pdf,svg}\n', base);
end
