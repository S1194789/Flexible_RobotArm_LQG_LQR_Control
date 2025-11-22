% -----------------------------------------------------------
% Author : Sarah Villhauer, Hyejoo Kwon, Matthias Schmitt
% -----------------------------------------------------------
clear all

%% ARMAX sweep

%% Load and preprocess data
% load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_173156_prbs_amp1.mat');
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_162907_square_1amp_0p02_sampling_time.mat');

samp_freq = 0.02; 
index_10 = 10/samp_freq + 1; 

t      = ScopeData(index_10:end,1);   % Time [s]
u      = ScopeData(index_10:end,2);   % Input signal (motor voltage)
thetae = ScopeData(index_10:end,3);   % Potentiometer voltage [V]
alphae = ScopeData(index_10:end,4);   % Strain gauge voltage [V]

Kp = 34.8539; 
Ke = 28.332;
ytrend = thetae*Kp + alphae*Ke;       % Combined sensor output

% Apply simple differentiation + high-pass-like filter
af   = 0.8;
Afilt = [1 -af];
Bfilt = (1-af)*[1 -1];
yf    = filter(Bfilt, Afilt, ytrend);

% Remove linear trend from input signal
u = detrend(u);

% Ensure all variables are column vectors
t  = t(:); 
u  = u(:); 
yf = yf(:);

% Estimate sampling time (assumes uniform sampling)
Ts = mean(diff(t));

% Create System Identification dataset
z = iddata(yf, u, Ts);

%% Model order settings
na_values = 10;          % AR order
nb_values = 5;           % Input order
nc_values = 5;           % MA order
nk_values = 1;           % Input delay
N0        = 10;          % Burn-in samples (ignore transients)

%% Storage for model evaluation
params_list = [];
mse_list    = [];
fit_list    = [];
order_list  = [];

best_mse   = inf;
best_order = [];
best_th    = [];
best_yhat  = [];

%% Grid search over model orders
for na = na_values
    for nb = nb_values
        for nc = nc_values
            for nk = nk_values
                nn = [na nb nc nk];
                try
                    % Estimate ARMAX model
                    th = armax(z, nn);

                    % One-step-ahead prediction
                    yhat = predict(th, z, 1);
                    ypred = yhat.y;

                    % Compute mean squared error (after burn-in)
                    mse = mean((yf(N0:end) - ypred(N0:end)).^2);

                    % Compute fit percentage (same as 'compare')
                    fit_pct = 100*(1 - norm(yf - ypred)/norm(yf - mean(yf)));

                    % Count number of free parameters
                    try
                        nparams = numel(getpvec(th));
                    catch
                        nparams = numel(th.Report.Parameters.ParVector);
                    end

                    % Store results for plotting
                    params_list(end+1,1) = nparams;
                    mse_list(end+1,1)    = mse;
                    fit_list(end+1,1)    = fit_pct;
                    order_list(end+1,:)  = nn;

                    % Track best model by MSE
                    if mse < best_mse
                        best_mse   = mse;
                        best_order = nn;
                        best_th    = th;
                        best_yhat  = ypred;
                    end

                catch ME
                    % Skip models that fail to converge
                    warning('Skipped order [%d %d %d %d]: %s', na, nb, nc, nk, ME.message);
                end
            end
        end
    end
end

% Compare best model prediction to measured data
[yhat_id, fit, x0] = compare(z, best_th);

% Convert ARMAX (idpoly) to state-space form
sys_ss = idss(best_th);
[A,B,C,D,K,X0] = idssdata(sys_ss);

%% Display results
fprintf('Best ARMAX Model Orders (by MSE): na=%d, nb=%d, nc=%d, nk=%d\n', ...
    best_order(1), best_order(2), best_order(3), best_order(4));
fprintf('Best MSE: %.6g\n', best_mse);

best_fit_pct = 100*(1 - norm(yf - best_yhat)/norm(yf - mean(yf)));
fprintf('Best Fit (%%): %.2f\n', best_fit_pct);

%% Plot model prediction vs measured output

c_darkblue = [0.00 0.20 0.60];
c_lime     = [0.20 0.80 0.20];

t0 = 61; 
t1 = 63;
idx = (t >= t0) & (t <= t1);

fig = figure('Color','w');
tl = tiledlayout(fig,1,2,'Padding','compact','TileSpacing','compact');

% Full interval
ax1 = nexttile(tl,1);
plot(t, yf, 'LineWidth', 3, 'Color', c_darkblue, ...
    'DisplayName', '$y_f$: filtered measurement'); hold on;
plot(t, yhat_id.y, '--', 'LineWidth', 3, 'Color', c_lime, ...
    'DisplayName', 'ARMAX $\hat{y}_f$');
grid on; grid minor;
xlim([t(1) t(end)]);
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
ylabel('Output $y$ [deg]','Interpreter','latex','FontSize',25)
title({'\textbf{ARMAX Model}', ...
       sprintf('\\textbf{Orders: }$n_a=%d,\\;n_b=%d,\\;n_c=%d,\\;n_k=%d$', ...
               na, nb, nc, nk)}, 'Interpreter','latex','FontSize',22);
set(ax1,'TickLabelInterpreter','latex','FontSize',22)
rmse_full = sqrt(mean((yhat_id.y - yf).^2));
text(ax1,0.01,0.95, sprintf('RMSE = %.3g', rmse_full), ...
     'Units','normalized','Interpreter','latex','FontSize',14, 'Color', c_darkblue);

% Zoomed window
ax2 = nexttile(tl,2);
plot(t(idx), yf(idx), 'LineWidth', 3, 'Color', c_darkblue); hold on;
plot(t(idx), yhat_id.y(idx), '--', 'LineWidth', 3, 'Color', c_lime);
grid on; grid minor;
xlim([t0 t1])
legend('$y_f$ (measured filtered)','ARMAX $\hat{y}_f$', 'Interpreter','latex')
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
title({'\textbf{ARMAX Model (zoomed)}', ...
       sprintf('\\textbf{Window: }$%g$--$%g$ s', t0, t1)}, ...
      'Interpreter','latex','FontSize',22);
set(ax2,'TickLabelInterpreter','latex','FontSize',22)
rmse_win = sqrt(mean((yhat_id.y(idx) - yf(idx)).^2));
text(ax2,0.01,0.95, sprintf('RMSE = %.3g', rmse_win), ...
     'Units','normalized','Interpreter','latex','FontSize',14, 'Color', c_darkblue);
set(fig,'Units','centimeters'); 
fig.Position(3:4) = [24 10];

%% Recover open-loop plant G(z)
% The identified G_id(z) maps u -> y_f. 
% The prefilter was F(z) = (1 - af)*(1 - z^-1)/(1 - af z^-1)
% Recover G(z) by: G(z) = G_id(z) / F(z)

Gid = tf(best_th);
[num_id, den_id] = tfdata(Gid, 'v');

num_true = conv(num_id, [1 -af]);  % multiply by (1 - af z^-1)
den_true = conv(den_id, [1 -1]);   % multiply by (1 - z^-1)
[num_true, den_true] = eqtflength(num_true, den_true);

Gz = tf(num_true, den_true, Ts);   % restored open-loop plant
sysd = minreal(ss(Gz));
[Ad,Bd,Cd,Dd] = ssdata(sysd);

% Plot pole-zero map
figure('Color','w');
pzmap(Gz);
grid on;
title('Open-loop Pole–Zero Map of Restored Plant G(z)', 'Interpreter','latex','FontSize',22);
xlabel('Real Axis','Interpreter','latex','FontSize',20);
ylabel('Imaginary Axis','Interpreter','latex','FontSize',20);
set(gca,'FontSize',18,'TickLabelInterpreter','latex','LineWidth',1.5);

h = findobj(gca, 'Type', 'Line');
for k = 1:length(h)
    set(h(k), 'LineWidth', 2, 'MarkerSize', 12, 'Color', 'r');
end
set(gcf,'Color','w');

%% Frequency response
c_darkblue = [0.00 0.20 0.60];
opts = bodeoptions('cstprefs');
opts.MagUnits      = 'dB';
opts.FreqUnits     = 'Hz';
opts.Grid          = 'on';
opts.PhaseWrapping = 'on';
opts.Xlim          = { [1e-2 1/(2*Ts)] };

fig = figure('Color','w');
h = bodeplot(Gz, opts);
set(findall(gcf,'Type','line'), 'LineWidth', 2, 'Color', c_darkblue);
set(findall(gcf,'Type','axes'), 'TickLabelInterpreter','latex','FontSize',25, ...
    'LineWidth',1.2,'XMinorGrid','on','YMinorGrid','on');
ax = findall(gcf,'Type','axes');
arrayfun(@(a) set(get(a,'XLabel'),'String','Frequency [Hz]', ...
    'Interpreter','latex','FontSize',25), ax);
arrayfun(@(a) set(get(a,'YLabel'),'Interpreter','latex','FontSize',25), ax);
title(ax(end), '\textbf{Bode Plot of Restored Plant }$G(z)$', 'Interpreter','latex','FontSize',20);
set(fig,'Units','centimeters'); 
fig.Position(3:4) = [18 9];

%% Time-domain responses (open loop)
c_darkblue = [0.00 0.20 0.60];
twin = 0:Ts:5;

fig = figure('Color','w');
tl = tiledlayout(fig,2,1,'Padding','compact','TileSpacing','compact');

% Step response
ax1 = nexttile(tl,1);
[ys, ts] = step(Gz, twin);
plot(ts, squeeze(ys), 'LineWidth', 2, 'Color', c_darkblue); hold on;
grid on; grid minor; xlim([twin(1) twin(end)]);
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25);
ylabel('Output $y$ [deg]','Interpreter','latex','FontSize',25);
title('\textbf{Step Response of }$G(z)$','Interpreter','latex','FontSize',22);
set(ax1,'TickLabelInterpreter','latex','FontSize',22,'LineWidth',1.5);

% Impulse response
ax2 = nexttile(tl,2);
[yi, ti] = impulse(Gz, twin);
plot(ti, squeeze(yi), 'LineWidth', 2, 'Color', c_darkblue); hold on;
grid on; grid minor; xlim([twin(1) twin(end)]);
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25);
ylabel('Output $y$ [deg]','Interpreter','latex','FontSize',25);
title('\textbf{Impulse Response of }$G(z)$','Interpreter','latex','FontSize',22);
set(ax2,'TickLabelInterpreter','latex','FontSize',22,'LineWidth',1.5);
set(fig,'Units','centimeters');
fig.Position(3:4) = [18 12];

%% Validation on a different signal
load('/Users/sarahvillhauer/Desktop/data01-10/ScopeData_PC0812_251001_173156_prbs_amp1.mat');

samp_freq = 0.02; 
index_10 = 10/samp_freq +1; 
t      = ScopeData(index_10:end,1);
u      = ScopeData(index_10:end,2);
thetae = ScopeData(index_10:end,3);
alphae = ScopeData(index_10:end,4);

Kp = 34.8539; 
Ke = 28.332;
ytrend = thetae*Kp + alphae*Ke;  

% Apply same differentiation and filtering
af = 0.8;
Afilt = [1 -af];
Bfilt = (1-af)*[1 -1];
yf = filter(Bfilt,Afilt,ytrend);

% Simulate state-space model
Ts = 0.02;
sysd = ss(A,B,C,D,Ts);
y_sim = lsim(sysd, detrend(u), t - t(1), x0.X0);

% Compare simulation with measured data
c_darkblue = [0.00 0.20 0.60];
c_lime     = [0.20 0.80 0.20];
t0 = 61; t1 = 63;
idx = (t >= t0) & (t <= t1);

fig = figure('Color','w');
tl = tiledlayout(fig,1,2,'Padding','compact','TileSpacing','compact');

% Full time range
ax1 = nexttile(tl,1);
plot(t, yf, 'LineWidth', 3, 'Color', c_darkblue, ...
    'DisplayName', '$y_f$: filtered measurement'); hold on;
plot(t, y_sim, '--', 'LineWidth', 3, 'Color', c_lime, ...
    'DisplayName', 'State-space $\hat{y}_f$');
grid on; grid minor; xlim([t(1) t(end)]);
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
ylabel('Output $y$ [deg]','Interpreter','latex','FontSize',25)
title('\textbf{State-space Validation}','Interpreter','latex','FontSize',22);
set(ax1,'TickLabelInterpreter','latex','FontSize',22)
rmse_full = sqrt(mean((y_sim - yf).^2));
text(ax1,0.01,0.95, sprintf('RMSE = %.3g', rmse_full), ...
     'Units','normalized','Interpreter','latex','FontSize',14,'Color', c_darkblue);

% Zoomed view
ax2 = nexttile(tl,2);
plot(t(idx), yf(idx), 'LineWidth', 3, 'Color', c_darkblue); hold on;
plot(t(idx), y_sim(idx), '--', 'LineWidth', 3, 'Color', c_lime);
grid on; grid minor; xlim([t0 t1]);
legend('$y_f$ (measured filtered)','State-space $\hat y_f$', 'Interpreter','latex')
xlabel('Time $t$ [s]','Interpreter','latex','FontSize',25)
title({'\textbf{State-space Validation (zoomed)}', ...
       sprintf('\\textbf{Window: }$%g$--$%g$ s', t0, t1)}, 'Interpreter','latex','FontSize',22);
set(ax2,'TickLabelInterpreter','latex','FontSize',22)
rmse_win = sqrt(mean((y_sim(idx) - yf(idx)).^2));
text(ax2,0.01,0.95, sprintf('RMSE = %.3g', rmse_win), ...
     'Units','normalized','Interpreter','latex','FontSize',14,'Color', c_darkblue);
set(fig,'Units','centimeters'); 
fig.Position(3:4) = [24 10];
