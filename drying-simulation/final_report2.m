function final_report2(RH, temp_C, solids_init, solvent_init)
% Simulates drying using improved mass transfer model
if nargin == 0
    RH = 0.10;
    temp_C = 42;
    solids_init = 252.4;
    solvent_init = 20.1;
end
% === Constants ===
target_LOD = 2;
T_K = temp_C + 273.15;
R = 8.314;
area =1.5;             % m² drying area
efficiency = 0.95;       % reduced for realism
MW_mix = 58.6e-3;        % kg/mol (IPA + DCM avg)

% Antoine constants tuned for IPA/DCM mix
A = 7.066; B = 1343.943; C = 219.377;
Psat_mmHg = 10^(A - B / (T_K + C));
Psat_Pa = Psat_mmHg * 133.322;
Psat_Pa = min(Psat_Pa, 101325);   % cap at 1 atm

% Air and flow properties
u = 0.6; rho = 1.15; mu = 1.9e-5; D = 9e-6; L = 0.01;
Re = (rho * u * L) / mu;
Sc = mu / (rho * D);
Sh = 0.664 * sqrt(Re) * Sc^(1/3);
k_c = (Sh * D) / L;       % m/s

% === Initial Conditions ===
solvent = solvent_init;
solids = solids_init;
LOD = 100 * solvent / (solvent + solids);
LOD_list = LOD;
time_list = 0;
minute = 0;
hit_time = NaN;

% === Drying Loop ===
while LOD > target_LOD && minute < 2000
    T_ref = 298.15;
T_boost = exp(0.035 * (T_K - T_ref));
deltaP = Psat_Pa * (1 - RH)^2.5 * T_boost;

             
    deltaC = deltaP / (R * T_K);           % mol/m³
    molar_flux = k_c * deltaC;             % mol/m²/s
    evap_rate = molar_flux * MW_mix;       % kg/m²/s
    evap_rate = evap_rate * efficiency;    % scaled

    evap_kgpm = evap_rate * area * 60;     % kg/min

    evap_needed = solvent - ((target_LOD/100) * (solvent + solids));
    evap_actual = min(evap_kgpm, evap_needed);
    solvent = solvent - evap_actual;

    minute = minute + 1;
    LOD = 100 * solvent / (solvent + solids);

    if isnan(hit_time) && LOD <= 2.02
        hit_time = minute;
    end

    LOD_list(end+1) = LOD;
    time_list(end+1) = minute;
end

% === Output ===
fprintf('[RH = %.0f%% | Temp = %.1f°C] → First time LOD ≤ 2.02%%: %.1f min | LOD = %.2f%%\n', ...
    RH*100, temp_C, hit_time, LOD);

% === Plot ===
figure;
plot(time_list, LOD_list, 'b-', 'LineWidth', 2);
yline(2, '--r', '2% Target');
xlabel('Time (min)');
ylabel('LOD (%)');
title(sprintf('Drying Simulation (%.0f°C, %.0f%% RH)', temp_C, RH*100));
grid on;
end
