clc; clear; close all;

%% Solver parameters
t_f = 5;
dt = 1e-3;

%% Motor constants
motor;

%% Reaction wheel constants
I_w = 890906.76 * 1e-3 * (1e-3)^2;
I_r = 5358770.69 * 1e-3 * (1e-3)^2 - I_w;

%% PID
load('reaction_wheel_PID.mat');