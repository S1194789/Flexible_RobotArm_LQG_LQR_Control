%% Compute Ke
% -----------------------------------------------------------
% Author : Sarah Villhauer, Hyejoo Kwon, Matthias Schmitt
% -----------------------------------------------------------
% Parameters
L = 0.415;
slot = 0.0066;
steps = -7 : 7;
D = steps * slot ; 
alpha_deg = (180/pi) * (D ./ L);
alpha_e = [-0.1611328125,-0.13671875,-0.107421875, -0.078125,-0.0439453125,  -0.01953125, 0.009765625, 0.0439453125, 0.0830078125, 0.1220703125, 0.15625, 0.1806640625, 0.219726562500000, 0.244140625000000,0.278320312500000];
%% Compute the optimal slope(ke)
p_alpha = polyfit(alpha_e, alpha_deg, 1);
Ke_gain = p_alpha(1);       % slope
%% Print and Plot
fprintf('Ke = %.3f deg/V\n', Ke_gain);
figure;
scatter(alpha_e, alpha_deg, 'filled'); hold on;
plot(alpha_e, polyval(p_alpha, alpha_e), 'r-', 'LineWidth', 2);
xlabel('Voltage[V]'); ylabel('Angle[deg]');
title(sprintf('Ke = %.2f deg/V', Ke_gain));
legend('Measured data','Least-squares fit(Ke)','Location','southeast')
grid on;


