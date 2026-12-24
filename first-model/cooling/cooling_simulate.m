function result = cooling_simulate(p,modelName,solverOptions,blockChanges)
%COOLING_SIMULATE Supplied simulation helper.
%   Changes are temporary SimulationInput overrides, not saved model edits.
if nargin < 1 || isempty(p), p = cooling_parameters(); end
if nargin < 2, modelName = 'cooling'; end
if nargin < 3, solverOptions = struct(); end
if nargin < 4, blockChanges = struct([]); end
modelName = validatestring(modelName,{'cooling','cooling_step'});
in = Simulink.SimulationInput(modelName);
names = fieldnames(p);
for n = 1:numel(names)
    in = in.setVariable(names{n},p.(names{n}));
end
in = in.setModelParameter('StartTime','0','StopTime',num2str(p.tEnd,17), ...
    'SolverType','Variable-step','Solver','ode45','RelTol','1e-6', ...
    'AbsTol','1e-8','MaxStep','1','SignalLogging','on', ...
    'SignalLoggingName','logsout','ReturnWorkspaceOutputs','on');
names = fieldnames(solverOptions);
for n = 1:numel(names)
    in = in.setModelParameter(names{n},solverOptions.(names{n}));
end
for n = 1:numel(blockChanges)
    blockPath = Simulink.ID.getFullName([modelName ':' blockChanges(n).SID]);
    in = in.setBlockParameter(blockPath,blockChanges(n).Parameter,blockChanges(n).Value);
end
out = sim(in);
tRaw = out.logsout.get('T').Values.Time;
TRaw = out.logsout.get('T').Values.Data;
assert(all(isfinite(TRaw)),'Cooling:Nonfinite','Nonfinite simulation output.');
[uniqueTime,index] = unique(tRaw,'last');
t = unique([(0:1:p.tEnd)';p.tEnd]);
if strcmp(modelName,'cooling_step')
    t = unique([t;p.tStep]);
    bathMode = 'step';
else
    bathMode = 'constant';
end
% Linear interpolation of continuous temperature onto a common 1 s grid.
T = interp1(uniqueTime,TRaw(index),t,'linear');
reference = cooling_reference(p,t,bathMode);
result = struct('model',modelName,'parameters',p,'t',t, ...
    'T',T,'tRaw',tRaw, ...
    'TRaw',TRaw,'reference',reference, ...
    'maxAnalyticError',max(abs(T-reference.T_exact)), ...
    'maxOde45Error',max(abs(T-reference.T_ode45)));
end
