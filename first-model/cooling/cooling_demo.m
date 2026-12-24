function result = cooling_demo(p,bathMode,exportFolder)
%COOLING_DEMO Supplied comparison display for the cooling model.
%   Run cooling_init first, then COOLING_DEMO(p).
%   COOLING_DEMO(p,'step') displays the input-step model preview.
%   Copy this helper and the cooling initialization/parameter/simulation/
%   reference helpers into the working folder with the student's own models.
%   The helper simulates the selected model with the supplied parameter struct.
%   Initial-condition edits require rerunning the FULL initialization script.
if nargin < 1 || isempty(p), p = cooling_parameters(); end
if nargin < 2, bathMode = 'constant'; end
if nargin < 3, exportFolder = ''; end
bathMode = validatestring(bathMode,{'constant','step'});
% Single source of truth: warn if a base-workspace value no longer matches p
% (for example, T0 was typed at the Command Window instead of edited in the script).
for name = {'T0','Tenv','h','tEnd','TenvFinal','tStep'}
    if evalin('base',sprintf('exist(''%s'',''var'')',name{1})) && ...
            evalin('base',name{1}) ~= p.(name{1})
        warning('Cooling:StaleParameters', ...
            ['%s in the workspace (%g) differs from p.%s (%g). ' ...
            'Edit the value in cooling_init.m and rerun the ENTIRE script.'], ...
            name{1},evalin('base',name{1}),name{1},p.(name{1}));
    end
end
modelName = 'cooling';
if strcmp(bathMode,'step'), modelName = 'cooling_step'; end
result = cooling_simulate(p,modelName);

f = figure('Name','Cooling Model and Equation References','Color','w', ...
    'Position',[80 80 1200 780],'Visible','on');
tiledlayout(f,2,1,'TileSpacing','compact','Padding','compact');
ax = nexttile; hold(ax,'on');
if strcmp(bathMode,'constant')
    plot(ax,result.t,result.T,'Color',[0.10 0.35 0.60],'LineWidth',2,'DisplayName','Simulink $T$');
    plot(ax,result.t,result.reference.T_exact,'k--','LineWidth',1.2,'DisplayName','Exact solution');
    sample = 1:45:numel(result.t);
    plot(ax,result.t(sample),result.reference.T_ode45(sample),'o', ...
        'Color',[0.75 0.32 0.07],'MarkerSize',5,'DisplayName','Supplied ode45');
    title(ax,'Constant-Bath Response','Interpreter','latex');
    yline(ax,p.Tenv,':','Bath temperature','HandleVisibility','off','Interpreter','latex','FontSize',12);
    if p.T0>50 && p.Tenv<50
        Ttarget = 50;
        tTarget = p.tau*log((p.T0-p.Tenv)/(Ttarget-p.Tenv));
        plot(ax,tTarget,Ttarget,'s','Color',[0.3 0.3 0.3],'MarkerFaceColor','w', ...
            'HandleVisibility','off');
        text(ax,tTarget+20,Ttarget+4,sprintf('50$\\,^{\\circ}$C at $t \\approx %.1f$ s',tTarget), ...
            'Interpreter','latex','FontSize',13);
    end
else
    plot(ax,result.t,result.T,'Color',[0.10 0.35 0.60],'LineWidth',2,'DisplayName','Component $T$');
    stairs(ax,result.t,result.reference.Tenv,'--','Color',[0.75 0.32 0.07], ...
        'LineWidth',1.6,'DisplayName','Prescribed bath $T_{\mathrm{env}}(t)$');
    xline(ax,p.tStep,':','Bath step','HandleVisibility','off','Interpreter','latex','FontSize',12);
    title(ax,'Bath-Step Preview','Interpreter','latex');
end
ylabel(ax,'Temperature, $T$ ($^{\circ}$C)','Interpreter','latex');
xlim(ax,[0 p.tEnd]); grid(ax,'on');
set(ax,'FontSize',13,'TickLabelInterpreter','latex');
legend(ax,'Location','northeast','Interpreter','latex');
ax = nexttile; hold(ax,'on');
patch(ax,[0 p.tEnd p.tEnd 0],[-.02 -.02 .02 .02],[.92 .96 .92], ...
    'EdgeColor','none','HandleVisibility','off');
plot(ax,result.t,result.T-result.reference.T_exact,'Color',[0.10 0.35 0.60], ...
    'LineWidth',1.3,'DisplayName','Simulink');
plot(ax,result.t,result.reference.T_ode45-result.reference.T_exact,'--', ...
    'Color',[0.75 0.32 0.07],'LineWidth',1.2,'DisplayName','ode45');
yline(ax,.02,':','HandleVisibility','off'); yline(ax,-.02,':','HandleVisibility','off');
title(ax,'Numerical Agreement Band: $\pm$0.02$\,^{\circ}$C','Interpreter','latex');
xlabel(ax,'Time, $t$ (s)','Interpreter','latex'); ylabel(ax,'Difference from exact ($^{\circ}$C)','Interpreter','latex');
xlim(ax,[0 p.tEnd]); ylim(ax,[-.025 .025]); grid(ax,'on');
set(ax,'FontSize',13,'TickLabelInterpreter','latex');
legend(ax,'Location','best','Interpreter','latex');

fprintf('Initial T: %.8f degC; expected T0: %.8f degC\n',result.T(1),p.T0);
fprintf('tau: %.8f s; stop time: %.8f s\n',p.tau,p.tEnd);
fprintf('Max absolute Simulink-exact difference: %.8g degC\n',result.maxAnalyticError);
fprintf('Max absolute Simulink-ode45 difference: %.8g degC\n',result.maxOde45Error);
fprintf('Final T: %.8f degC\n',result.T(end));
if ~isempty(exportFolder)
    if ~isfolder(exportFolder), mkdir(exportFolder); end
    tag = sprintf('%s_T0_%g',bathMode,p.T0);
    exportgraphics(f,fullfile(exportFolder,[tag '.png']),'Resolution',180);
    print(f,fullfile(exportFolder,[tag '.svg']),'-dsvg');
    results = table(result.t,result.T,result.reference.T_exact,result.reference.T_ode45, ...
        result.reference.Tenv,'VariableNames',{'t','T','T_exact','T_ode45','Tenv'});
    results.Properties.VariableUnits = {'s','degC','degC','degC','degC'};
    writetable(results,fullfile(exportFolder,[tag '.csv']));
end
end
