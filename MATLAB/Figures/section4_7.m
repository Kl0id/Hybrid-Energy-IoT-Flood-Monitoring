clear; clc; close all;

%% Solar-only measurements from the supplied CSV
time = 0:15:120;  % Elapsed time (min)

panelVoltage = [4.90 4.96 3.12 4.80 4.80 4.92 4.87 4.86 3.14];

solarVoltage = [4.20 4.24 2.62 4.17 4.21 4.18 4.20 4.19 2.65];

solarCurrent = [68.5 61.7 0.1 44.4 56.8 51.4 56.9 57.4 0.1];
% Current is in mA.

holderVoltage = [3.88 3.86 3.86 3.85 3.86 3.86 3.82 3.84 3.82];

maxVoltage = [3.82 3.84 3.81 3.84 3.83 3.82 3.82 3.82 3.78];

soc = [64.6 58.2 53.8 50.0 47.3 45.3 43.2 40.8 38.7];

% Voltage (V) multiplied by current (mA) gives power in mW.
solarPower = solarVoltage .* solarCurrent;

%% Figure layout
fontName = 'Times New Roman';

fig = figure('Color', 'w', 'Units', 'inches', ...
    'Position', [1 1 6.5 7.5]);

tiledlayout(4, 1, ...
    'TileSpacing', 'compact', 'Padding', 'compact');

%% Panel (a): Solar voltage measurements
ax1 = nexttile;

plot(time, panelVoltage, '--s', ...
    'Color', [0.45 0.20 0.60], ...
    'LineWidth', 1.4, 'MarkerSize', 4);
hold on;

plot(time, solarVoltage, '-o', ...
    'Color', [0 0.40 0.70], ...
    'LineWidth', 1.4, 'MarkerSize', 4);

ylabel('Voltage (V)', 'Color', 'k');

title('(a) Solar Voltage Measurements', ...
    'FontName', fontName, 'FontSize', 11, 'Color', 'k');

lgd1 = legend('Panel voltage (DMM)', ...
    'Solar branch voltage (INA219)', ...
    'Location', 'south', 'NumColumns', 2);

ylim([2.3 5.4]);

%% Panel (b): Solar branch power
ax2 = nexttile;

plot(time, solarPower, '-^', ...
    'Color', [0.80 0.35 0.05], ...
    'LineWidth', 1.4, 'MarkerSize', 4);

ylabel('Power (mW)', 'Color', 'k');

title('(b) Measured Solar Branch Power', ...
    'FontName', fontName, 'FontSize', 11, 'Color', 'k');

ylim([0 330]);
yticks(0:100:300);

%% Panel (c): Battery voltage measurements
ax3 = nexttile;

plot(time, holderVoltage, '-o', ...
    'Color', [0.10 0.50 0.25], ...
    'LineWidth', 1.4, 'MarkerSize', 4);
hold on;

plot(time, maxVoltage, '--s', ...
    'Color', [0 0.40 0.70], ...
    'LineWidth', 1.4, 'MarkerSize', 4);

ylabel('Voltage (V)', 'Color', 'k');

title('(c) Battery Voltage Measurements', ...
    'FontName', fontName, 'FontSize', 11, 'Color', 'k');

lgd2 = legend('Holder terminal voltage', 'MAX17048 voltage', ...
    'Location', 'south', 'NumColumns', 2);

ylim([3.70 3.95]);
yticks(3.70:0.05:3.95);

%% Panel (d): Estimated SOC
ax4 = nexttile;

plot(time, soc, '-d', ...
    'Color', [0.75 0.15 0.15], ...
    'LineWidth', 1.4, 'MarkerSize', 4);

ylabel('Estimated SOC (%)', 'Color', 'k');
xlabel('Elapsed outdoor test time (min)', 'Color', 'k');

title('(d) MAX17048 Estimated State of Charge', ...
    'FontName', fontName, 'FontSize', 11, 'Color', 'k');

ylim([30 70]);
yticks(30:10:70);

%% Consistent manuscript formatting
axesList = [ax1 ax2 ax3 ax4];

set(axesList, ...
    'Color', 'w', ...
    'FontName', fontName, 'FontSize', 11, ...
    'LabelFontSizeMultiplier', 1, ...
    'TitleFontSizeMultiplier', 1, ...
    'XColor', 'k', 'YColor', 'k', ...
    'XLim', [0 120], 'XTick', time, ...
    'LineWidth', 0.8, ...
    'GridColor', [0.80 0.80 0.80], ...
    'GridAlpha', 0.5);

set([lgd1 lgd2], ...
    'FontName', fontName, 'FontSize', 9, ...
    'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

for ax = axesList
    grid(ax, 'on');
    box(ax, 'on');
end

linkaxes(axesList, 'x');

%% Export to MATLAB's current folder
exportgraphics(fig, 'Solar_Only_Performance.png', ...
    'Resolution', 300, 'BackgroundColor', 'white');