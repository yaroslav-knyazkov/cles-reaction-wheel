%% FOC
V_max = 24;
I_max = 50;

L = 24e-6;
R = 30e-3;

k_M = 55e-3;

%% SIX STEP
I_max = (sqrt(3)/2)*I_max;

L = 2*L;
R = 2*R;

k_M = (2*sqrt(3)/pi)*k_M;
k_e = k_M;
