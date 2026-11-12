function [g1, g2, g3, g4] = llc3l_gates(theta, phi_deg, fs, td)
% Gate generator for the three-level (stacked) coupled LLC.
% Paste this into a MATLAB Function block.
%
% Inputs
%   theta   : phase of the upper cell, 0..1 (Integrator of fs with "Wrap state" 0..1)
%   phi_deg : phase shift of the lower cell (deg), + = lower cell lags
%   fs      : switching frequency (Hz)  - needed to express dead time as a fraction
%   td      : dead time (s)
% Outputs (0/1, multiply by Vg before the Simulink-PS Converter)
%   g1, g2  : upper cell  (S1 high side, S2 low side)
%   g3, g4  : lower cell  (S3 high side, S4 low side)

d   = td*fs;                          % dead time as a fraction of the period
th1 = theta;
th2 = mod(theta - phi_deg/360, 1);    % lower cell lags by phi

g1 = double(th1 >= d       && th1 < 0.5);
g2 = double(th1 >= 0.5 + d && th1 < 1);
g3 = double(th2 >= d       && th2 < 0.5);
g4 = double(th2 >= 0.5 + d && th2 < 1);
end
