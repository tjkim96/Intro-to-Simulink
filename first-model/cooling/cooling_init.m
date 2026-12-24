% COOLING_INIT Supplied initialization script.
% Run this script, then open cooling.slx and press Run.
% Edit the primary values below, then rerun the ENTIRE script.
% All derived quantities are recomputed; there are no hidden model callbacks.
D = 0.050;       % Cylinder diameter [m]
L = 0.020;      % Cylinder thickness [m]
rho = 2700;         % Typical aluminum density [kg/m^3]
cp = 900;           % Rounded typical specific heat [J/(kg K)]
k = 167;             % Conductivity: Biot check only [W/(m K)]
h = 100;            % Illustrative, uncalibrated convection [W/(m^2 K)]
T0 = 80;               % Initial component temperature [degC]
Tenv = 25;             % Prescribed bath temperature [degC]
tEnd = 675;         % Five nominal time constants [s]
TenvFinal = 40;         % Step-extension final bath temperature [degC]
tStep = 270;     % Step-extension change time [s]

p = cooling_parameters(struct('D',D, ...
    'L',L,'rho',rho, ...
    'cp',cp,'k',k,'h',h, ...
    'T0',T0,'Tenv',Tenv,'tEnd',tEnd, ...
    'TenvFinal',TenvFinal,'tStep',tStep));
V = p.V;
A = p.A;
m = p.m;
C = p.C;
tau = p.tau;
Lc = p.Lc;
Bi = p.Bi;
fprintf('tau = %.3f s; Bi = %.5f; initial T = %.1f degC\n',tau,Bi,T0);
