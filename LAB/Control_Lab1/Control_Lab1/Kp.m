%% Compute Kp
% -----------------------------------------------------------
% Author : Sarah Villhauer, Hyejoo Kwon, Matthias Schmitt
% -----------------------------------------------------------
% Parameters
degree = [45, 0, -45]; 
theta_e = [1.1157, -0.17825,-1.4665 ]; 
%% Compute the optimal slope(kp)
p_theta = polyfit(theta_e, degree, 1);
Kp_1 = p_theta(1) ;
disp(Kp_1)
%% Print and Plot
figure;
scatter(theta_e, degree,'filled'); hold on; 
plot(theta_e, polyval(p_theta, theta_e), 'r-', 'LineWidth', 2);
xlabel("Voltage[V]");
ylabel("Angle [deg]");
fprintf('Kp = %.3f deg/V\n', Kp_1);
title(sprintf('Kp = %.2f deg/V', Kp_1));
legend('Measured data','Least-squares fit(Kp)','Location','southeast')

grid on;
