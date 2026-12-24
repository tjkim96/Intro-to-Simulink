% Car power: run this script before you run the model.
m   = 1500;       % mass [kg]
g   = 9.81;       % gravitational acceleration [m/s^2]
Crr = 0.01;       % rolling resistance coefficient [-]
rho = 1.2;        % air density [kg/m^3]
Cd  = 0.3;        % drag coefficient [-]
A   = 2.5;        % frontal area [m^2]

tEnd   = 20;      % time to reach the final speed [s]
vFinal = 90/3.6;  % final speed, 90 km/h converted to [m/s]
a      = vFinal/tEnd;   % constant acceleration [m/s^2]
