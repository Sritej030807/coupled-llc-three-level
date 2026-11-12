function presentation_plots_waveforms(out, label, fs)
%PRESENTATION_PLOTS_WAVEFORMS  Presentation plots from ONE simulation run.
%   Run a model with the Run button, then in the Command Window:
%       presentation_plots_waveforms(out, 'Three-level 10% load')
%   It draws whichever of these it can, from the To Workspace signals the run logged:
%     W1  io1, io2 and their sum, last 3 periods  -> in-phase rectified currents, ripple adds
%     W2  one-period average of io1 and io2 vs time -> sharing settling / load-step response
%     W3  vcin1, vcin2 vs time (three-level only)  -> midpoint balancing speed
%     W4  vo during start-up                        -> overshoot without soft start
%     W5  icr1, icr2, last 3 periods                -> commutation spikes between tanks
%   Signals needed (To Workspace, Timeseries): io1, io2, vo, and optionally vcin1, vcin2, icr1, icr2.
%   PNGs are saved in 'presentation_plots', with the label in the file name.

if nargin < 2, label = ''; end
if nargin < 3, fs = 90e3; end
outdir = 'presentation_plots';  if ~exist(outdir,'dir'), mkdir(outdir); end
tag  = regexprep(lower(label), '[^a-z0-9]+', '_');
c1 = [0.00 0.45 0.74];  c2 = [0.85 0.33 0.10];  cg = [0.45 0.45 0.45];  cRef = [0.70 0.70 0.70];
set(groot, 'defaultAxesFontSize', 12, 'defaultLineLineWidth', 1.6, 'defaultFigureColor', 'w');
names = out.who;  has = @(s) any(strcmp(names, s));
made = 0;

%% W1: rectified channel currents and their sum, last 3 periods
if has('io1') && has('io2')
    [t, a] = ts(out, 'io1');  b = interp1(ts1(out,'io2'), ts2(out,'io2'), t);
    m = t >= t(end) - 3/fs;  tt = (t(m) - t(find(m,1)))*1e6;
    tot = a(m) + b(m);
    f = figure('Name','Rectified currents'); hold on; grid on; box on;
    plot(tt, a(m), 'Color', c1, 'DisplayName', 'Channel 1 (i_{o1})');
    plot(tt, b(m), 'Color', c2, 'DisplayName', 'Channel 2 (i_{o2})');
    plot(tt, tot,  'Color', cg, 'LineWidth', 2.4, 'DisplayName', 'Total into C_o');
    rip = (max(tot) - min(tot)) / mean(tot) * 100;
    xlabel('Time (\mus)'); ylabel('Current (A)');
    title({sprintf('Both rectifier currents peak together: total ripple %.0f%% of its average', rip), ...
           ['No interleaving, so the ripple adds  ' label]});
    legend('Location','northeastoutside');
    save_png(f, outdir, ['W1_rectified_currents_' tag]);  made = made + 1;

%% W2: one-period average of io1 and io2 over the whole run
    [tu, a1] = uniformAvg(out, 'io1', fs);
    a2 = movmean(interp1(ts1(out,'io2'), ts2(out,'io2'), tu), [199 0]);   % same grid as io1
    sig = 100*abs(a1 - a2)./max(a1 + a2, eps);
    f = figure('Name','Channel averages');
    subplot(2,1,1); hold on; grid on; box on;
    plot(tu*1e3, a1, 'Color', c1, 'DisplayName', 'I_{o1} (one-period average)');
    plot(tu*1e3, a2, 'Color', c2, 'DisplayName', 'I_{o2} (one-period average)');
    ylabel('Current (A)'); legend('Location','best');
    title({'How the two channels share current over time', label});
    subplot(2,1,2); grid on; box on;
    plot(tu*1e3, sig, 'Color', cg); ylim([0 min(20, max(sig(round(end/2):end))*3 + 0.5)]);
    xlabel('Time (ms)'); ylabel('\sigma (%)');
    title(sprintf('Sharing error at the end of the run: %.2f%%', sig(end)));
    save_png(f, outdir, ['W2_channel_averages_' tag]);  made = made + 1;
end

%% W3: midpoint capacitor voltages (three-level)
if has('vcin1') && has('vcin2')
    [t1, v1] = ts(out, 'vcin1');  [t2, v2] = ts(out, 'vcin2');
    f = figure('Name','Midpoint voltages'); hold on; grid on; box on;
    plot(t1*1e3, v1, 'Color', c1, 'DisplayName', 'V_{Cin1}');
    plot(t2*1e3, v2, 'Color', c2, 'DisplayName', 'V_{Cin2}');
    yline(mean([v1(end) v2(end)]), '--', 'Color', cRef, 'HandleVisibility','off');
    xlabel('Time (ms)'); ylabel('Voltage (V)');
    title({sprintf('Midpoint ends at %.1f V / %.1f V', v1(end), v2(end)), ...
           ['Three-level input capacitors  ' label]});
    legend('Location','best');
    save_png(f, outdir, ['W3_midpoint_voltages_' tag]);  made = made + 1;
end

%% W4: output voltage at start-up
if has('vo')
    [t, v] = ts(out, 'vo');  m = t <= min(t(end), 5e-3);
    f = figure('Name','Start-up'); hold on; grid on; box on;
    plot(t(m)*1e3, v(m), 'Color', cg, 'LineWidth', 2);
    yline(48, '--', '48 V nominal', 'Color', c1);
    yline(63, '--', '63 V capacitor rating', 'Color', c2);
    xlabel('Time (ms)'); ylabel('V_o (V)');
    title({sprintf('Hard start: V_o peaks at %.0f V (%.0f%% above 48 V)', max(v(m)), (max(v(m))/48 - 1)*100), ...
           ['No soft start  ' label]});
    save_png(f, outdir, ['W4_startup_' tag]);  made = made + 1;
end

%% W5: resonant-capacitor currents, last 3 periods
if has('icr1') && has('icr2')
    [t, a] = ts(out, 'icr1');  b = interp1(ts1(out,'icr2'), ts2(out,'icr2'), t);
    m = t >= t(end) - 3/fs;  tt = (t(m) - t(find(m,1)))*1e6;
    f = figure('Name','Tank currents'); hold on; grid on; box on;
    plot(tt, a(m), 'Color', c1, 'DisplayName', 'i_{Cr1}');
    plot(tt, b(m), 'Color', c2, 'DisplayName', 'i_{Cr2}');
    xlabel('Time (\mus)'); ylabel('Current (A)');
    title({'Tank currents: spikes at commutation show current jumping between tanks', label});
    legend('Location','best');
    save_png(f, outdir, ['W5_tank_currents_' tag]);  made = made + 1;
end

if made == 0
    warning('No known signals found in "out". Expected To Workspace names: io1, io2, vo, vcin1, vcin2, icr1, icr2.');
else
    fprintf('Saved %d figure(s) to %s\n', made, fullfile(pwd, outdir));
end
end

% ------------------------------- helpers -------------------------------
function [t, x] = ts(out, name)
    s = out.(name);  [t, ia] = unique(s.Time);  x = s.Data(ia);  x = x(:);  t = t(:);
end
function t = ts1(out, name), [t, ~] = ts(out, name); end
function x = ts2(out, name), [~, x] = ts(out, name); end

function [tu, avg] = uniformAvg(out, name, fs)
    % resample on a uniform grid (200 points per period) and average over one period
    [t, x] = ts(out, name);
    dt = 1/(200*fs);  tu = (t(1):dt:t(end)).';
    xu = interp1(t, x, tu);
    avg = movmean(xu, [199 0]);            % trailing one-period window
end

function save_png(f, outdir, name)
    file = fullfile(outdir, [name '.png']);
    try, exportgraphics(f, file, 'Resolution', 200); catch, saveas(f, file); end
end
