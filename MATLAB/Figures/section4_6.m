clear; clc; close all;

time = 0:15:120;
voltage = [3.89 3.91 3.93 3.94 3.96 3.97 3.99 4.00 4.02];
soc = [62.2 61.7 62.4 63.7 65.0 66.7 68.0 69.6 71.3];

fig = figure('Color', 'w', 'Units', 'inches', ...
             'Position', [1 1 6.5 3.8]);

ax = axes(fig);
set(ax, 'Color', 'w', 'FontName', 'Times New Roman', ...
    'FontSize', 11, 'XColor', 'k', 'LineWidth', 0.8);

yyaxis left
p1 = plot(time, voltage, '-o', ...
    'Color', [0 0.40 0.70], 'LineWidth', 1.5, 'MarkerSize', 5);
ylabel('MAX17048 voltage (V)', 'Color', 'k');
ylim([3.80 4.10]);

yyaxis right
p2 = plot(time, soc, '--s', ...
    'Color', [0.75 0.25 0.10], 'LineWidth', 1.5, 'MarkerSize', 5);
ylabel('Estimated SOC (%)', 'Color', 'k');
ylim([60 74]);

% Keep both vertical axes black
ax.YAxis(1).Color = 'k';
ax.YAxis(2).Color = 'k';

xlabel('Elapsed charging time (min)', 'Color', 'k');
title('Battery Response during WPT-Only Charging', ...
      'Color', 'k', 'FontSize', 11);

xlim([0 120]);
xticks(time);
grid on;
box on;
ax.GridColor = [0.80 0.80 0.80];
ax.GridAlpha = 0.5;

legend([p1 p2], {'Measured voltage', 'Estimated SOC'}, ...
    'Location', 'northwest', 'FontSize', 10, ...
    'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

exportgraphics(fig, 'WPT_Battery_Response.png', ...
    'Resolution', 300, 'BackgroundColor', 'white');