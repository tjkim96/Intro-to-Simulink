function reference = cooling_reference(p,t,bathMode)
%COOLING_REFERENCE Exact and ode45 references on the same time grid.
%   R = COOLING_REFERENCE(p,t,'constant') uses a constant bath.
%   R = COOLING_REFERENCE(p,t,'step') splits ode45 at the bath step.
%   An exact/numerical match verifies equations, not a real cooling process.
if nargin < 1 || isempty(p), p = cooling_parameters(); end
if nargin < 2 || isempty(t), t = (0:1:p.tEnd)'; end
if nargin < 3, bathMode = 'constant'; end
validateattributes(t,{'double'},{'real','vector','finite','nonnegative'});
t = t(:);
assert(numel(t)>1 && all(diff(t)>0),'Cooling:TimeGrid', ...
    'Reference times must be strictly increasing with at least two entries.');
assert(t(end)<=p.tEnd,'Cooling:TimeRange','Time exceeds stop time.');
bathMode = validatestring(bathMode,{'constant','step'});
T_exact = p.Tenv + (p.T0-p.Tenv)*exp(-t/p.tau);
Tenv = p.Tenv*ones(size(t));
options = odeset('RelTol',1e-9,'AbsTol',1e-11,'MaxStep',0.5);
if strcmp(bathMode,'constant') || t(end)<=p.tStep
    solution = ode45(@(~,T)(p.Tenv-T)/p.tau,[0 t(end)],p.T0,options);
    T_ode45 = deval(solution,t)';
else
    step = p.tStep;
    Tstep = p.Tenv + (p.T0-p.Tenv)*exp(-step/p.tau);
    after = t>=step;
    T_exact(after) = p.TenvFinal + ...
        (Tstep-p.TenvFinal)*exp(-(t(after)-step)/p.tau);
    Tenv(after) = p.TenvFinal;
    first = ode45(@(~,T)(p.Tenv-T)/p.tau,[0 step],p.T0,options);
    % Carry the NUMERICAL final state into the second integration segment.
    second = ode45(@(~,T)(p.TenvFinal-T)/p.tau, ...
        [step t(end)],deval(first,step),options);
    T_ode45 = zeros(size(t));
    T_ode45(~after) = deval(first,t(~after))';
    T_ode45(after) = deval(second,t(after))';
end
reference = struct('t',t,'T_exact',T_exact, ...
    'T_ode45',T_ode45,'Tenv',Tenv,'bathMode',bathMode);
end
