% llc_params.m - parameters for the coupled half-bridge LLC model
% Keep this file in the same folder as the .slx model.
% Model Properties -> Callbacks -> PreLoadFcn:  llc_params

Vin   = 340;          % input voltage (V)
fs    = 90e3;         % switching frequency (Hz)
td    = 300e-9;       % dead time (s)
Rload = 48^2/1000;    % full-load resistance, 2.304 ohm

Ls  = 8.8e-6;                     % shared resonant inductor
Cr1 = 178e-9;   Cr2 = 1.05*Cr1;   % resonant capacitors, 5% mismatch
Lm1 = 270e-6;   Lm2 = 1.05*Lm1;   % magnetizing inductances, 5% mismatch
