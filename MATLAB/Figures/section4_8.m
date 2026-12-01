clear; clc; close all;

% Select the river deployment CSV
[fileName, folderName] = uigetfile('*.csv', ...
    'Select the river deployment CSV');

if isequal(fileName, 0)
    return;
end

inputFile = fullfile(folderName, fileName);

% Read as strings to preserve timestamps and exclude the summary row
options = detectImportOptions(inputFile, ...
    'VariableNamingRule', 'preserve');
options = setvartype(options, 'string');

data = readtable(inputFile, options);

valid = ~ismissing(data.Timestamp) & ~ismissing(data.Packet);
data = data(valid, :);

timestamp = datetime(data.Timestamp, ...
    'InputFormat', 'yyyy-MM-dd HH:mm:ss');

time = minutes(timestamp - timestamp(1));

distance = str2double(data.Distance_cm);
rssi = str2double(data.RSSI_dBm);
snr = str2double(data.SNR_dB);

% Manuscript formatting
fontName = 'Times New Roman';
fontSize = 11;

fig = figure('Color', 'w', 'Units', 'inches', ...
    'Position', [1 1 6.5 7]);

tiledlayout(3, 1, 'TileSpacing', 'compact', ...
    'Padding', 'compact');

% Panel (a): Sensor-to-water distance
ax1 = nexttile;

p1 = plot(time, distance, '-', ...
    'Color', [0 0.40 0.70], 'LineWidth', 1.2);
hold on;

p2 = yline(255, '--k', 'LineWidth', 1.2);

ylabel('Sensor-to-water distance (cm)', ...
    'FontName', fontName, 'FontSize', fontSize, 'Color', 'k');

title('(a) Sensor Distance and Tape Reference', ...
    'FontName', fontName, 'FontSize', fontSize, ...
    'FontWeight', 'bold', 'Color', 'k', 'Interpreter', 'none');

ylim([254 264]);
yticks(254:2:264);

legend([p1 p2], {'Sensor reading', 'Tape reference (255 cm)'}, ...
    'Location', 'southwest', ...
    'FontName', fontName, 'FontSize', 10, ...
    'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

% Panel (b): RSSI
ax2 = nexttile;

plot(time, rssi, '-', ...
    'Color', [0.35 0.20 0.55], 'LineWidth', 1.2);

ylabel('RSSI (dBm)', ...
    'FontName', fontName, 'FontSize', fontSize, 'Color', 'k');

title('(b) Received Packet Signal Strength', ...
    'FontName', fontName, 'FontSize', fontSize, ...
    'FontWeight', 'bold', 'Color', 'k', 'Interpreter', 'none');

ylim([-102 -89]);
yticks(-100:2:-90);

% Panel (c): SNR
ax3 = nexttile;

plot(time, snr, '-', ...
    'Color', [0.10 0.50 0.25], 'LineWidth', 1.2);

ylabel('SNR (dB)', ...
    'FontName', fontName, 'FontSize', fontSize, 'Color', 'k');

xlabel('Elapsed deployment time (min)', ...
    'FontName', fontName, 'FontSize', fontSize, 'Color', 'k');

title('(c) Received Packet Signal-to-Noise Ratio', ...
    'FontName', fontName, 'FontSize', fontSize, ...
    'FontWeight', 'bold', 'Color', 'k', 'Interpreter', 'none');

ylim([-12 8]);
yticks(-10:5:5);

% Apply consistent font sizes and black axes
axesList = [ax1 ax2 ax3];

set(axesList, ...
    'Color', 'w', ...
    'FontName', fontName, ...
    'FontSize', fontSize, ...
    'LabelFontSizeMultiplier', 1, ...
    'TitleFontSizeMultiplier', 1, ...
    'XColor', 'k', 'YColor', 'k', ...
    'LineWidth', 0.8, ...
    'XLim', [0 35], 'XTick', 0:5:35, ...
    'GridColor', [0.80 0.80 0.80], ...
    'GridAlpha', 0.5);

for ax = axesList
    grid(ax, 'on');
    box(ax, 'on');
end

linkaxes(axesList, 'x');

% Export a white-background image for Google Docs
exportgraphics(fig, 'River_Field_Deployment.png', ...
    'Resolution', 300, 'BackgroundColor', 'white');