clc; clear; close;

%%
reaction_wheel_init

%% Log-sweep parameters
V_amp = V_max;

w_0 = .1;
w_f = 100;

w_n = pi/dt;
t_f = 60;

%%
out = sim('reaction_wheel_ident');

%%
% Extract input and output data
t = out.V.Time;
u = out.V.Data;
y = out.omega_r.Data;

t = t(:);
u = u(:);
y = y(:);

% Sampling frequency
Ts = mean(diff(t));
Fs = 1/Ts;

% Estimate frequency response
[H,f] = tfestimate(u,y,[],[],[],Fs);

% Convert Hz to rad/s
w = 2*pi*f;

% Keep only valid measured frequencies within sweep range
idx = (w >= w_0) & (w <= w_f) & ...
    isfinite(H) & (abs(H) > 0);

w_measured = w(idx);
H_measured = H(idx);

%% Create frequency response model (FRD)
G_frd = frd(H_measured, w_measured);

% Save FRD model for future PID tuning
save('reaction_wheel_plant.mat', ...
    'G_frd', 'w_measured', 'H_measured');

%% Export measured Bode data to CSV
Magnitude_dB = 20*log10(abs(H_measured));
Phase_deg = rad2deg(unwrap(angle(H_measured)));

BodeData = table( ...
    w_measured, ...
    Magnitude_dB, ...
    Phase_deg, ...
    real(H_measured), ...
    imag(H_measured), ...
    'VariableNames', ...
    {'Frequency_rad_s','Magnitude_dB','Phase_deg','Real','Imaginary'});

writetable(BodeData,'reaction_wheel_bode.csv');

%% Plot measured Bode response
figure;

subplot(2,1,1)
semilogx(w_measured,Magnitude_dB)
grid on
ylabel('Magnitude (dB)')
title('Identified Frequency Response')
xlim([min(w_measured) max(w_measured)])

subplot(2,1,2)
semilogx(w_measured,Phase_deg)
grid on
xlabel('Frequency (rad/s)')
ylabel('Phase (deg)')
ylim([-180 180])
yticks(-180:30:180)
xlim([min(w_measured) max(w_measured)])

%% Display saved model
disp('Frequency response model saved as reaction_wheel_plant.mat')
disp('Bode data exported as reaction_wheel_bode.csv')