clear; clc; close all;

time = 0:15:120;

v_in = 9.07 * ones(size(time));
i_in = [0.33 0.30 0.32 0.31 0.31 0.32 0.31 0.33 0.32];

v_out = [4.29 4.33 4.34 4.35 4.36 4.37 4.39 4.41 4.42];
i_out = [0.3236 0.3187 0.3252 0.3244 0.3244 ...
         0.3249 0.3246 0.3239 0.3247];

p_in = v_in .* i_in;
p_out = v_out .* i_out;
efficiency = 100 * p_out ./ p_in;

fig = figure('Color', 'w', 'Units', 'inches', ...
             'Position', [1 1 6.5 5]);

tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

% Panel (a)
ax1 = nexttile;
plot(time, p_in, '-s', 'Color', [0.35 0.20 0.55], ...
    'LineWidth', 1.5, 'MarkerSize', 5);
hold on;
plot(time, p_out, '-o', 'Color', [0 0.40 0.70], ...
    'LineWidth', 1.5, 'MarkerSize', 5);

ylabel('Power (W)', 'Color', 'k');
title('(a) Transmitter Input and Receiver Output Power', ...
      'Color', 'k', 'FontSize', 11);
ylim([0 3.5]);

legend('TX input power', 'RX output power', ...
    'Location', 'east', 'FontSize', 10, ...
    'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

% Panel (b)
ax2 = nexttile;
plot(time, efficiency, '-o', 'Color', [0.75 0.20 0.15], ...
    'LineWidth', 1.5, 'MarkerSize', 5);
hold on;
yline(mean(efficiency), '--k', 'LineWidth', 1.2);

ylabel('Transfer efficiency (%)', 'Color', 'k');
xlabel('Elapsed charging time (min)', 'Color', 'k');
title('(b) DC-to-DC Transfer Efficiency', ...
      'Color', 'k', 'FontSize', 11);
ylim([44 54]);

legend('Measured efficiency', ...
    sprintf('Mean = %.2f%%', mean(efficiency)), ...
    'Location', 'south', 'FontSize', 10, ...
    'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

% Apply consistent black text and white backgrounds
set([ax1 ax2], 'Color', 'w', ...
    'FontName', 'Times New Roman', 'FontSize', 11, ...
    'XColor', 'k', 'YColor', 'k', 'LineWidth', 0.8, ...
    'XLim', [0 120], 'XTick', time, ...
    'GridColor', [0.80 0.80 0.80], 'GridAlpha', 0.5);

grid(ax1, 'on');
grid(ax2, 'on');
box(ax1, 'on');
box(ax2, 'on');

exportgraphics(fig, 'WPT_Power_and_Efficiency.png', ...
    'Resolution', 300, 'BackgroundColor', 'white');