function p = cooling_parameters(overrides)
%COOLING_PARAMETERS Physical parameters and consistently derived values.
%   P = COOLING_PARAMETERS returns the approved nominal example.
%   P = COOLING_PARAMETERS(struct('h',200)) changes a primary
%   parameter and recomputes area, mass, thermal capacitance, tau, and Biot.
%   Values are teaching assumptions, not calibrated experimental data.
if nargin == 0
    overrides = struct();
end
assert(isstruct(overrides) && isscalar(overrides), ...
    'Cooling:InvalidOverrides','Overrides must be a scalar structure.');
p = struct('D',0.050,'L',0.020, ...
    'rho',2700,'cp',900,'k',167,'h',100, ...
    'T0',80,'Tenv',25,'tEnd',675, ...
    'TenvFinal',40,'tStep',270);
names = fieldnames(overrides);
for n = 1:numel(names)
    assert(isfield(p,names{n}),'Cooling:UnknownParameter', ...
        'Unknown or derived parameter: %s',names{n});
    p.(names{n}) = overrides.(names{n});
end
positive = {'D','L','rho','cp', ...
    'k','h','tEnd','tStep'};
for n = 1:numel(positive)
    validateattributes(p.(positive{n}),{'double'}, ...
        {'real','scalar','finite','positive'},mfilename,positive{n});
end
for name = {'T0','Tenv','TenvFinal'}
    validateattributes(p.(name{1}),{'double'}, ...
        {'real','scalar','finite'},mfilename,name{1});
end
assert(p.tStep < p.tEnd,'Cooling:StepOutsideRun', ...
    'The supplied step extension requires 0 < step time < stop time.');
p.V = pi*p.D^2*p.L/4;
p.A = pi*p.D*p.L + pi*p.D^2/2;
p.m = p.rho*p.V;
p.C = p.m*p.cp;
p.tau = p.C/(p.h*p.A);
p.Lc = p.V/p.A;
p.Bi = p.h*p.Lc/p.k;
end
