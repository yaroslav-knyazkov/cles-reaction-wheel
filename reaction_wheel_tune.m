clc; clear; close all;

%% Load identified plant
load('reaction_wheel_plant.mat','G_frd');

%% User tuning parameters
PM_target = 60;       % Desired phase margin [deg]
wc = 20;               % Desired crossover frequency [rad/s]

plantSign = -1;       % -1: inverted plant, +1: normal plant

controllerType = 'PID';

%% Correct plant sign
P = plantSign * G_frd;

%% PID tuning options
opts = pidtuneOptions;
opts.PhaseMargin = PM_target;

%% Tune PID at specified crossover frequency
[C, info] = pidtune(P, controllerType, wc, opts);

%% Physical controller
C_physical = plantSign * C;

%% Open-loop responses
L = C * P;

%% Calculate actual margins
[Gm, PM_actual, Wcg, Wcp] = margin(L);

%% Display results
fprintf('\n===== PID TUNING RESULTS =====\n');
fprintf('Kp = %.6f\n', C.Kp);
fprintf('Ki = %.6f\n', C.Ki);
fprintf('Kd = %.6f\n', C.Kd);

fprintf('\n===== FREQUENCY RESPONSE =====\n');
fprintf('Target crossover = %.3f rad/s\n',wc);
fprintf('Actual crossover = %.3f rad/s\n',Wcg);
fprintf('Target PM = %.2f deg\n',PM_target);
fprintf('Actual PM = %.2f deg\n',PM_actual);

%% Frequency range
w = logspace( ...
    log10(min(P.Frequency)), ...
    log10(max(P.Frequency)), ...
    1000);

%% Frequency responses
[magP,phaseP] = bode(P,w);
[magL,phaseL] = bode(L,w);

magP = squeeze(magP);
magL = squeeze(magL);

phaseP = squeeze(phaseP);
phaseL = squeeze(phaseL);

magP_dB = 20*log10(magP);
magL_dB = 20*log10(magL);

%% Phase unwrap
phaseP = unwrap(deg2rad(phaseP))*180/pi;
phaseL = unwrap(deg2rad(phaseL))*180/pi;

%% Crossover values
[magL_wc,phaseL_wc] = bode(L,wc);

magL_wc_dB = 20*log10(squeeze(magL_wc));
phaseL_wc = squeeze(phaseL_wc);


%% Combined Bode diagram - White theme

figure('Name','PID Tuning Bode Diagram', ...
    'Color','w');

% Magnitude
subplot(2,1,1);

semilogx(w,magP_dB,'b','LineWidth',1.5);
hold on;
semilogx(w,magL_dB,'r','LineWidth',1.5);

yline(0,'k--','LineWidth',1);
xline(wc,'k:','LineWidth',1.5);

plot(wc,magL_wc_dB,'ro','MarkerFaceColor','r');

grid on;
set(gca,'Color','w','XColor','k','YColor','k');

ylabel('Magnitude (dB)');
title('Plant and Open-Loop Bode Response','Color','k');

legend('P(s)','L(s) = C(s)P(s)', ...
    '0 dB','Target crossover', ...
    'Location','best');

xlim([min(w) max(w)]);

% Phase
subplot(2,1,2);

semilogx(w,phaseP,'b','LineWidth',1.5);
hold on;
semilogx(w,phaseL,'r','LineWidth',1.5);

xline(wc,'k:','LineWidth',1.5);
plot(wc,phaseL_wc,'ro','MarkerFaceColor','r');

grid on;
set(gca,'Color','w','XColor','k','YColor','k');

xlabel('Frequency (rad/s)');
ylabel('Phase (deg)');

ylim([-270 90]);
yticks(-270:30:90);

legend('P(s)','L(s) = C(s)P(s)', ...
    'Target crossover', ...
    'Location','best');

xlim([min(w) max(w)]);

% White figure and black text
set(findall(gcf,'Type','axes'), ...
    'FontSize',11, ...
    'LineWidth',1);

set(findall(gcf,'Type','text'),'Color','k');

%% Save controller
k_p = C_physical.Kp;
k_i = C_physical.Ki;
k_d = C_physical.Kd;

save('reaction_wheel_PID.mat', ...
    'k_p','k_i','k_d');

disp('Saved: reaction_wheel_PID_gains.mat');
