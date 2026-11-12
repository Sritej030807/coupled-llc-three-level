%% gain_vs_frequency.m
%  Voltage gain vs switching frequency for the coupled LLC tank (FHA).
%  The same tank is used in the two-level and three-level converters, and each
%  tank is driven by a +/-170 V square wave in both, so this curve applies to both.
%
%  Figure 1: full range, several loads. Shows the gain peak, the capacitive
%            (no-ZVS) region and the flat, load-independent point at fr = 90 kHz.
%  Figure 2: zoom around 90 kHz with the output voltage on the right axis.
%            Optional: add your simulated Vo points (fsim, Vosim) to overlay them.
%
%  Saves PNGs into the folder 'presentation_plots'.

clc; close all;

% ---------------- tank and load parameters (paper Table I) ----------------
n   = 18/5;          % transformer turns ratio (primary : each secondary half)
Ls  = 8.8e-6;        % shared inductor (H)
Cr  = 178e-9;        % resonant capacitor (F)
Lm  = 270e-6;        % magnetizing inductance (H)
Vdrive = 340/2;      % tank drive amplitude: +/-170 V in both converters
Vf  = 0.5;           % rectifier diode forward drop (V)
Vo_rated = 48;  P_rated = 1000;
loads = [10 25 50 75 100];          % percent of 1 kW

% ---------------- optional: your simulated output voltage vs frequency ----------------
% Fill these from your Simulink frequency sweep to overlay them on Figure 2.
% Leave them empty to plot the analytical curves only.
fsim  = [];          % e.g. [70 80 90 100 110]*1e3
Vosim = [];          % e.g. [48.4  ...  46.3  ...  44.4]
simLoad = 100;       % load (%) at which your sweep was run

% ---------------- derived quantities ----------------
Lr = 2*Ls;                                   % each tank sees 2*Ls (shared inductor)
fr = 1/(2*pi*sqrt(Lr*Cr));                   % series resonant frequency (~90 kHz)
fm = 1/(2*pi*sqrt((Lr+Lm)*Cr));              % lower resonance with Lm included
Ln = Lm/Lr;  Zr = sqrt(Lr/Cr);
fprintf('fr = %.1f kHz,  fm = %.1f kHz,  Ln = %.1f,  Zr = %.2f ohm\n', fr/1e3, fm/1e3, Ln, Zr);

f = linspace(15e3, 200e3, 4000);  w = 2*pi*f;

% ---------------- style (same muted palette as the other presentation plots) ----------------
outdir = 'presentation_plots';
if ~exist(outdir, 'dir'), mkdir(outdir); end
bg   = [0.97 0.97 0.96];  cTxt = [0.25 0.25 0.25];  cRef = [0.70 0.70 0.70];
cAcc = [0.22 0.45 0.66];  cWarn = [0.80 0.45 0.35];
set(groot, 'defaultAxesFontSize', 12, 'defaultLineLineWidth', 1.6, ...
    'defaultFigureColor', bg, 'defaultAxesColor', bg, ...
    'defaultAxesXColor', cTxt, 'defaultAxesYColor', cTxt, 'defaultTextColor', cTxt, ...
    'defaultAxesGridColor', [0.6 0.6 0.6], 'defaultAxesGridAlpha', 0.18, ...
    'defaultLegendColor', bg, 'defaultLegendEdgeColor', [0.85 0.85 0.85], 'defaultLegendTextColor', cTxt);
shade = @(k) cAcc*(0.35 + 0.65*k/numel(loads)) + bg*(0.65 - 0.65*k/numel(loads));  % light -> dark

% ---------------- FHA gain for every load ----------------
M = zeros(numel(loads), numel(f));  fzvs = zeros(1, numel(loads));  Q = zeros(1, numel(loads));
for k = 1:numel(loads)
    [M(k,:), Zin] = fhaGain(w, loads(k), Lr, Cr, Lm, n, Vo_rated, P_rated);
    Q(k) = Zr / rac(loads(k), n, Vo_rated, P_rated);
    idx = find(angle(Zin) > 0, 1);           % first frequency where the input looks inductive
    fzvs(k) = f(idx);                        % below this: capacitive, ZVS lost
    [Mpk, ipk] = max(M(k,:));
    fprintf('%3d%% load: Q = %.3f, peak gain %.2f at %.1f kHz, ZVS boundary %.1f kHz, M(90 kHz) = %.3f\n', ...
        loads(k), Q(k), Mpk, f(ipk)/1e3, fzvs(k)/1e3, interp1(f, M(k,:), 90e3));
end

%% Figure 1: full range
f1 = figure('Name','Gain vs frequency','Color',bg,'Visible','on','Position',[100 100 900 520]);
hold on; grid on; box on;
patch([f(1) max(fzvs) max(fzvs) f(1)]/1e3, [0 0 3 3], cWarn, 'FaceAlpha', 0.08, 'EdgeColor', 'none', ...
    'HandleVisibility', 'off');
text(f(1)/1e3 + 1, 2.85, {'Capacitive region:', 'ZVS lost'}, 'Color', cWarn, 'VerticalAlignment', 'top');
for k = 1:numel(loads)
    plot(f/1e3, M(k,:), 'Color', shade(k), 'DisplayName', sprintf('%d%% load (Q = %.2f)', loads(k), Q(k)));
end
xline(fr/1e3, '--', sprintf('f_r = %.0f kHz (switching frequency)', fr/1e3), 'Color', cTxt, ...
    'HandleVisibility', 'off', 'LabelVerticalAlignment', 'bottom', 'LabelOrientation', 'aligned');
yline(1, ':', 'Color', cRef, 'HandleVisibility', 'off');
plot(fr/1e3, 1, 'o', 'Color', cTxt, 'MarkerFaceColor', cTxt, 'HandleVisibility', 'off');
xlim([f(1) f(end)]/1e3); ylim([0 3]);
xlabel('Switching frequency (kHz)'); ylabel('Voltage gain M = n V_o / (V_{in}/2)');
title({'All load curves pass through M = 1 at f_r = 90 kHz', ...
       sprintf('L_n = L_m / 2L_s = %.1f; peak gain near %.0f kHz at light load', Ln, fm/1e3)});
legend('Location', 'northeast');
saveas(f1, fullfile(outdir, '1b_gain_vs_frequency_full.png'));

%% Figure 2: zoom around 90 kHz, with output voltage on the right axis
fz = (f >= 60e3) & (f <= 130e3);
f2 = figure('Name','Gain near resonance','Color',bg,'Visible','on','Position',[120 120 900 520]);
hold on; grid on; box on;
for k = 1:numel(loads)
    plot(f(fz)/1e3, M(k,fz), 'Color', shade(k), 'DisplayName', sprintf('%d%% load', loads(k)));
end
xline(fr/1e3, '--', 'f_r = 90 kHz', 'Color', cTxt, 'HandleVisibility', 'off');
yline(1, ':', 'Color', cRef, 'HandleVisibility', 'off');
xlabel('Switching frequency (kHz)'); ylabel('Voltage gain M');
yl = [0.94 1.10];  ylim(yl);

% right axis: output voltage implied by the gain, Vo = M*Vdrive/n - Vf
yyaxis right; hold on; ax = gca; ax.YColor = cTxt;
ylim(yl*Vdrive/n - Vf); ylabel('Output voltage V_o (V)');
yline(Vo_rated, '-', '48 V target', 'Color', cWarn, 'HandleVisibility', 'off', 'LabelHorizontalAlignment', 'left');
if ~isempty(fsim)
    plot(fsim/1e3, Vosim, 'o', 'Color', cWarn, 'MarkerFaceColor', cWarn, ...
        'DisplayName', sprintf('Simulated V_o (%d%% load)', simLoad));
end
yyaxis left;
title({'Near f_r the gain hardly depends on load, so V_o is set by the turns ratio', ...
       sprintf('At f_r: V_o \\approx (V_{in}/2)/n - V_f = %.0f/%.1f - %.1f = %.1f V', Vdrive, n, Vf, Vdrive/n - Vf)});
legend('Location', 'northeast');
saveas(f2, fullfile(outdir, '1c_gain_vs_frequency_zoom.png'));

fprintf('Saved 1b_gain_vs_frequency_full.png and 1c_gain_vs_frequency_zoom.png in folder "%s"\n', outdir);

%% ---------------- local functions ----------------
function R = rac(loadPct, n, Vo, P)
    % FHA equivalent AC resistance seen by ONE tank (each tank carries half the load)
    Ro_ch = 2 * Vo^2 / (P*loadPct/100);
    R = 8*n^2/pi^2 * Ro_ch;
end

function [M, Zin] = fhaGain(w, loadPct, Lr, Cr, Lm, n, Vo, P)
    Rac = rac(loadPct, n, Vo, P);
    Zp  = 1 ./ (1./(1j*w*Lm) + 1/Rac);           % Lm in parallel with reflected load
    Zin = 1j*w*Lr + 1./(1j*w*Cr) + Zp;           % tank input impedance
    M   = abs(Zp ./ Zin);
end
