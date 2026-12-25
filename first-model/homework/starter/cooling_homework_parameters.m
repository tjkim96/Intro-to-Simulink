% Supplied values for the two cooling-model problems (Problems 1 and 2).
% Run this script before you open or run either model.
D = 0.050;          % cylinder diameter [m]
L = 0.020;          % cylinder thickness [m]
rho = 2700;         % aluminum density [kg/m^3]
cp = 900;           % specific heat [J/(kg K)]
h = 100;            % convection coefficient [W/(m^2 K)], illustrative value
T0 = 80;            % initial component temperature [degC]
Tenv = 25;          % bath temperature [degC]
tEnd = 675;         % stop time [s]
A = pi*D*L + pi*D^2/2;      % wetted area [m^2]
m = rho*pi*D^2*L/4;         % mass [kg]
