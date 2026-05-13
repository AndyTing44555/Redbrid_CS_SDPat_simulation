% Render the ground-truth phantom geometry (slab + 2 spherical inclusions)
% as a 3D plot. Saves PNG to ../figures/inclusions/two_spheres/.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..', 'functions'));
setup_paths();

fig_dir = fullfile(here, '..', 'figures', 'inclusions', 'two_spheres');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

[~, ~, recon] = make_phantom();
t    = recon.truth;
bbox = t.bbox;

figure('position', [100 100 1000 750]);
hold on;

% Slab wireframe
corners = [0 0 0; bbox(1) 0 0; bbox(1) bbox(2) 0; 0 bbox(2) 0;
           0 0 bbox(3); bbox(1) 0 bbox(3); bbox(1) bbox(2) bbox(3); 0 bbox(2) bbox(3)];
edges = [1 2; 2 3; 3 4; 4 1; 5 6; 6 7; 7 8; 8 5; 1 5; 2 6; 3 7; 4 8];
for k = 1:size(edges, 1)
    plot3(corners(edges(k, :), 1), corners(edges(k, :), 2), corners(edges(k, :), 3), ...
          'k-', 'LineWidth', 1);
end

% Source plane (z=0) and detector plane (z=bbox(3)) panels (faint)
h_src = patch([10 110 110 10], [10 10 50 50], [0 0 0 0], [1 0.9 0.3], ...
              'FaceAlpha', 0.18, 'EdgeColor', 'none');
h_det = patch([10 110 110 10], [10 10 50 50], bbox(3) * [1 1 1 1], [0.3 0.9 1], ...
              'FaceAlpha', 0.18, 'EdgeColor', 'none');

% Sphere 1
[ns1, fs1] = meshasphere(t.s1_center, t.s1_radius, 1);
h1 = trisurf(fs1(:, 1:3), ns1(:, 1), ns1(:, 2), ns1(:, 3), ...
             'FaceColor', [0.85 0.25 0.25], 'EdgeColor', 'none', 'FaceAlpha', 0.85);

% Sphere 2
[ns2, fs2] = meshasphere(t.s2_center, t.s2_radius, 1);
h2 = trisurf(fs2(:, 1:3), ns2(:, 1), ns2(:, 2), ns2(:, 3), ...
             'FaceColor', [0.2 0.45 0.8], 'EdgeColor', 'none', 'FaceAlpha', 0.85);

% Sphere centers
plot3(t.s1_center(1), t.s1_center(2), t.s1_center(3), 'k+', 'MarkerSize', 10, 'LineWidth', 2);
plot3(t.s2_center(1), t.s2_center(2), t.s2_center(3), 'k+', 'MarkerSize', 10, 'LineWidth', 2);

legend([h_src h_det h1 h2], ...
       {'Source plane (z=0)', ...
        sprintf('Detector plane (z=%g)', bbox(3)), ...
        sprintf('S1: center=(%g,%g,%g), r=%g, \\mu_a=%.3f', t.s1_center, t.s1_radius, t.mua_inc1), ...
        sprintf('S2: center=(%g,%g,%g), r=%g, \\mu_a=%.3f', t.s2_center, t.s2_radius, t.mua_inc2)}, ...
       'location', 'northwest');

xlabel('x (mm)'); ylabel('y (mm)'); zlabel('z (mm)');
title({sprintf('Phantom geometry: %g x %g x %g mm slab (transmission)', bbox), ...
       sprintf('mu_a: bg=%.3f, S1=%.3f, S2=%.3f mm^{-1}', t.mua_bg, t.mua_inc1, t.mua_inc2)});
axis equal; grid on; box on;
axis([-10 bbox(1) + 25 -20 bbox(2) + 25 -30 bbox(3) + 30]);
view(35, 25);
camlight headlight; lighting gouraud;

set(gcf, 'PaperPositionMode', 'auto');
base = fullfile(fig_dir, 'two_spheres_3d');
print(gcf, [base '.png'], '-dpng', '-r150');
print(gcf, [base '.pdf'], '-dpdf');
print(gcf, [base '.svg'], '-dsvg');
fprintf('Saved %s.{png,pdf,svg}\n', base);
