%% presentation_plots_sweeps.m
%  Simulation sweeps for two presentation plots:
%    A. Current-sharing error vs resonant-capacitor mismatch (50% load, Lm matched)
%       -> shows the two-level error grows with tolerance; three-level stays near zero
%    B. Current-sharing error vs load in the paper's worst case (Cr +5%, Lm -5%, Fig. 7a)
%       -> shows how each converter behaves where the paper says light load is poor
%  Uses the same models, params files and To Workspace signals as compare_models.m
%  (vin, iin, vo, io, io1, io2). Results: sweep_results.mat + PNGs in 'presentation_plots'.

clc;
models = struct( ...
    'name',   {'coupled_llc',   'coupled_llc_3L'}, ...     % <-- your .slx names
    'params', {'llc_params',    'llc3l_params'}, ...        % <-- your params file names
    'label',  {'Two-level',     'Three-level'});

do_mismatch_sweep  = true;     % plot A: 5 runs per model
do_worstcase_sweep = true;     % plot B: 6 runs per model
b_vec    = [1.00 1.025 1.05 1.075 1.10];     % Cr2 / Cr1
load_pct = [10 20 30 50 75 100];
Prated = 1000;  Vnom = 48;  fs = 90e3;
Tmin = 40e-3;  Tavg = 2e-3;  Co_total = 200e-6;
MaxStep = '2e-8';  RelTol = '1e-4';  use_parsim = false;

outdir = 'presentation_plots';  if ~exist(outdir,'dir'), mkdir(outdir); end
c2L = [0.45 0.45 0.45];  c3L = [0.00 0.45 0.74];  cRef = [0.70 0.70 0.70];
set(groot, 'defaultAxesFontSize', 12, 'defaultLineLineWidth', 1.8, 'defaultFigureColor', 'w');

nM = numel(models);
sigA = nan(nM, numel(b_vec));  sigB = nan(nM, numel(load_pct));
for m = 1:nM
    M = models(m);
    fprintf('\n===== %s =====\n', M.label);
    P = readParams(M.params);
    load_system(M.name);
    oldInit = get_param(M.name, 'InitFcn');  set_param(M.name, 'InitFcn', '');
    try
        if do_mismatch_sweep           % ---- A: Cr mismatch at 50% load, Lm matched
            R50 = Vnom^2/(0.5*Prated);
            in = Simulink.SimulationInput.empty;
            for k = 1:numel(b_vec)
                ov = struct('fs', fs, 'Rload', R50, 'Cr2', b_vec(k)*P.Cr1, 'Lm2', P.Lm1);
                in(k) = makeInput(M.name, P, ov, Tmin, Tavg, MaxStep, RelTol);
            end
            sigA(m,:) = sigmaOf(runSims(in, use_parsim));
        end
        if do_worstcase_sweep          % ---- B: paper's worst case, sigma vs load
            in = Simulink.SimulationInput.empty;
            for k = 1:numel(load_pct)
                Rl = Vnom^2/(Prated*load_pct(k)/100);
                ov = struct('fs', fs, 'Rload', Rl, 'Cr2', 1.05*P.Cr1, 'Lm2', 0.95*P.Lm1);
                in(k) = makeInput(M.name, P, ov, max(Tmin, 5*Rl*Co_total), Tavg, MaxStep, RelTol);
            end
            sigB(m,:) = sigmaOf(runSims(in, use_parsim));
        end
    catch err
        set_param(M.name, 'InitFcn', oldInit);  rethrow(err);
    end
    set_param(M.name, 'InitFcn', oldInit);
end
save('sweep_results.mat', 'models', 'b_vec', 'load_pct', 'sigA', 'sigB');

% ----------------------------- plots -----------------------------
if do_mismatch_sweep
    fA = figure('Name','Sigma vs Cr mismatch'); hold on; grid on; box on;
    x = (b_vec - 1)*100;
    plot(x, sigA(1,:), '-o', 'Color', c2L, 'MarkerFaceColor', c2L, 'DisplayName', models(1).label);
    plot(x, sigA(2,:), '-o', 'Color', c3L, 'MarkerFaceColor', c3L, 'LineWidth', 2.6, 'DisplayName', models(2).label);
    text(x(end)+0.2, sigA(1,end), sprintf('%.2f%%', sigA(1,end)), 'Color', c2L);
    text(x(end)+0.2, sigA(2,end), sprintf('%.2f%%', sigA(2,end)), 'Color', c3L);
    xlim([-0.5 11.5]);
    xlabel('Resonant-capacitor mismatch, C_{r2} vs C_{r1} (%)'); ylabel('Current-sharing error \sigma (%)');
    title({'Two-level error grows with component tolerance; three-level stays near zero', ...
           '50% load, L_m matched, 90 kHz, open loop'});
    legend('Location','northwest');
    savefig_png(fA, outdir, 'A_sigma_vs_Cr_mismatch');
end
if do_worstcase_sweep
    fB = figure('Name','Sigma vs load, worst case'); hold on; grid on; box on;
    plot(load_pct, sigB(1,:), '-o', 'Color', c2L, 'MarkerFaceColor', c2L, 'DisplayName', models(1).label);
    plot(load_pct, sigB(2,:), '-o', 'Color', c3L, 'MarkerFaceColor', c3L, 'LineWidth', 2.6, 'DisplayName', models(2).label);
    plot([20 50 75 100], [4.94 3.28 3.59 3.80], '--o', 'Color', cRef, 'DisplayName', 'Paper hardware (C_r +7%, L_m +5%, for reference)');
    xlabel('Load (% of 1 kW)'); ylabel('Current-sharing error \sigma (%)');
    title({'Paper''s worst case: C_r +5%, L_m -5% (its Fig. 7a)', ...
           'Where the two-level converter is expected to share worst at light load'});
    legend('Location','northeast');
    savefig_png(fB, outdir, 'B_sigma_vs_load_worst_case');
end
disp(table(((b_vec-1)*100).', sigA(1,:).', sigA(2,:).', 'VariableNames', {'Cr_mismatch_pct','Sigma_2L','Sigma_3L'}));
disp(table(load_pct.', sigB(1,:).', sigB(2,:).', 'VariableNames', {'Load_pct','Sigma_2L','Sigma_3L'}));

% =============================== helpers ===============================
function P = readParams(scriptName)
    f = which(scriptName);
    if isempty(f), error('Cannot find "%s.m" in %s.', scriptName, pwd); end
    P = evalParamsCode(fileread(f));
end

function P__ = evalParamsCode(code__)
    eval(code__);  clear code__
    v__ = who;  P__ = struct();
    for i__ = 1:numel(v__), P__.(v__{i__}) = eval(v__{i__}); end
end

function in = makeInput(mdl, P, ov, Tstop, Tavg, MaxStep, RelTol)
    in = Simulink.SimulationInput(mdl);
    f = fieldnames(P);   for i = 1:numel(f), in = in.setVariable(f{i}, P.(f{i})); end
    g = fieldnames(ov);  for i = 1:numel(g), in = in.setVariable(g{i}, ov.(g{i})); end
    in = in.setModelParameter('StopTime', num2str(Tstop), 'MaxStep', MaxStep, 'RelTol', RelTol, ...
                              'SimscapeLogType', 'none');
    Tk = round(Tavg*ov.fs)/ov.fs;
    in = in.setPostSimFcn(@(o) reduceOut(o, Tk));
end

function out = runSims(in, use_parsim)
    if use_parsim
        out = parsim(in, 'ShowProgress', 'on', 'TransferBaseWorkspaceVariables', 'off');
    else
        out = sim(in, 'ShowProgress', 'on');
    end
end

function r = reduceOut(o, Tk)
    r = struct('Io1', NaN, 'Io2', NaN);
    if ~isempty(o.ErrorMessage) || ~all(ismember({'io1','io2'}, o.who)), return; end
    [t, x1] = ts(o, 'io1');  m = t >= t(end) - Tk;  T = t(m);  dT = T(end) - T(1);
    r.Io1 = trapz(T, x1(m)) / dT;
    r.Io2 = trapz(T, interpTS(o, 'io2', T)) / dT;
end

function s = sigmaOf(out)
    s = nan(1, numel(out));
    for k = 1:numel(out)
        if ~isempty(out(k).ErrorMessage)
            warning('Run %d failed: %s', k, out(k).ErrorMessage); continue;
        end
        s(k) = 100*abs(out(k).Io1 - out(k).Io2) / (out(k).Io1 + out(k).Io2);
    end
end

function [t, x] = ts(o, name)
    s = o.(name);  [t, ia] = unique(s.Time);  x = s.Data(ia);
end

function y = interpTS(o, name, T)
    [t, x] = ts(o, name);  y = interp1(t, x, T);
end

function savefig_png(f, outdir, name)
    file = fullfile(outdir, [name '.png']);
    try, exportgraphics(f, file, 'Resolution', 200); catch, saveas(f, file); end
end
