%% Figure 4.Y: Campus-Wide Outdoor Telemetry Packets Sent vs. Received & PDR (Light Mode for Google Docs)
clear; clc; close all;

% Data from Table 4.10
locations = {'Machine Shop\newline(187 m)', 'Soccer Field\newline(94.84 m)', ...
             'Gate 1\newline(189.8 m)', 'Gate 2.1\newline(116 m)', ...
             'Gate 2.2\newline(102 m)', 'Bunzel Gate\newline(35 m)', ...
             'Vehicle Exit\newline(83 m)'};
sent      = [50, 50, 50, 50, 50, 50, 50];
received  = [50, 50, 49, 50, 50, 50,  7];
pdr       = (received ./ sent) * 100;

% Force light theme and pure white figure background
fig = figure('Color', [1 1 1], 'Position', [100, 100, 950, 480]);
if isprop(fig, 'Theme')
    fig.Theme = 'light';
end

b = bar([sent; received]', 'grouped', 'BarWidth', 0.72);

% Academic Navy & Teal bars
b(1).FaceColor = [0.20, 0.35, 0.55];   % Packets Sent (Tx)
b(2).FaceColor = [0.18, 0.65, 0.55];   % Packets Received (Rx)
b(1).EdgeColor = 'none';
b(2).EdgeColor = 'none';

% Explicit white axes and black text/ticks (prevents dark mode bleed-through)
ax = gca;
set(ax, 'Color', [1 1 1], ...
    'XColor', [0 0 0], ...
    'YColor', [0 0 0], ...
    'GridColor', [0.80 0.80 0.80], ...
    'GridAlpha', 0.4, ...
    'XTick', 1:numel(locations), ...
    'XTickLabel', locations, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 10.5, ...
    'LineWidth', 1);

xlabel('Transmitter Location (Distance from CBELS RX)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0 0]);
ylabel('Number of Packets', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0 0]);
title('Campus-Wide Outdoor 433 MHz LoRa Packet Delivery Performance', ...
    'FontSize', 13, 'FontWeight', 'bold', 'Color', [0 0 0]);
ylim([0, 60]);
grid on;
ax.XGrid = 'off';
box off;

% Annotate Rx/Tx and PDR (%) above each bar pair
hold on;
xCenter = (b(1).XEndPoints + b(2).XEndPoints) / 2;
yTop    = max(sent, received);
for i = 1:numel(locations)
    lbl = sprintf('%.0f%% (%d/%d)', pdr(i), received(i), sent(i));
    if pdr(i) < 50
        txtColor = [0.75, 0.15, 0.15];  % Highlight severe NLOS blockage outlier
    else
        txtColor = [0 0 0];
    end
    text(xCenter(i), yTop(i) + 1.5, lbl, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 9.5, ...
        'FontWeight', 'bold', ...
        'Color', txtColor);
end
hold off;

leg = legend({'Packets Sent (Tx)', 'Packets Received (Rx)'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal', ...
    'FontSize', 11, 'Box', 'off', 'TextColor', [0 0 0]);

% Export high-res PNG with forced white background & copy to clipboard for Google Docs
exportgraphics(fig, 'Figure_4_Y_Campus_PDR.png', 'Resolution', 300, 'BackgroundColor', 'white');
copygraphics(fig, 'Resolution', 300, 'BackgroundColor', 'white');
disp('Saved Figure_4_Y_Campus_PDR.png and copied to clipboard (Ctrl+V in Google Docs).');