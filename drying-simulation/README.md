# MATLAB Drying Simulation

This MATLAB script simulates drying kinetics using an improved mass transfer model.  
It calculates the loss on drying (LOD) over time until a target of 2% is reached, and plots the drying curve.

## How to Run
Open MATLAB and run:

```matlab
final_report2(); % Default run
final_report2(0.15, 45, 250, 22); % Custom run: RH=15%, Temp=45°C, Solids=250g, Solvent=22g
