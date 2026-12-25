function ok = compare_bath_step(modelName)
%COMPARE_BATH_STEP Overlay your response on the reference response.
%   COMPARE_BATH_STEP uses cooling_bath_step.slx in the current folder.
%   COMPARE_BATH_STEP('name') uses name.slx instead.
%   It uses the supplied values and does not save your model.
if nargin < 1, modelName = 'cooling_bath_step'; end
assert(isfile([modelName '.slx']), 'Save your model as %s.slx in this folder first.', modelName);
cooling_bath_step_parameters;
wasLoaded = bdIsLoaded(modelName);
load_system(modelName);
% A model that this function loads is closed unsaved, even after an error.
if ~wasLoaded, closer = onCleanup(@() close_system(modelName, 0)); end
scope = find_system(modelName, 'SearchDepth', 1, 'BlockType', 'Scope', 'Name', 'TemperatureScope');
assert(~isempty(scope), 'Keep the TemperatureScope block and leave T connected to it.');
ports = get_param(scope{1}, 'PortHandles');
wire = get_param(ports.Inport(1), 'Line');
assert(wire ~= -1 && get_param(wire, 'SrcPortHandle') ~= -1, 'TemperatureScope is not connected.');
source = get_param(wire, 'SrcPortHandle');
names = {'DataLogging', 'DataLoggingNameMode', 'DataLoggingName'};
before = cellfun(@(n) get_param(source, n), names, 'UniformOutput', false);
dirty = get_param(modelName, 'Dirty');
if wasLoaded
    restore = onCleanup(@() restoreLogging(modelName, source, names, before, dirty));
end
set_param(source, 'DataLogging', 'on', 'DataLoggingNameMode', 'Custom', 'DataLoggingName', 'T_check');
values = struct('A', A, 'm', m, 'h', h, 'cp', cp, 'T0', T0, 'Tenv', Tenv, ...
    'TenvFinal', TenvFinal, 'tStep', tStep, 'tEnd', tEnd);
in = Simulink.SimulationInput(modelName);
for name = fieldnames(values)'
    in = in.setVariable(name{1}, values.(name{1}));
end
in = in.setModelParameter('StopTime', num2str(tEnd), 'SignalLogging', 'on', ...
    'SignalLoggingName', 'logsout', 'ReturnWorkspaceOutputs', 'on');
out = sim(in);
signal = out.logsout.get('T_check').Values;
t = signal.Time(:);
T = signal.Data(:);

% Exact response: one exponential for each constant bath temperature.
Tstep = Tenv + (T0 - Tenv)*exp(-tStep/tau);
reference = @(s) (s < tStep).*(Tenv + (T0 - Tenv)*exp(-s/tau)) ...
    + (s >= tStep).*(TenvFinal + (Tstep - TenvFinal)*exp(-max(s - tStep, 0)/tau));
difference = T - reference(t);
s = linspace(0, tEnd, 1351)';

tiledlayout(2, 1);
nexttile
plot(s, reference(s), 'k-', t, T, 'r--', 'LineWidth', 1.5);
hold on
stairs([0 tStep tEnd], [Tenv TenvFinal TenvFinal], 'b:', 'LineWidth', 1.5);
hold off
style('Component temperature', 'Temperature ($^{\circ}$C)');
legend('Reference', 'Your model', 'Bath', 'Interpreter', 'latex', 'Location', 'northeast');
xlim([0 tEnd]);
nexttile
plot(t, difference, 'r-', 'LineWidth', 1.5);
style('Difference from reference', 'Difference ($^{\circ}$C)');
yline([-0.1 0.1], 'k:');
limit = max(0.12, 1.1*max(abs(difference)));
xlim([0 tEnd]);
ylim([-limit limit]);

passed = max(abs(difference)) < 0.1;
words = {'NOT YET', 'ok     '};
fprintf('%s  Your response matches the reference within 0.1 degC (largest difference %.4f degC).\n', ...
    words{passed + 1}, max(abs(difference)));
if nargout > 0, ok = passed; end
end

function style(titleText, yText)
grid on
set(gca, 'TickLabelInterpreter', 'latex', 'FontSize', 11);
title(titleText, 'Interpreter', 'latex');
xlabel('Time (s)', 'Interpreter', 'latex');
ylabel(yText, 'Interpreter', 'latex');
end

function restoreLogging(modelName, source, names, before, dirty)
for n = 1:numel(names)
    set_param(source, names{n}, before{n});
end
set_param(modelName, 'Dirty', dirty);
end
