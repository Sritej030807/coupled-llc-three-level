%% Efficiency sweeps for the coupled half-bridge LLC converter
%  1) Efficiency vs load      (fixed switching frequency)
%  2) Efficiency vs frequency (fixed load)
%
%  Before running, the model must use these workspace variables:
%     Pulse Generator S1 : Period = 1/fs, Pulse width = 50 - td*fs*100, Phase delay = 0
%     Pulse Generator S2 : Period = 1/fs, Pulse width = 50 - td*fs*100, Phase delay = 1/(2*fs)
%     Load resistor Ro   : Resistance = Rload
%  and these "To Workspace" blocks (Save format = Timeseries):
%     vin  - DC source voltage        iin - DC source current (sensor in series with source)
%     vo   - output voltage           io  - load current (sensor in series with Ro)

clc;
mdl = 'LLC_CONVERT';            % <-- change to your model's file name (without .slx)
if exist('llc_params', 'file'), llc_params; end   % component values (Ls, Cr1, Cr2, Lm1, Lm2, ...)
load_system(mdl);

% ---------------- fixed parameters ----------------
td    = 300e-9;                 % dead time
Prated = 1000;  Vnom = 48;
Co_total = 200e-6;              % C_o1 + C_o2 (used only to choose stop time)
Tavg  = 2e-3;                   % averaging window at the end of each run
MaxStep = '2e-8';               % small solver step -> accurate input power (pulsating source current)
RelTol  = '1e-4';

%% ================= 1) EFFICIENCY vs LOAD =================
fs_fixed  = 90e3;                               % resonant frequency
load_pct  = [10 20 30 50 80 100];               % % of rated power
Rload_vec = Vnom^2 ./ (Prated*load_pct/100);    % 23.04 ... 2.304 ohm

in = Simulink.SimulationInput.empty;
for k = 1:numel(Rload_vec)
    Tstop = max(10e-3, 5*Rload_vec(k)*Co_total);         % start-up ringing lasts ~4 ms; light loads settle slower
    in(k) = Simulink.SimulationInput(mdl);
    in(k) = in(k).setVariable('fs',    fs_fixed);
    in(k) = in(k).setVariable('td',    td);
    in(k) = in(k).setVariable('Rload', Rload_vec(k));
    in(k) = in(k).setModelParameter('StopTime', num2str(Tstop), 'MaxStep', MaxStep, 'RelTol', RelTol);
end
outL = sim(in, 'ShowProgress', 'on');           % use parsim(in) if you have Parallel Computing Toolbox

[etaL, PinL, PoL, VoL] = deal(zeros(size(Rload_vec)));
for k = 1:numel(outL)
    Tk = round(Tavg*fs_fixed)/fs_fixed;              % whole number of switching periods
    [etaL(k), PinL(k), PoL(k), VoL(k)] = getEfficiency(outL(k), Tk);
end

%% ================= 2) EFFICIENCY vs FREQUENCY =================
Rload_fixed = Vnom^2/Prated;                    % full load, 2.304 ohm
fs_vec = (70:5:110)*1e3;

in = Simulink.SimulationInput.empty;
for k = 1:numel(fs_vec)
    in(k) = Simulink.SimulationInput(mdl);
    in(k) = in(k).setVariable('fs',    fs_vec(k));
    in(k) = in(k).setVariable('td',    td);
    in(k) = in(k).setVariable('Rload', Rload_fixed);
    in(k) = in(k).setModelParameter('StopTime', '10e-3', 'MaxStep', MaxStep, 'RelTol', RelTol);
end
outF = sim(in, 'ShowProgress', 'on');

[etaF, PinF, PoF, VoF] = deal(zeros(size(fs_vec)));
for k = 1:numel(outF)
    Tk = round(Tavg*fs_vec(k))/fs_vec(k);            % whole number of switching periods
    [etaF(k), PinF(k), PoF(k), VoF(k)] = getEfficiency(outF(k), Tk);
end

%% ================= RESULTS =================
disp(table(load_pct.', Rload_vec.', VoL.', PoL.', PinL.', (PinL-PoL).', etaL.', ...
    'VariableNames', {'Load_pct','Rload_ohm','Vo_V','Pout_W','Pin_W','Loss_W','Eff_pct'}));
disp(table(fs_vec.'/1e3, VoF.', PoF.', PinF.', (PinF-PoF).', etaF.', ...
    'VariableNames', {'fs_kHz','Vo_V','Pout_W','Pin_W','Loss_W','Eff_pct'}));
if any([PinL-PoL, PinF-PoF] < 0)
    warning(['Negative loss in at least one run: input power is not being measured accurately. ' ...
             'Reduce the solver step (MaxStep / local solver sample time) and check the iin sensor placement.']);
end

% paper's measured efficiency (Fig. 16) for comparison
paper_pct = [10 30 50 80 100];
paper_eta = [88.2 95.1 96.3 97.1 96.4];

f1 = figure('Name','Efficiency vs load', 'Visible','on');
plot(load_pct, etaL, 'o-', 'LineWidth', 1.5); hold on;
plot(paper_pct, paper_eta, 's--', 'LineWidth', 1.2);
grid on; xlabel('Load (% of 1 kW)'); ylabel('Efficiency (%)');
legend('Simulation', 'Paper (experiment)', 'Location', 'southeast');
title(sprintf('Efficiency vs load at f_s = %.0f kHz', fs_fixed/1e3));
saveas(f1, 'eff_vs_load.png');

f2 = figure('Name','Efficiency vs frequency', 'Visible','on');
yyaxis left;  plot(fs_vec/1e3, etaF, 'o-', 'LineWidth', 1.5); ylabel('Efficiency (%)');
yyaxis right; plot(fs_vec/1e3, VoF, 's--', 'LineWidth', 1.2); ylabel('V_o (V)');
grid on; xlabel('Switching frequency (kHz)');
title('Efficiency and output voltage vs frequency (full load)');
saveas(f2, 'eff_vs_freq.png');

figure(f1); figure(f2); drawnow;                 % bring both windows to the front
fprintf('Plots saved to %s\n', pwd);

%% ================= helper =================
function [eta, Pin, Po, Vo] = getEfficiency(out, Tavg)
    % time-weighted averages over the last Tavg seconds (works with variable step)
    t   = out.vin.Time;
    vin = out.vin.Data;  iin = interp1(out.iin.Time, out.iin.Data, t);
    vo  = interp1(out.vo.Time, out.vo.Data, t);
    io  = interp1(out.io.Time, out.io.Data, t);
    m   = t >= t(end) - Tavg;
    T   = t(m);
    Pin = trapz(T, vin(m).*iin(m)) / (T(end)-T(1));
    Po  = trapz(T, vo(m).*io(m))   / (T(end)-T(1));
    Vo  = trapz(T, vo(m))          / (T(end)-T(1));
    eta = 100*Po/abs(Pin);         % abs() in case the source current sensor points the other way
end
