% -----------------------------------------------------------
% Author : Sarah Villhauer, Hyejoo Kwon, Matthias Schmitt
% -----------------------------------------------------------
%% Load four datas 
% Columns: 1 t [s], 2 u [V], 3 thetae [V], 4 alphae [V]
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_163244_sine_amp1_0p02_sampling_time.mat');    ScopeData_sin_002  = ScopeData;
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_163508_sine_amp1_0p005_sampling_time.mat');  ScopeData_sin_0005 = ScopeData;
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_162907_square_1amp_0p02_sampling_time.mat');  ScopeData_sq_002   = ScopeData;
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_162605_square_1amp_0p005_samplingtime.mat');ScopeData_sq_0005  = ScopeData;

%% Extract t, u, thetae, alphae
% Sampling frequency 0.02 
samp_freq = 0.02; 
index_10 = 10/samp_freq +1; 

% Sine
t_sin_002   = ScopeData_sin_002(index_10:end,1);   u_sin_002   = ScopeData_sin_002(index_10:end,2);
th_sin_002  = ScopeData_sin_002(index_10:end,3);   al_sin_002  = ScopeData_sin_002(index_10:end,4);

% Square
t_sq_002    = ScopeData_sq_002(index_10:end,1);    u_sq_002    = ScopeData_sq_002(index_10:end,2);
th_sq_002   = ScopeData_sq_002(index_10:end,3);    al_sq_002   = ScopeData_sq_002(index_10:end,4);

% Remove first 10 seconds (transient state)
% Sampling frequency 0.005
samp_freq = 0.005; 
index_10 = 10/samp_freq +1; 

% Sine
t_sin_0005  = ScopeData_sin_0005(index_10:end,1);  u_sin_0005  = ScopeData_sin_0005(index_10:end,2);
th_sin_0005 = ScopeData_sin_0005(index_10:end,3);  al_sin_0005 = ScopeData_sin_0005(index_10:end,4);

% Square
t_sq_0005   = ScopeData_sq_0005(index_10:end,1);   u_sq_0005   = ScopeData_sq_0005(index_10:end,2);
th_sq_0005  = ScopeData_sq_0005(index_10:end,3);   al_sq_0005  = ScopeData_sq_0005(index_10:end,4);


%%Colors (blue/green/purple/pink) 
c_darkblue = [0.00 0.20 0.60];   % sine Ts=0.02
c_lime     = [0.20 0.80 0.20];   % sine Ts=0.005

%% Helper: common x-limits per column (overlap of the two series)
xlim_sine   = [max(t_sin_002(1),  t_sin_0005(1)),  min(t_sin_002(end),  t_sin_0005(end))];
xlim_square = [max(t_sq_002(1),   t_sq_0005(1)),   min(t_sq_002(end),   t_sq_0005(end))];

%% Colors (blue/green/purple/pink)
c_darkblue = [0.00 0.20 0.60];   % sine Ts=0.02
c_lime     = [0.20 0.80 0.20];   % sine Ts=0.005
c_purple   = [0.45 0.35 0.80];   % square Ts=0.02
c_pink     = [0.90 0.40 0.70];   % square Ts=0.005

%% Common x-limits per column (overlap) 
xlim_sine   = [max(t_sin_002(1),  t_sin_0005(1)),  min(t_sin_002(end),  t_sin_0005(end))];
xlim_square = [max(t_sq_002(1),   t_sq_0005(1)),   min(t_sq_002(end),   t_sq_0005(end))];

%% Figure: 3×2 layout (y-labels only on sine plots)
fig = figure('Color','w');
tiledlayout(3,2,'Padding','compact','TileSpacing','compact');

% Row 1: u 
% (1,1) Sine – u
ax11 = nexttile(1);
plot(t_sin_002,  u_sin_002,  '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sin_0005, u_sin_0005, '--', 'LineWidth',3, 'Color',c_lime,     'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_sine)
ylabel('Input $u$ [V]','Interpreter','latex','FontSize',25)
title('\textbf{Sine: input $u$}','Interpreter','latex','FontSize',30)
lg11 = legend('show','Interpreter','latex','Location','best','Box','off'); set(lg11,'FontSize',18)
set(ax11,'TickLabelInterpreter','latex','FontSize',25)

% (1,2) Square – u (no y-label) + legend
ax12 = nexttile(2);
plot(t_sq_002,   u_sq_002,   '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sq_0005,  u_sq_0005,  '--', 'LineWidth',3, 'Color',c_lime,   'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_square)
title('\textbf{Square: input $u$}','Interpreter','latex','FontSize',30)
lg12 = legend('show','Interpreter','latex','Location','best','Box','off'); set(lg12,'FontSize',18)
set(ax12,'TickLabelInterpreter','latex','FontSize',25)

% Row 2: thetae
% (2,1) Sine – thetae
ax21 = nexttile(3);
plot(t_sin_002,  th_sin_002,  '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sin_0005, th_sin_0005, '--', 'LineWidth',3, 'Color',c_lime,     'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_sine)
ylabel('Potentiometer $\theta_e$ [V]','Interpreter','latex','FontSize',25)
title('\textbf{Sine: $\theta_e$}','Interpreter','latex','FontSize',30)
set(ax21,'TickLabelInterpreter','latex','FontSize',25)

% (2,2) Square – thetae (no y-label) + legend
ax22 = nexttile(4);
plot(t_sq_002,   th_sq_002,   '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sq_0005,  th_sq_0005,  '--', 'LineWidth',3, 'Color',c_lime,   'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_square)
title('\textbf{Square: $\theta_e$}','Interpreter','latex','FontSize',30)
%lg22 = legend('show','Interpreter','latex','Location','best','Box','off'); set(lg22,'FontSize',18)
set(ax22,'TickLabelInterpreter','latex','FontSize',25)

% Row 3: alphae 
% (3,1) Sine – alphae
ax31 = nexttile(5);
plot(t_sin_002,  al_sin_002,  '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sin_0005, al_sin_0005, '--', 'LineWidth',3, 'Color',c_lime,     'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_sine)
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
ylabel('Strain $\alpha_e$ [V]','Interpreter','latex','FontSize',25)
title('\textbf{Sine: $\alpha_e$}','Interpreter','latex','FontSize',30)
set(ax31,'TickLabelInterpreter','latex','FontSize',25)

% (3,2) Square – alphae (no y-label) + legend
ax32 = nexttile(6);
plot(t_sq_002,   al_sq_002,   '-',  'LineWidth',3, 'Color',c_darkblue, 'DisplayName','$T_s=0.02$ s'); hold on
plot(t_sq_0005,  al_sq_0005,  '--', 'LineWidth',3, 'Color', c_lime,   'DisplayName','$T_s=0.005$ s');
grid on; grid minor; xlim(xlim_square)
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
title('\textbf{Square: $\alpha_e$}','Interpreter','latex','FontSize',30)
%lg32 = legend('show','Interpreter','latex','Location','best','Box','off'); set(lg32,'FontSize',18)
set(ax32,'TickLabelInterpreter','latex','FontSize',25)

% Figure size for reports
set(fig,'Units','centimeters'); fig.Position(3:4) = [22 20];

% Optional global title:
% sgtitle('\textbf{Sampling comparison: sine vs square, $T_s=0.02$ vs $0.005$ s}', ...
%         'Interpreter','latex','FontSize',30);

