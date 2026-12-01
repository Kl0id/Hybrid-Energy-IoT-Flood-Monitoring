clear; clc; close all;
% New hybrid trial: 1:00-3:00 PM, nine checkpoints, 15-minute spacing.
% Source: HybridData_Source.csv. Currents below are in mA unless noted.
% Arrays retain the supplied readings; no interpolation or smoothing is used.
outputFolder = fileparts(mfilename('fullpath'));
if isempty(outputFolder), outputFolder = pwd; end
time = [0 15 30 45 60 75 90 105 120];
wpt_v = [4.4 4.44 4.44 4.45 4.54 4.54 4.61 4.69 4.58];
wpt_mA = [247.5 216.8 242.7 240.3 209.9 189.8 166.2 162.2 202.4];
v_in = [5.03 5.03 5.03 5.03 5.03 5.03 5.03 5.03 5.03];
i_in = [0.53 0.53 0.55 0.55 0.53 0.49 0.51 0.52 0.5];

% USB current i_in is in A. CSV efficiency cells contain 0.00%; recompute here.
p_in = v_in .* i_in;
p_out = wpt_v .* wpt_mA / 1000;
efficiency = 100 * p_out ./ p_in;
assert(all(p_in > 0),'Input power must be positive.');
fig = figure('Color','w','Units','inches','Position',[1 1 6.5 3.6]);
try, fig.Theme = 'light'; catch, end
plot(time,efficiency,'-o','Color',[0 0.40 0.70],'LineWidth',1.5,'MarkerSize',5);
hold on;
yline(mean(efficiency),'--k','LineWidth',1.2);
xlabel('Elapsed operating time (min)','Color','k');
ylabel('DC-to-DC transfer efficiency (%)','Color','k');
title('WPT Transfer Efficiency during Hybrid Operation','Color','k',...
 'FontName','Times New Roman','FontSize',11);
legend('Checkpoint efficiency',sprintf('Mean = %.2f%%',mean(efficiency)),...
 'Location','northeast','FontSize',10,'FontName','Times New Roman',...
 'TextColor','k','Color','w','EdgeColor','k');
set(gca,'Color','w','FontName','Times New Roman','FontSize',11,...
 'XColor','k','YColor','k','XLim',[0 120],'XTick',time,...
 'YLim',[25 45],'YTick',25:5:45,'GridColor',[0.80 0.80 0.80],'GridAlpha',0.5);
grid on; box on;
exportgraphics(fig,fullfile(outputFolder,'Figure_4_14_Hybrid_WPT_Transfer_Efficiency.png'),...
 'Resolution',300,'BackgroundColor','white');
fprintf('Mean efficiency = %.8f%%; sample SD = %.8f percentage points\n',...
 mean(efficiency),std(efficiency,0));
results = table(time',p_in',p_out',efficiency',...
 'VariableNames',{'Elapsed_min','USB_input_W','WPT_output_W','Efficiency_percent'});
writetable(results,fullfile(outputFolder,'Hybrid_Transfer_Calculations.csv'));
