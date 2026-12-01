% Data from Table 4.2
ref_depth  = [0 2 4 6 8 10 12 14 16 18];
calc_depth = [1.22 3.36 5.20 6.95 8.66 10.82 12.97 14.52 14.66 14.52];
sd_depth   = [0.06 0.30 0.12 0.12 0.08 0.16 0.07 0.10 0.05 0.07];

fig = figure('Color', 'w', 'Position', [100 100 700 460]);
try theme(fig, 'light'); catch; end  % Forces light mode on newer MATLAB releases

ax = axes('Parent', fig);
hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');

% 1. Shade the near-field blind-zone onset region (>14.5 cm depth / <20 cm air gap)
x_shade = [14.5 18.8 18.8 14.5];
y_shade = [0 0 19 19];
fill(ax, x_shade, y_shade, [0.90 0.90 0.90], 'EdgeColor', 'none', ...
     'DisplayName', 'Near-Field Blind Zone (< 20 cm Clearance)');

% 2. Plot Ideal 1:1 Parity Reference Line
plot(ax, [0 18], [0 18], 'k--', 'LineWidth', 1.3, ...
     'DisplayName', 'Ideal 1:1 Parity Line (y = x)');

% 3. Plot Calculated Water Depth with +/- 1 SD Error Bars
errorbar(ax, ref_depth, calc_depth, sd_depth, '-o', ...
         'Color', [0 0.4470 0.7410], ...
         'MarkerFaceColor', [0 0.4470 0.7410], ...
         'MarkerSize', 6, 'LineWidth', 1.5, 'CapSize', 6, ...
         'DisplayName', 'Calculated Water Depth (Mean \pm 1 SD)');

% 4. Explicitly enforce white background and black text/axes for print
set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
        'GridColor', [0.75 0.75 0.75], 'GridAlpha', 0.4, ...
        'FontSize', 10, 'LineWidth', 1);

xlabel(ax, 'Reference Water Depth (cm)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
ylabel(ax, 'Calculated Water Depth (cm)', 'FontSize', 11, 'FontWeight', 'bold', 'Color', 'k');
xlim(ax, [0 18.8]);
ylim(ax, [0 19]);
xticks(ax, 0:2:18);
yticks(ax, 0:2:18);

lgd = legend(ax, 'Location', 'northwest');
set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', 'k', 'FontSize', 9.5);

% 5. Export at 300 DPI with forced white background
exportgraphics(fig, 'Figure_4_2.png', 'Resolution', 300, 'BackgroundColor', 'white');