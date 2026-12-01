clear; clc; close all;
% New hybrid trial: 1:00-3:00 PM, nine checkpoints, 15-minute spacing.
% Source: HybridData_Source.csv. Currents below are in mA unless noted.
% Arrays retain the supplied readings; no interpolation or smoothing is used.
outputFolder = fileparts(mfilename('fullpath'));
if isempty(outputFolder), outputFolder = pwd; end
time = [0 15 30 45 60 75 90 105 120];
wpt_v = [4.4 4.44 4.44 4.45 4.54 4.54 4.61 4.69 4.58];
wpt_mA = [247.5 216.8 242.7 240.3 209.9 189.8 166.2 162.2 202.4];
solar_v = [4.39 4.44 4.44 4.44 4.55 4.58 4.62 4.7 4.59];
solar_mA = [25.5 71.7 42.9 37.3 35.9 35.1 46.8 41 34.9];
holder_v = [3.9 3.91 3.92 3.94 3.95 3.95 3.96 3.95 3.97];
max_v = [4.07 4.11 4.06 4.11 4.2 4.18 4.21 4.21 4.21];
soc = [73.2 78.8 82.4 85.5 90.7 94.5 96.9 98.4 98.9];

wpt_power = wpt_v .* wpt_mA / 1000;
solar_power = solar_v .* solar_mA / 1000;
fig = figure('Color','w','Units','inches','Position',[1 1 6.5 7]);
try, fig.Theme = 'light'; catch, end
tiledlayout(3,1,'TileSpacing','compact','Padding','compact');

ax1 = nexttile;
plot(time,wpt_power,'-o','Color',[0 0.40 0.70],'LineWidth',1.5,'MarkerSize',5);
hold on;
plot(time,solar_power,'--s','Color',[0.10 0.55 0.25],'LineWidth',1.5,'MarkerSize',5);
ylabel('Measured branch power (W)','Color','k');
title('(a) WPT and Solar Branch Power','Color','k','FontName','Times New Roman','FontSize',11);
ylim([0 1.4]); yticks(0:0.2:1.4);
legend('WPT branch','Solar branch','Location','northeast','FontSize',9,...
 'FontName','Times New Roman','TextColor','k','Color','w','EdgeColor','k');

ax2 = nexttile;
plot(time,holder_v,'-o','Color',[0 0.40 0.70],'LineWidth',1.5,'MarkerSize',5);
hold on;
plot(time,max_v,'--s','Color',[0.55 0.20 0.55],'LineWidth',1.5,'MarkerSize',5);
ylabel('Voltage (V)','Color','k');
title('(b) Battery Voltage Measurements','Color','k','FontName','Times New Roman','FontSize',11);
ylim([3.8 4.3]); yticks(3.8:0.1:4.3);
legend('Holder terminal voltage','MAX17048 voltage','Location','southeast','FontSize',9,...
 'FontName','Times New Roman','TextColor','k','Color','w','EdgeColor','k');

ax3 = nexttile;
plot(time,soc,'-s','Color',[0.75 0.25 0.10],'LineWidth',1.5,'MarkerSize',5);
ylabel('Estimated SOC (%)','Color','k');
xlabel('Elapsed operating time (min)','Color','k');
title('(c) MAX17048 Estimated State of Charge','Color','k','FontName','Times New Roman','FontSize',11);
ylim([70 100]); yticks(70:5:100);
set([ax1 ax2 ax3],'Color','w','FontName','Times New Roman','FontSize',10.5,...
 'XColor','k','YColor','k','XLim',[0 120],'XTick',time,'LineWidth',0.8,...
 'GridColor',[0.80 0.80 0.80],'GridAlpha',0.5);
for ax = [ax1 ax2 ax3], grid(ax,'on'); box(ax,'on'); end
linkaxes([ax1 ax2 ax3],'x');
exportgraphics(fig,fullfile(outputFolder,'Figure_4_13_Hybrid_Power_Operation.png'),...
 'Resolution',300,'BackgroundColor','white');
