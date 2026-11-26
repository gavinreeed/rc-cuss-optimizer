%% RC turbine speed optimizer
% Time-step simulation of every engine, single or twin, from the launcher
% until speed levels off or the dash fuel reaches the reserve.
% Same model as the web optimizer. Runs in base MATLAB (no toolboxes).

clear; clc; close all;

%% ---------------- Inputs: edit these ----------------
in.airframe_kg  = 17;     % airframe mass, no engines or fuel (kg)
in.sys_per_eng  = 0.45;   % ECU, pump, battery, mount per engine (kg)

in.S_wing       = 0.30;   % wing area (m^2)
in.AR           = 4;      % wing aspect ratio
in.e_oswald     = 0.8;    % Oswald efficiency
in.Cd_wing      = 0.008;  % wing skin-friction drag coefficient (on wing area)
in.CL_max       = 1.3;    % max lift coefficient (launch check only)

in.Cd_body      = 0.2;    % body drag coefficient (on frontal area)
in.side_factor  = 2.3;    % twin side by side: frontal area x one engine
in.pod_factor   = 2.2;    % twin pods: frontal area x one engine

in.rise_on      = true;   % transonic drag rise on/off
in.M_rise       = 0.80;   % Mach where drag rise starts
in.rise_peak    = 2.0;    % drag multiplier reached by Mach 1.05

in.k_thrust     = 1.0;    % thrust = rated thrust x k
in.reserve_min  = 1.0;    % fuel kept for getting home (minutes at full power)
in.fuel_max_kg  = 8;      % most fuel to try (kg)
in.fuel_step_kg = 0.25;   % fuel sweep step (kg)

in.V0           = 35;     % launch speed (m/s)
in.alt_m        = 0;      % altitude (m); Boulder ~ 1655
in.layouts      = {'single','side','pods'};
in.us_only      = false;  % only engines sold by US dealers
in.dt           = 0.1;    % time step (s)
in.n_show       = 25;     % rows to print
in.n_plot       = 5;      % setups to plot

%% ---------------- Engine database ----------------
% name, thrust (N), engine mass (kg), diameter (mm), fuel burn (g/min), price (USD, NaN = unknown), US dealer (1/0)
E = {
    'Kingtech K-86 G5', 84, 0.725, 76, 300, 1830, 1;
    'Kingtech K-102 G5', 98, 0.91, 84, 330, 2140, 1;
    'Kingtech K-160 G5', 157, 1.54, 103, 490, NaN, 0;
    'Kingtech K-210 G5', 206, 1.74, 112.6, 590, 3290, 1;
    'Kingtech K-240 G5', 235, 2.0, 119, 680, NaN, 0;
    'Kingtech K-260 G5', 255, 2.2, 120, 760, 3790, 1;
    'Kingtech K-320 G5', 314, 2.9, 132.5, 870, 4290, 1;
    'JetCat P100-RX', 100, 1.08, 97, 312, 2499, 1;
    'JetCat P160-RXi-B', 158, 1.67, 112, 408, 2999, 1;
    'JetCat P220-RXi', 220, 1.85, 116.8, 580, 4099, 1;
    'JetCat P250-PRO-S', 250, 2.155, 121, 656, 4699, 1;
    'JetCat P300-PRO-LN', 300, 2.73, 132, 784, 5199, 1;
    'JetCat P400-PRO-LN', 425, 4.0, 148.4, 1040, NaN, 0;
    'Swiwin SW80B', 80, 0.765, 83, 270, NaN, 1;
    'Swiwin SW140B', 140, 1.255, 100, 380, NaN, 1;
    'Swiwin SW190B', 190, 1.45, 109, 550, 2750, 1;
    'Swiwin SW220B', 220, 1.7, 116, 660, NaN, 1;
    'Swiwin SW240B', 235, 1.7, 116, 680, 3350, 1;
    'Swiwin SW300B', 294, 2.5, 132, 720, 3999, 1;
    'Xicoy X95', 95, 0.706, 76, 260, NaN, 0;
    'Xicoy X120', 120, 0.94, 90.2, 350, NaN, 0;
    'Xicoy X160', 160, 1.05, 98, 430, NaN, 1;
    'Xicoy X195', 195, 1.4, 106, 510, NaN, 1;
    'Xicoy X240', 240, 1.817, 118, 600, 4565, 1;
};

%% ---------------- Run all setups ----------------
[rho, a] = isa_air(in.alt_m);
R = [];
for i = 1:size(E, 1)
    eng.name = E{i,1}; eng.T = E{i,2}; eng.m = E{i,3}; eng.d = E{i,4};
    eng.f = E{i,5}; eng.price = E{i,6}; eng.us = E{i,7};
    if in.us_only && ~eng.us, continue; end
    for L = 1:numel(in.layouts)
        cfg = make_cfg(eng, in.layouts{L}, in, rho);
        r = optimize_fuel(cfg, in, rho, a);
        if ~isempty(r), R = [R; r]; end %#ok<AGROW>
    end
end

[~, idx] = sort([R.vmax], 'descend');
R = R(idx);

%% ---------------- Print ranking ----------------
mph = 2.23694;
fprintf('Altitude %g m, Mach 1 = %.0f mph, transonic rise %s\n\n', in.alt_m, a*mph, mat2str(in.rise_on));
fprintf('%-3s %-20s %-7s %7s %6s %7s %7s %6s %7s %6s %6s %8s\n', '#', 'Engine', 'Layout', 'mph', 'Mach', 't_top', 'fuelL', 'fuel', 'mass', 'T', 'T/D1', 'cost');
for i = 1:min(in.n_show, numel(R))
    r = R(i);
    fprintf('%-3d %-20s %-7s %7.0f %6.3f %7.1f %7.2f %6.2f %7.1f %6.0f %6.2f %8s\n', i, r.name, r.layout, ...
        r.vmax*mph, r.mach, r.t99, r.fuel_left, r.fuel, r.m0, r.T, r.td1, cost_str(r.cost));
end
fprintf('\nt_top = time to 99%% of top speed (s); fuelL = fuel left then (kg); fuel = fuel loaded (kg)\n');

%% ---------------- Plot speed vs time ----------------
figure('Name', 'Speed through the run'); hold on; grid on;
names = {};
for i = 1:min(in.n_plot, numel(R))
    plot(R(i).trace(:,1), R(i).trace(:,2)*mph, 'LineWidth', 2);
    names{end+1} = sprintf('%s, %s (%.0f mph)', R(i).name, R(i).layout, R(i).vmax*mph); %#ok<SAGROW>
end
tEnd = max(arrayfun(@(r) r.trace(end,1), R(1:min(in.n_plot, numel(R)))));
plot([0 tEnd], [a a]*mph, 'k--');
names{end+1} = 'Mach 1';
xlabel('Time (s)'); ylabel('Speed (mph)'); legend(names, 'Location', 'southeast');
title('Speed through the run, top setups');

%% ---------------- Plot thrust vs drag for the best setup ----------------
b = R(1);
cfg = make_cfg(struct('name', b.name, 'T', b.T_one, 'm', b.m_one, 'd', b.d, 'f', b.f_one, 'price', b.cost, 'us', 1), b.layout, in, rho);
M = linspace(in.V0/a, 1.2, 200);
D = arrayfun(@(x) drag_N(x*a, b.m0, cfg.A, in, rho, a), M);
figure('Name', 'Thrust vs drag'); hold on; grid on;
plot(M, D, 'LineWidth', 2); plot(M, cfg.T*ones(size(M)), 'LineWidth', 2);
plot(b.mach, cfg.T, 'ko', 'MarkerSize', 8, 'LineWidth', 2);
ylim([0 3*cfg.T]); xlabel('Mach'); ylabel('Force (N)');
legend('Drag', 'Thrust', 'Top speed', 'Location', 'northwest');
title(sprintf('%s, %s', b.name, b.layout));

%% ================= Functions =================
function [rho, a] = isa_air(h)
    T = 288.15 - 0.0065*h;
    p = 101325*(T/288.15)^5.256;
    rho = p/(287*T);
    a = sqrt(1.4*287*T);
end

function cfg = make_cfg(eng, layout, in, rho)
    A1 = pi*(eng.d/2000)^2;
    switch layout
        case 'single', n = 1; A = A1;
        case 'side',   n = 2; A = A1*in.side_factor;
        otherwise,     n = 2; A = A1*in.pod_factor;
    end
    sig = rho/1.225;
    cfg.eng = eng; cfg.layout = layout; cfg.n = n; cfg.A = A;
    cfg.T = n*eng.T*in.k_thrust*sig;          % total thrust (N)
    cfg.mdot = n*eng.f*sig/60000;             % fuel burn (kg/s)
    cfg.dry = in.airframe_kg + n*(eng.m + in.sys_per_eng);
end

function f = rise_mult(M, in)
    f = 1;
    if in.rise_on && M > in.M_rise
        x = min(1, (M - in.M_rise)/max(0.01, 1.05 - in.M_rise));
        f = 1 + (in.rise_peak - 1)*x^2*(3 - 2*x);
    end
end

function D = drag_N(V, m, A, in, rho, a)
    if V <= 0, D = 0; return; end
    q = 0.5*rho*V^2;
    D0 = q*rise_mult(V/a, in)*(in.Cd_body*A + in.Cd_wing*in.S_wing);
    Di = (m*9.81)^2/(q*pi*in.e_oswald*in.AR*in.S_wing);
    D = D0 + Di;
end

function out = simulate(cfg, fuel, in, rho, a, rec)
    out = [];
    res = cfg.mdot*60*in.reserve_min;
    if fuel <= res + 1e-9, return; end
    V = in.V0; t = 0; fl = fuel; vmax = V; k = 0;
    tr = [];
    if rec, tr = zeros(10000, 3); tr(1,:) = [0 V fl]; nr = 1; end
    while t < 900
        m = cfg.dry + fl;
        acc = (cfg.T - drag_N(V, m, cfg.A, in, rho, a))/m;
        V = max(0, V + acc*in.dt); t = t + in.dt; fl = fl - cfg.mdot*in.dt; k = k + 1;
        vmax = max(vmax, V);
        if rec && mod(k, 5) == 0, nr = nr + 1; tr(nr,:) = [t V max(fl,0)]; end
        if fl <= res, break; end
        if t > 3 && abs(acc) < 0.002, break; end
    end
    if rec, nr = nr + 1; tr(nr,:) = [t V max(fl,0)]; tr = tr(1:nr,:); end
    out.vmax = vmax; out.trace = tr;
end

function r = optimize_fuel(cfg, in, rho, a)
    r = [];
    fuels = in.fuel_step_kg:in.fuel_step_kg:in.fuel_max_kg;
    v = nan(size(fuels));
    for j = 1:numel(fuels)
        s = simulate(cfg, fuels(j), in, rho, a, false);
        if ~isempty(s), v(j) = s.vmax; end
    end
    if all(isnan(v)), return; end
    best = max(v);
    j = find(v >= 0.995*best, 1, 'first');
    fuel = fuels(j);
    s = simulate(cfg, fuel, in, rho, a, true);
    p = find(s.trace(:,2) >= 0.99*s.vmax, 1, 'first');
    if isempty(p), p = size(s.trace, 1); end
    m0 = cfg.dry + fuel;
    r.name = cfg.eng.name; r.layout = cfg.layout;
    r.vmax = s.vmax; r.mach = s.vmax/a;
    r.t99 = s.trace(p,1); r.fuel_left = s.trace(p,3);
    r.fuel = fuel; r.m0 = m0; r.T = cfg.T; r.A = cfg.A;
    r.td1 = cfg.T/drag_N(a, m0, cfg.A, in, rho, a);
    r.cost = cfg.eng.price*cfg.n;
    r.T_one = cfg.eng.T; r.m_one = cfg.eng.m; r.d = cfg.eng.d; r.f_one = cfg.eng.f;
    r.trace = s.trace;
end

function s = cost_str(c)
    if isnan(c), s = '-'; else, s = sprintf('$%d', round(c)); end
end
