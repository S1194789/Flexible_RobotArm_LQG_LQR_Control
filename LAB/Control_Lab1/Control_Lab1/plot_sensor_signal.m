% -----------------------------------------------------------
% Author : Sarah Villhauer, Hyejoo Kwon, Matthias Schmitt
% -----------------------------------------------------------
load('exp/ScopeData_PC0812_250917_184446.mat');
t      = ScopeData(:,1);   % time [s]
u      = ScopeData(:,2);   % input [V]
thetae = ScopeData(:,3);   % potentiometer [V]
alphae = ScopeData(:,4);   % strain gauge [V]
%% Plot the theta and alpha
figure;
subplot(3,1,1);
plot(t,u,'b'); ylabel('u [V]'); xlabel('Time [s]'); grid on;

subplot(3,1,2);
plot(t,thetae,'b'); ylabel('y = \theta [V]'); xlabel('Time [s]'); grid on;

subplot(3,1,3);
plot(t,alphae,'b'); ylabel('\alpha [V]'); xlabel('Time [s]'); grid on;

sgtitle('square wave, A= ±1, duration = 20 s, Ts = 0.02 s');
