function ok = check_falling_object(modelName)
%CHECK_FALLING_OBJECT Compare your model with the exact velocity.
%   CHECK_FALLING_OBJECT checks falling_object.slx in the current folder.
%   CHECK_FALLING_OBJECT('name') checks name.slx instead.
%   The check uses the supplied values and does not save your model.
if nargin < 1, modelName = 'falling_object'; end
assert(isfile([modelName '.slx']), 'Save your model as %s.slx in this folder first.', modelName);
falling_object_parameters;
wasLoaded = bdIsLoaded(modelName);
load_system(modelName);
% A model that this function loads is closed unsaved, even after an error.
if ~wasLoaded, closer = onCleanup(@() close_system(modelName, 0)); end
scope = find_system(modelName, 'SearchDepth', 1, 'BlockType', 'Scope', 'Name', 'VelocityScope');
assert(~isempty(scope), 'Keep the VelocityScope block and connect your velocity to it.');
ports = get_param(scope{1}, 'PortHandles');
wire = get_param(ports.Inport(1), 'Line');
assert(wire ~= -1 && get_param(wire, 'SrcPortHandle') ~= -1, 'VelocityScope is not connected yet.');
source = get_param(wire, 'SrcPortHandle');
names = {'DataLogging', 'DataLoggingNameMode', 'DataLoggingName'};
before = cellfun(@(n) get_param(source, n), names, 'UniformOutput', false);
dirty = get_param(modelName, 'Dirty');
if wasLoaded
    restore = onCleanup(@() restoreLogging(modelName, source, names, before, dirty));
end
set_param(source, 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'v_check');
values = struct('m', m, 'g', g, 'c', c, 'v0', v0, 'tEnd', tEnd);
[t, v] = runModel(modelName, values);
exact = m*g/c*(1 - exp(-c*t/m)) + v0*exp(-c*t/m);
startsRight = abs(v(1) - v0) < 0.01;
matches = max(abs(v - exact)) < 0.05;
values.c = 2*c;
[t2, v2] = runModel(modelName, values);
exact2 = m*g/values.c*(1 - exp(-values.c*t2/m)) + v0*exp(-values.c*t2/m);
follows = max(abs(v2 - exact2)) < 0.05;
report(startsRight, 'The velocity starts at v0');
report(matches, 'The velocity matches the exact solution within 0.05 m/s');
report(follows, 'The model still matches when c is doubled');
fprintf('Final velocity %.3f m/s. Terminal velocity m*g/c = %.3f m/s.\n', v(end), m*g/c);
passed = startsRight && matches && follows;
if nargout > 0, ok = passed; end
end

function [t, v] = runModel(modelName, values)
in = Simulink.SimulationInput(modelName);
for name = fieldnames(values)'
    in = in.setVariable(name{1}, values.(name{1}));
end
in = in.setModelParameter('StopTime', num2str(values.tEnd), 'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout', 'ReturnWorkspaceOutputs', 'on');
out = sim(in);
signal = out.logsout.get('v_check').Values;
t = signal.Time(:);
v = signal.Data(:);
end

function restoreLogging(modelName, source, names, before, dirty)
for n = 1:numel(names)
    set_param(source, names{n}, before{n});
end
set_param(modelName, 'Dirty', dirty);
end

function report(passed, text)
words = {'NOT YET', 'ok     '};
fprintf('%s  %s\n', words{passed + 1}, text);
end
