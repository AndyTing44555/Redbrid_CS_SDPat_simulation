function m = metrics(newrecon, truth)
% Compute reconstruction quality vs truth.
% m.peak_mua{i}   - max recovered mua inside ground-truth sphere i
% m.contrast{i}   - (peak - bg_mean) / bg_mean
% m.loc_err{i}    - distance of recovered centroid (above 50%-of-peak) to true center
% m.cnr           - (max - bg_mean) / bg_std

node = newrecon.node;
mua  = newrecon.prop(:, 1);
inside_any = false(size(node, 1), 1);
centers = {truth.s1_center, truth.s2_center};
radii   = {truth.s1_radius, truth.s2_radius};

for i = 1:numel(centers)
    d = sqrt(sum((node - centers{i}).^2, 2));
    in = d <= radii{i};
    inside_any = inside_any | in;
    if any(in)
        [pk, ~] = max(mua(in));
    else
        pk = NaN;
    end
    m.peak_mua{i} = pk;
    bg_mean = mean(mua(~inside_any & ~in));
    m.contrast{i} = (pk - bg_mean) / bg_mean;
    thr = 0.5 * (pk - bg_mean) + bg_mean;
    sel = mua > thr & d < 2 * radii{i};
    if any(sel)
        cent = mean(node(sel, :), 1);
        m.loc_err{i} = norm(cent - centers{i});
    else
        m.loc_err{i} = NaN;
    end
end

bg = mua(~inside_any);
m.cnr = (max(mua) - mean(bg)) / std(bg);
m.bg_mean = mean(bg);
m.bg_std  = std(bg);
end
