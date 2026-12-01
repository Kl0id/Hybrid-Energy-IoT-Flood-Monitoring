%% Figure 4.X: 3rd-Floor Hallway LOS Packets Sent vs. Received & PDR (Light Mode for Google Docs)
clear; clc; close all;

% Data from Table 4.9
distances = {'1', '3', '6', '10', '20', '30', '40', '50', '60', '70', '77.5'};
sent      = [150, 150, 150, 150, 150, 150, 150, 150, 150, 150, 150];
received  = [150, 150, 149, 150, 145, 149, 149, 146, 150, 150, 149];
pdr       = (received ./ sent) * 100;

% Force light theme and pure white figure background
fig = figure('Color', [1 1 1], 'Position', [100, 100, 950, 460]);
if isprop(fig, 'Theme')
    fig.Theme = 'light';
end

b = bar([sent; received]', 'grouped', 'BarWidth', 0.78);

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
    'XTick', 1:numel(distances), ...
    'XTickLabel', distances, ...
    'FontName', 'Times New Roman', ...
    'FontSize', 11, ...
    'LineWidth', 1);

xlabel('Distance (m)', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0 0]);
ylabel('Number of Packets', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0 0]);
title('3rd-Floor Hallway LOS Packet Delivery Performance (Trials 1–3)', ...
    'FontSize', 13, 'FontWeight', 'bold', 'Color', [0 0 0]);
ylim([0, 175]);
grid on;
ax.XGrid = 'off';
box off;

% Annotate PDR (%) above each bar pair
hold on;
xCenter = (b(1).XEndPoints + b(2).XEndPoints) / 2;
yTop    = max(sent, received);
for i = 1:numel(distances)
    if pdr(i) == 100
        lbl = '100%';
    else
        lbl = sprintf('%.2f%%', pdr(i));
    end
    text(xCenter(i), yTop(i) + 4, lbl, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', ...
        'FontName', 'Times New Roman', ...
        'FontSize', 9.5, ...
        'FontWeight', 'bold', ...
        'Color', [0 0 0]);
end
hold off;

leg = legend({'Packets Sent (Tx)', 'Packets Received (Rx)'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal', ...
    'FontSize', 11, 'Box', 'off', 'TextColor', [0 0 0]);

% Export high-res PNG with forced white background & copy to clipboard for Google Docs
exportgraphics(fig, 'Figure_4_X_Hallway_PDR.png', 'Resolution', 300, 'BackgroundColor', 'white');
copygraphics(fig, 'Resolution', 300, 'BackgroundColor', 'white');
disp('Saved Figure_4_X_Hallway_PDR.png and copied to clipboard (Ctrl+V in Google Docs).');