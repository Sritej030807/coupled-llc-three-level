Simulink/Simscape models (MATLAB R2023a or newer, Simscape Electrical):

- LLC_CONVERT.slx  - two-level coupled half-bridge LLC (the paper, 340 V input)
- LLC_DESIGNED.slx - three-level stacked coupled LLC (680 V input)

Load the parameters before opening a model by hand: run llc_params (two-level) or llc3l_params (three-level) from ../matlab.
The sweep scripts in ../matlab load the right parameter file themselves.
