% llc3l_params.m - parameters for the THREE-LEVEL (stacked) coupled LLC model
% Keep in the same folder as the .slx model.
% Model Properties -> Callbacks -> PreLoadFcn:  llc3l_params
%
% Design choice: Vin is doubled to 680 V. Each switch still blocks 340 V
% (same as the paper), each tank is still driven by +/-170 V, so the tank,
% transformer and rectifier values are UNCHANGED and the results compare
% directly with the 2-switch paper model.
% (To compare at the paper's 340 V instead: Vin = 340, transformer 9:5:5 (n = 1.8).)

% ---- source and input capacitors ----
Vin   = 680;            % total DC input (V)
Cin1  = 2e-6;           % upper input capacitor (Vin+ to N); 2 uF so the midpoint settles fast at light load
Cin2  = 2e-6;           % lower input capacitor (N to Vin-)
Rbal  = 100e3;          % static balancing resistor across each Cin (optional, ~1.2 W each)
VCin0 = Vin/2;          % initial voltage of each Cin

% ---- switching ----
fs    = 90e3;           % switching frequency (Hz)
td    = 300e-9;         % dead time (s)
phi   = 0;              % phase shift of lower cell vs upper cell (deg), + = lower lags
Vg    = 10;             % gate amplitude (above MOSFET threshold)
Ts_sim = 5e-8;          % sample time for sample-based Pulse Generators (fixed-step runs)

% ---- resonant tank (same as paper Table I) ----
Ls  = 8.8e-6;                       % shared inductor, X -> N
Cr1 = 178e-9;   Cr2 = 1.05*Cr1;     % 5% mismatch
Lm1 = 270e-6;   Lm2 = 1.05*Lm1;     % 5% mismatch
n   = 18/5;                         % 18:5:5 centre-tapped

% ---- output ----
Co1 = 100e-6;   Co2 = 100e-6;
Rload = 48^2/1000;      % 2.304 ohm (full load)

% ---- initial voltages (with Cr "+" pin on the switch-node side) ----
VCr1_0 = +Vin/4;        % A sits at 3Vin/4 avg, X at Vin/2  -> +170 V
VCr2_0 = -Vin/4;        % C sits at Vin/4 avg,  X at Vin/2  -> -170 V
VCo_0  = 46;

% ---- current-sharing loop (stage 4) ----
Ksh_p  = 0.5;           % deg per A   (starting point - tune)
Ksh_i  = 300;           % deg per A.s (starting point - tune)
phi_max = 15;           % limiter (deg)
tau_io = 2e-4;          % low-pass for measured output currents (s)
