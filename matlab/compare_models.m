%% compare_models.m
%  Compares the paper's 2-level coupled LLC with the 3-level stacked coupled LLC:
%    1) Efficiency vs load        (fixed fs)
%    2) Current-sharing error vs load (sigma = |Io1-Io2|/(Io1+Io2))
%    3) Efficiency vs frequency   (full load)
%
%  BOTH models need these "To Workspace" blocks (Save format = Timeseries):
%     vin  - DC source voltage          iin - DC source current (sensor in series with the source)
%     vo   - output voltage             io  - load current (sensor in series with Ro)
%     io1  - channel-1 output current = i_D11 + i_D12   (Sum block of the two T1 diode currents)
%     io2  - channel-2 output current = i_D21 + i_D22   (Sum block of the two T2 diode currents)
%  and block parameters written with variables (fs, td, Rload, Cr1, ... and phi in the 3-level model).
%
%  Each model's own parameter file is read into a separate struct and passed to its runs,
%  so the two files (which use the same variable names) can't overwrite each other.

clc;

% ----------------------------- set up -----------------------------
models = struct( ...
    'name',   {'coupled_llc',               'coupled_llc_3L'}, ...      % <-- your .slx names (no extension)
    'params', {'llc_params',                'llc3l_params'}, ...
    'label',  {'2-level (paper, 340 V)',    '3-level stacked (680 V)'});

fs_fixed  = 90e3;                       % load sweep frequency
load_pct  = [10 20 30 50 75 100];       % % of 1 kW
fs_vec    = (70:5:110)*1e3;             % frequency sweep at full load
Prated = 1000;  Vnom = 48;
Co_total = 200e-6;                      % used only to choose stop time
Tavg     = 2e-3;                        % averaging window at the end of each run
Tmin     = 40e-3;                       % minimum run length - raise it if the 3-level currents are still settling
MaxStep  = '2e-8';  RelTol = '1e-4';

do_freq_sweep = true;                   % set false to save time
use_parsim    = false;                  % true if you have Parallel Computing Toolbox

% paper data (experimental) for comparison
paper_eff_load = [10 30 50 80 100];   paper_eff = [88.2 95.1 96.3 97.1 96.4];
paper_sig_load = [20 50 75 100];      paper_sig = [4.94 3.28 3.59 3.80];

% ----------------------------- run -----------------------------
nM = numel(models);
L = struct('eta',[], 'Pin',[], 'Po',[], 'Vo',[], 'sig',[], 'Io1',[], 'Io2',[]);
L = repmat(L, 1, nM);  F = L;
Rl_vec = Vnom^2 ./ (Prated*load_pct/100);

for m = 1:nM
    M = models(m);
    fprintf('\n===== %s =====\n', M.label);
    P = readParams(M.params);
    load_system(M.name);

    % an InitFcn that re-runs the params file would overwrite the swept values -> disable it during the runs
    oldInit = get_param(M.name, 'InitFcn');
    set_param(M.name, 'InitFcn', '');
    try
        % ---- load sweep ----
        in = Simulink.SimulationInput.empty;
        for k = 1:numel(Rl_vec)
            Tstop = max(Tmin, 5*Rl_vec(k)*Co_total);
            in(k) = makeInput(M.name, P, fs_fixed, Rl_vec(k), Tstop, MaxStep, RelTol, Tavg);
        end
        out = runSims(in, use_parsim);
        L(m) = collect(out);

        % ---- frequency sweep ----
        if do_freq_sweep
            in = Simulink.SimulationInput.empty;
            for k = 1:numel(fs_vec)
                in(k) = makeInput(M.name, P, fs_vec(k), Rl_vec(end), Tmin, MaxStep, RelTol, Tavg);
            end
            out = runSims(in, use_parsim);
            F(m) = collect(out);
        end
    catch err
        set_param(M.name, 'InitFcn', oldInit);
        rethrow(err);
    end
    set_param(M.name, 'InitFcn', oldInit);

    % sanity check: output power must follow Vo^2/Rload, otherwise the load block ignores 'Rload'
    Pexp = L(m).Vo.^2 ./ Rl_vec;
    if any(abs(L(m).Po - Pexp) ./ Pexp > 0.05)
        warning(['%s: output power does not follow Vo^2/Rload. The load resistor in this model is ' ...
                 'probably a fixed number - type Rload in its Resistance field (unit Ohm).'], M.label);
    end

    disp(table(load_pct.', Rl_vec.', L(m).Vo.', L(m).Po.', L(m).Pin.', (L(m).Pin-L(m).Po).', ...
               L(m).eta.', L(m).Io1.', L(m).Io2.', L(m).sig.', ...
        'VariableNames', {'Load_pct','Rload','Vo','Pout','Pin','Loss','Eff_pct','Io1','Io2','Sigma_pct'}));
    if do_freq_sweep
        disp(table(fs_vec.'/1e3, F(m).Vo.', F(m).Po.', F(m).Pin.', (F(m).Pin-F(m).Po).', F(m).eta.', F(m).sig.', ...
            'VariableNames', {'fs_kHz','Vo','Pout','Pin','Loss','Eff_pct','Sigma_pct'}));
    end
end

save('comparison_results.mat', 'models', 'load_pct', 'Rl_vec', 'fs_vec', 'L', 'F');

% ----------------------------- plots -----------------------------
mk = {'o-', 's-', 'd-', '^-'};

f1 = figure('Name','Efficiency vs load','Visible','on'); hold on; grid on;
for m = 1:nM, plot(load_pct, L(m).eta, mk{m}, 'LineWidth', 1.5); end
plot(paper_eff_load, paper_eff, 'k--x', 'LineWidth', 1.2);
xlabel('Load (% of 1 kW)'); ylabel('Efficiency (%)');
legend([{models.label}, {'Paper (experiment)'}], 'Location','southeast');
title(sprintf('Efficiency vs load at f_s = %.0f kHz', fs_fixed/1e3));
saveas(f1, 'cmp_eff_vs_load.png');

f2 = figure('Name','Current sharing vs load','Visible','on'); hold on; grid on;
for m = 1:nM, plot(load_pct, L(m).sig, mk{m}, 'LineWidth', 1.5); end
plot(paper_sig_load, paper_sig, 'k--x', 'LineWidth', 1.2);
xlabel('Load (% of 1 kW)'); ylabel('Current sharing error \sigma (%)');
legend([{models.label}, {'Paper (experiment)'}], 'Location','northeast');
title('Current sharing error vs load (5% C_r and L_m mismatch)');
saveas(f2, 'cmp_sigma_vs_load.png');

if do_freq_sweep
    f3 = figure('Name','Efficiency vs frequency','Visible','on');
    subplot(2,1,1); hold on; grid on;
    for m = 1:nM, plot(fs_vec/1e3, F(m).eta, mk{m}, 'LineWidth', 1.5); end
    ylabel('Efficiency (%)'); legend({models.label}, 'Location','best');
    title('Full load, open loop');
    subplot(2,1,2); hold on; grid on;
    for m = 1:nM, plot(fs_vec/1e3, F(m).Vo, mk{m}, 'LineWidth', 1.5); end
    xlabel('Switching frequency (kHz)'); ylabel('V_o (V)');
    saveas(f3, 'cmp_eff_vs_freq.png');
end
drawnow; fprintf('\nPlots and comparison_results.mat saved to %s\n', pwd);

% =============================== helpers ===============================
function P = readParams(scriptName)
    % read a params script into a struct without touching the base workspace
    f = which(scriptName);
    if isempty(f)
        error(['Cannot find "%s.m". Put it in the current folder (%s) and check the exact file name ' ...
               '(downloads are sometimes renamed, e.g. "%s (1).m").'], scriptName, pwd, scriptName);
    end
    P = evalParamsCode(fileread(f));
end

function P__ = evalParamsCode(code__)
    eval(code__);                       % defines Vin, fs, Cr1, ... in this function only
    clear code__
    v__ = who;
    P__ = struct();
    for i__ = 1:numel(v__), P__.(v__{i__}) = eval(v__{i__}); end
end

function in = makeInput(mdl, P, fs, Rload, Tstop, MaxStep, RelTol, Tavg)
    in = Simulink.SimulationInput(mdl);
    f = fieldnames(P);
    for i = 1:numel(f), in = in.setVariable(f{i}, P.(f{i})); end
    in = in.setVariable('fs', fs);
    in = in.setVariable('Rload', Rload);
    in = in.setModelParameter('StopTime', num2str(Tstop), 'MaxStep', MaxStep, 'RelTol', RelTol, ...
                              'SimscapeLogType', 'none');            % no Simscape logging (memory)
    Tk = round(Tavg*fs)/fs;                                          % whole number of switching periods
    in = in.setPostSimFcn(@(o) reduceOut(o, Tk));                    % keep only averages, drop waveforms
end

function out = runSims(in, use_parsim)
    if use_parsim
        out = parsim(in, 'ShowProgress', 'on', 'TransferBaseWorkspaceVariables', 'off');
    else
        out = sim(in, 'ShowProgress', 'on');
    end
end

function r = reduceOut(o, Tk)
    % runs right after each simulation: turns the logged waveforms into a few averages
    r = struct('Pin',NaN, 'Po',NaN, 'Vo',NaN, 'Io1',NaN, 'Io2',NaN);
    if ~isempty(o.ErrorMessage), return; end
    [t, vin] = ts(o, 'vin');
    m = t >= t(end) - Tk;  T = t(m);  dT = T(end) - T(1);
    iin = interpTS(o, 'iin', T);
    vo  = interpTS(o, 'vo',  T);
    io  = interpTS(o, 'io',  T);
    r.Pin = abs(trapz(T, vin(m).*iin)) / dT;
    r.Po  = trapz(T, vo.*io) / dT;
    r.Vo  = trapz(T, vo) / dT;
    if all(ismember({'io1','io2'}, o.who))
        r.Io1 = trapz(T, interpTS(o, 'io1', T)) / dT;
        r.Io2 = trapz(T, interpTS(o, 'io2', T)) / dT;
    end
end

function R = collect(out)
    n = numel(out);
    R = struct('eta',nan(1,n), 'Pin',nan(1,n), 'Po',nan(1,n), 'Vo',nan(1,n), ...
               'sig',nan(1,n), 'Io1',nan(1,n), 'Io2',nan(1,n));
    for k = 1:n
        if ~isempty(out(k).ErrorMessage)
            warning('Run %d failed: %s', k, out(k).ErrorMessage); continue;
        end
        R.Pin(k) = out(k).Pin;  R.Po(k) = out(k).Po;  R.Vo(k) = out(k).Vo;
        R.Io1(k) = out(k).Io1;  R.Io2(k) = out(k).Io2;
        R.eta(k) = 100*R.Po(k)/R.Pin(k);
        R.sig(k) = 100*abs(R.Io1(k) - R.Io2(k)) / (R.Io1(k) + R.Io2(k));
    end
    if any(R.Pin - R.Po < 0)
        warning('Negative loss in some runs: reduce MaxStep / check the iin sensor.');
    end
end

function [t, x] = ts(o, name)
    s = o.(name);
    [t, ia] = unique(s.Time);  x = s.Data(ia);
end

function y = interpTS(o, name, T)
    [t, x] = ts(o, name);
    y = interp1(t, x, T);
end
