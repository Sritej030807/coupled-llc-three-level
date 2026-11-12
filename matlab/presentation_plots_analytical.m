%% presentation_plots_analytical.m
%  Presentation plots that need NO new simulation:
%    1. Gain vs frequency (flat gain, both converters)
%    2. Switch voltage vs bus voltage (2-level vs 3-level)
%    3. Per-switch RMS current and conduction loss (10% and 100% load)
%    4. Full-load loss breakdown (estimate vs simulation)
%    5. Three-level midpoint settling time vs load for several C_in
%    6-7. Annotated re-plots of the simulation results (sigma and efficiency vs load)
%  All figures are saved as PNG files in the folder 'presentation_plots'.

clc; close all;

% ---------------- parameters (paper Table I + loss values used in both models) ----------------
n   = 18/5;      Ls = 8.8e-6;   Cr = 178e-9;   Lm = 270e-6;
fs  = 90e3;      td = 300e-9;
Vo  = 46.3;                      % simulated open-loop output at 90 kHz (V)
Prated = 1000;
Vf  = 0.5;   Rd = 0.015;         % rectifier diode: forward voltage, on-resistance
Rds = 0.1;   Vbd = 0.9;          % MOSFET on-resistance, body-diode forward voltage
Vin2L = 340; Vin3L = 680;

outdir = 'presentation_plots';
if ~exist(outdir, 'dir'), mkdir(outdir); end
% ---- muted palette on a soft background ----
bg   = [0.97 0.97 0.96];          % figure and axes background (off-white)
c2L  = [0.55 0.55 0.55];          % two-level: mid grey
c3L  = [0.22 0.45 0.66];          % three-level: muted blue (the only accent)
cRef = [0.78 0.78 0.78];          % reference lines and paper data: light grey
cTxt = [0.25 0.25 0.25];          % text and axes
set(groot, 'defaultAxesFontSize', 12, 'defaultLineLineWidth', 1.6, ...
    'defaultFigureColor', bg, 'defaultAxesColor', bg, ...
    'defaultAxesXColor', cTxt, 'defaultAxesYColor', cTxt, 'defaultTextColor', cTxt, ...
    'defaultAxesGridColor', [0.6 0.6 0.6], 'defaultAxesGridAlpha', 0.18, ...
    'defaultLegendColor', bg, 'defaultLegendEdgeColor', [0.85 0.85 0.85], 'defaultLegendTextColor', cTxt, ...
    'defaultLineMarkerSize', 5);

%% 1. Gain vs normalised frequency (FHA) - same tank in both converters
Lr = 2*Ls;                                   % each tank sees 2*Ls (shared inductor)
fr = 1/(2*pi*sqrt(Lr*Cr));  Ln = Lm/Lr;  Zr = sqrt(Lr/Cr);
fn = linspace(0.6, 1.6, 600);  w = 2*pi*fn*fr;
loads = [10 50 100];  shades = [0.65 0.35 0.0];
f1 = newFig('Gain vs frequency'); hold on; grid on; box on;
for k = 1:numel(loads)
    Ro_ch = 2 * 48^2/(Prated*loads(k)/100);  % each channel carries half the load
    Rac   = 8*n^2/pi^2 * Ro_ch;
    Zp = 1 ./ (1./(1j*w*Lm) + 1/Rac);
    M  = abs(Zp ./ (Zp + 1j*w*Lr + 1./(1j*w*Cr)));
    plot(fn, M, 'Color', c3L*(1-shades(k)) + shades(k)*bg, ...
        'DisplayName', sprintf('%d%% load (Q = %.2f)', loads(k), Zr/Rac));
end
xline(70e3/fr, '--', '70 kHz', 'Color', cRef, 'HandleVisibility','off');
xline(110e3/fr, '--', '110 kHz', 'Color', cRef, 'HandleVisibility','off');
ylim([0.9 1.3]); xlabel('Normalised frequency f_s / f_r'); ylabel('Voltage gain M');
title({'Flat gain near resonance (L_m/L_r = 15.3), same in both converters', ...
       '70 \rightarrow 110 kHz moved V_o only from 48.4 V to 44.4 V in simulation'});
legend('Location','northeast');
savefig_png(f1, outdir, '1_gain_vs_frequency');

%% 2. Switch voltage vs bus voltage
Vbus = 200:10:900;
f2 = newFig('Switch voltage'); hold on; grid on; box on;
plot(Vbus, Vbus,   'Color', c2L, 'DisplayName', 'Two-level: switch blocks V_{in}');
plot(Vbus, Vbus/2, 'Color', c3L, 'DisplayName', 'Three-level: switch blocks V_{in}/2');
yline(650, '--', '650 V MOSFET rating', 'Color', cRef, 'HandleVisibility','off', 'LabelHorizontalAlignment','left');
plot(Vin2L, Vin2L, 'o', 'Color', c2L, 'MarkerFaceColor', c2L, 'HandleVisibility','off');
plot(Vin3L, Vin3L/2, 'o', 'Color', c3L, 'MarkerFaceColor', c3L, 'HandleVisibility','off');
text(Vin2L+15, Vin2L-25, 'Paper: 340 V bus', 'Color', c2L);
text(Vin3L+15, Vin3L/2-25, 'Proposed: 680 V bus', 'Color', c3L);
xlabel('DC bus voltage (V)'); ylabel('Voltage each switch blocks (V)');
title({'Each three-level switch sees half the bus voltage', ...
       'Two-level needs >650 V devices above a 650 V bus; three-level stays under 650 V up to 1300 V'});
legend('Location','northwest');
savefig_png(f2, outdir, '2_switch_voltage_vs_bus');

%% 3. Per-switch RMS current and conduction loss at 10% and 100% load
pct = [10 100];
[I2, P2, I3, P3] = deal(zeros(size(pct)));
for k = 1:numel(pct)
    E = lossEstimate(pct(k), Prated, Vo, n, Lm, fs, td, Vf, Rd, Rds, Vbd);
    I2(k) = E.Isw2L;  P2(k) = Rds*E.Isw2L^2;
    I3(k) = E.Isw3L;  P3(k) = Rds*E.Isw3L^2;
end
f3 = newFig('Per-switch stress', [100 100 1000 420]);
subplot(1,2,1);
b = bar([1 2], [I2; I3]', 'grouped');
b(1).FaceColor = c2L; b(2).FaceColor = c3L; set(b, 'EdgeColor', 'none'); grid on;
xticks([1 2]); xticklabels({'10% load','100% load'});
ylabel('RMS current per switch (A)'); legend('Two-level','Three-level','Location','northwest');
title('Current per switch: three-level carries one tank, two-level both');
addBarLabels(b, '%.2f A');
subplot(1,2,2);
b = bar([1 2], [P2; P3]', 'grouped');
b(1).FaceColor = c2L; b(2).FaceColor = c3L; set(b, 'EdgeColor', 'none'); grid on;
xticks([1 2]); xticklabels({'10% load','100% load'});
ylabel('Conduction loss per switch (W)'); legend('Two-level','Three-level','Location','northwest');
title('Loss per switch is 4\times lower (current squared)');
addBarLabels(b, '%.2f W');
sgtitle(sprintf('Per-switch stress, R_{DS(on)} = %.1f \\Omega (hand calculation)', Rds));
savefig_png(f3, outdir, '3_per_switch_current_and_loss');

%% 4. Full-load loss breakdown (estimate) vs simulated total
E = lossEstimate(100, Prated, Vo, n, Lm, fs, td, Vf, Rd, Rds, Vbd);
parts = [E.Pdiode, E.Psw2L, E.Pbd;  E.Pdiode, E.Psw3L, E.Pbd];
f4 = newFig('Loss breakdown');
b = bar([1 2], parts, 'stacked'); set(b, 'EdgeColor', 'none'); grid on; hold on;
xticks([1 2]); xticklabels({'Two-level','Three-level'});
b(1).FaceColor = [0.84 0.84 0.82]; b(2).FaceColor = c3L; b(3).FaceColor = [0.66 0.66 0.64];
ylabel('Loss at full load (W)');
simTotals = simulatedFullLoadLoss();             % from comparison_results.mat if available
if ~isempty(simTotals)
    plot([1 2], simTotals, 'd', 'Color', cTxt, 'MarkerFaceColor', cTxt, 'MarkerSize', 7);
    legend('Rectifier diodes','Switch conduction','Body diodes (dead time)','Simulated total','Location','northeast');
else
    legend('Rectifier diodes','Switch conduction','Body diodes (dead time)','Location','northeast');
end
tot = sum(parts, 2);
text(1:2, tot' + 0.6, compose('%.1f W', tot'), 'HorizontalAlignment','center');
title({'Only the switch-conduction share differs between the converters', ...
       sprintf('Two-level %.1f W vs three-level %.1f W switch conduction', E.Psw2L, E.Psw3L)});
ylim([0 max(tot)*1.25]);
savefig_png(f4, outdir, '4_full_load_loss_breakdown');

%% 5. Three-level midpoint settling time vs load
%  Simplified model: both input capacitors carry the same source current, and each cell's
%  current rises with its voltage. An imbalance then decays with tau = C_in * Vin^2 / (2 P).
Cin_list = [2 5 10 20]*1e-6;  Pload = (10:5:100)/100 * Prated;
f5 = newFig('Midpoint settling'); hold on; grid on; box on;
for k = 1:numel(Cin_list)
    tau = Cin_list(k) * Vin3L^2 ./ (2*Pload);
    lw = 1.4; col = [1 1 1]*(0.82 - 0.08*k);
    if Cin_list(k) == 2e-6, lw = 2.4; col = c3L; end
    plot(Pload/Prated*100, 4*tau*1e3, 'LineWidth', lw, 'Color', col, ...
        'DisplayName', sprintf('C_{in} = %g \\muF', Cin_list(k)*1e6));
end
set(gca, 'YScale', 'log');
xlabel('Load (% of 1 kW)'); ylabel('Midpoint settling time, 4\tau (ms)');
title({'How long the midpoint needs to rebalance, at each load', ...
       'Each point = settling time after an imbalance (4\tau, \tau \approx C_{in} V_{in}^2 / 2P); 2 \muF used in the model'});
legend('Location','northeast');
savefig_png(f5, outdir, '5_midpoint_settling_vs_load');

%% 5b. Midpoint settling in time: a 10 V imbalance dying out at full load and at 10% load
%  Same simplified model: the imbalance decays as exp(-t/tau), tau = C_in*Vin^2/(2P).
dV0 = 10;  tt = linspace(0, 250e-3, 2000);
cases = [100 10];  Cin_a = 20e-6;  Cin_b = 2e-6;
f5b = newFig('Midpoint settling in time', [100 100 1000 600]);
for k = 1:numel(cases)
    Pk = Prated*cases(k)/100;
    tauA = Cin_a*Vin3L^2/(2*Pk);  tauB = Cin_b*Vin3L^2/(2*Pk);
    subplot(2,1,k); hold on; grid on; box on;
    plot(tt*1e3, Vin3L/2 + dV0*exp(-tt/tauA), 'Color', c2L, 'DisplayName', 'V_{Cin1}, 20 \muF');
    plot(tt*1e3, Vin3L/2 - dV0*exp(-tt/tauA), 'Color', c2L, 'LineStyle', '-.', 'DisplayName', 'V_{Cin2}, 20 \muF');
    plot(tt*1e3, Vin3L/2 + dV0*exp(-tt/tauB), 'Color', c3L, 'DisplayName', 'V_{Cin1}, 2 \muF');
    plot(tt*1e3, Vin3L/2 - dV0*exp(-tt/tauB), 'Color', c3L, 'LineStyle', '-.', 'DisplayName', 'V_{Cin2}, 2 \muF');
    xline(4*tauA*1e3, ':', sprintf('20 \\muF settled: %.0f ms', 4*tauA*1e3), 'Color', c2L, ...
          'HandleVisibility','off', 'LabelVerticalAlignment','bottom');
    if 4*tauB*1e3 > 5
        xline(4*tauB*1e3, ':', sprintf('2 \\muF: %.0f ms', 4*tauB*1e3), 'Color', c3L, ...
              'HandleVisibility','off', 'LabelVerticalAlignment','top');
    end
    ylim([Vin3L/2 - dV0*1.3, Vin3L/2 + dV0*1.3]);  ylabel('Capacitor voltage (V)');
    title(sprintf('%d%% load (%d W)', cases(k), round(Pk)));
    if k == 1, legend('Location','eastoutside'); end
end
xlabel('Time after the disturbance (ms)');
sgtitle({'Midpoint pulled 10 V off balance (350 / 330 V): how fast it returns to 340 / 340 V', ...
         'Same converter, same capacitors: 10\times less load takes 10\times longer'});
savefig_png(f5b, outdir, '5b_midpoint_settling_in_time');

%% 6-7. Annotated re-plots of the simulation results
[load_pct, sig2, sig3, eta2, eta3] = simResults();
paper_sig_load = [20 50 75 100];  paper_sig = [4.94 3.28 3.59 3.80];
paper_eta_load = [10 30 50 80 100]; paper_eta = [88.2 95.1 96.3 97.1 96.4];

f6 = newFig('Sharing error vs load'); hold on; grid on; box on;
plot(paper_sig_load, paper_sig, '--o', 'Color', cRef, 'DisplayName', 'Paper hardware (measured)');
plot(load_pct, sig2, '-o', 'Color', c2L, 'MarkerFaceColor', c2L, 'DisplayName', 'Two-level (simulated)');
plot(load_pct, sig3, '-o', 'Color', c3L, 'MarkerFaceColor', c3L, 'LineWidth', 2.2, 'DisplayName', 'Three-level (simulated)');
text(load_pct(end)+1, sig2(end), sprintf('%.2f%%', sig2(end)), 'Color', c2L);
text(load_pct(end)+1, sig3(end), sprintf('%.2f%%', sig3(end)), 'Color', c3L);
xlim([5 110]); ylim([0 5.5]);
xlabel('Load (% of 1 kW)'); ylabel('Current-sharing error \sigma (%)');
title({sprintf('Three-level sharing error stays below %.1f%% at every load', ceil(max(sig3)*10)/10), ...
       'Same 5% C_r and L_m mismatch, no control loop'});
legend('Location','northeast');
savefig_png(f6, outdir, '6_sigma_vs_load');

f7 = newFig('Efficiency vs load'); hold on; grid on; box on;
plot(load_pct, eta2, '-o', 'Color', c2L, 'MarkerFaceColor', c2L, 'DisplayName', 'Two-level (simulated)');
plot(load_pct, eta3, '-o', 'Color', c3L, 'MarkerFaceColor', c3L, 'LineWidth', 2.2, 'DisplayName', 'Three-level (simulated)');
plot(paper_eta_load, paper_eta, '--o', 'Color', cRef, 'DisplayName', 'Paper hardware (measured)');
xlabel('Load (% of 1 kW)'); ylabel('Efficiency (%)'); xlim([5 105]);
title({'Three-level is equal or more efficient at most loads', ...
       'Simulation omits core, switching and gate-drive loss, so both sit above the paper''s hardware'});
legend('Location','southeast');
savefig_png(f7, outdir, '7_efficiency_vs_load');

fprintf('Saved %d figures to %s\n', 8, fullfile(pwd, outdir));

%% ======================= helpers =======================
function E = lossEstimate(pct, Prated, Vo, n, Lm, fs, td, Vf, Rd, Rds, Vbd)
    % First-harmonic loss estimate at a given load (open loop, 90 kHz)
    Ro      = 48^2/(Prated*pct/100);
    Io_ch   = Vo/Ro/2;                              % average output current per channel
    Isec_ch = Io_ch*pi/(2*sqrt(2));                 % rms of full-wave rectified sine per channel
    Id_avg  = Io_ch/2;  Id_rms = Isec_ch/sqrt(2);   % per diode
    E.Pdiode = 4*(Vf*Id_avg + Rd*Id_rms^2);
    Im_pk   = n*Vo/(4*Lm*fs);                       % peak magnetizing current per tank
    Iload_p = pi*Io_ch/(2*sqrt(2)*n);               % rms load component referred to primary
    Ir_rms  = sqrt(Iload_p^2 + (Im_pk/sqrt(3))^2);  % rms tank current
    E.Isw2L = 2*Ir_rms/sqrt(2);                     % two-level switch carries i1 + i2 for half a period
    E.Isw3L = Ir_rms/sqrt(2);                       % three-level switch carries one tank
    E.Psw2L = 2*Rds*E.Isw2L^2;
    E.Psw3L = 4*Rds*E.Isw3L^2;
    E.Pbd   = Vbd * 2*Im_pk * 2*td*fs;              % body diodes during dead time (same total in both)
end

function tot = simulatedFullLoadLoss()
    tot = [];
    if exist('comparison_results.mat', 'file')
        S = load('comparison_results.mat');
        if isfield(S, 'L') && numel(S.L) >= 2
            tot = [S.L(1).Pin(end) - S.L(1).Po(end), S.L(2).Pin(end) - S.L(2).Po(end)];
        end
    end
end

function [load_pct, sig2, sig3, eta2, eta3] = simResults()
    % from comparison_results.mat if present, otherwise the values recorded on 9 Nov 2026
    if exist('comparison_results.mat', 'file')
        S = load('comparison_results.mat');
        load_pct = S.load_pct;
        sig2 = S.L(1).sig;  sig3 = S.L(2).sig;  eta2 = S.L(1).eta;  eta3 = S.L(2).eta;
    else
        load_pct = [10 20 30 50 75 100];
        sig2 = [0.63 1.79 2.11 2.31 2.38 2.40];   sig3 = [0.30 0.15 0.09 0.07 0.06 0.06];
        eta2 = [98.1 98.7 98.8 98.55 98.5 98.13]; eta3 = [99.0 98.8 98.7 98.6 98.5 98.35];
    end
end

function addBarLabels(b, fmt)
    for k = 1:numel(b)
        text(b(k).XEndPoints, b(k).YEndPoints, compose(fmt, b(k).YData), ...
            'HorizontalAlignment','center', 'VerticalAlignment','bottom', 'FontSize', 10);
    end
end

function f = newFig(name, pos)
    % new figure with the soft light style, whatever MATLAB's own theme is
    if nargin < 2, f = figure('Name', name); else, f = figure('Name', name, 'Position', pos); end
    try, theme(f, 'light'); catch, end          % R2025a+: keep the light look in dark mode
    f.Color = get(groot, 'defaultFigureColor');
end

function savefig_png(f, outdir, name)
    file = fullfile(outdir, [name '.png']);
    try
        exportgraphics(f, file, 'Resolution', 200, 'BackgroundColor', 'current');
    catch
        saveas(f, file);
    end
end
