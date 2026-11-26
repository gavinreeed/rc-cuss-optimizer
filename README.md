# RC Turbine Speed Optimizer

An interactive tool for picking the RC turbine setup that makes our plane go as fast as possible.

It flies every engine in the database (Kingtech, JetCat, Swiwin, Xicoy, 24 engines) as a **single**, a **twin side by side** and a **twin in separate pods**, through a time-step simulation from the launcher until speed levels off or the dash fuel reaches the reserve. For each setup it picks the best fuel load, then ranks them.

**Live site:** open `index.html` through this repository's GitHub Pages link.

## What it shows

- **Ranking** of every setup by top speed, balanced score, time to top speed, closeness to Mach 1, fuel left or cost per mph
- **Analysis** of one selected setup: top speed, time to reach it, fuel left, takeoff mass, frontal area, cost, a to-scale front view, a speed-vs-time chart, and a thrust-vs-drag chart with a comparison setup
- **Engine database** with specs and US availability; you can add your own engines (saved in your browser only)

## The model

Each 0.1 s step:

- Thrust: `T = n · T_rated · k · (1 − loss) · (ρ/ρ0)`
- Zero-lift drag: `D0 = q · f(M) · (Cd_body · A + Cd_wing · S)`, with `q = ½ρV²` and `f(M)` a transonic drag-rise multiplier
- Lift drag: `Di = (m·g)² / (q · π · e · AR · S)`
- Acceleration: `dV/dt = (T − D0 − Di) / m`
- Fuel burn: mass drops at the engines' full-power fuel flow

Air is the ISA standard atmosphere. Level flight and full power are assumed for the whole dash.

## Default inputs (change them on the page)

Every input on the page has a "Find it" note saying how to get the exact number for our plane.

| Input | Default | Find the exact number |
|---|---|---|
| Airframe mass | 17 kg | Weigh the plane or sum CAD mass (no engines, systems or fuel) |
| Systems per engine | 0.45 kg | Weigh ECU, pump, battery, valves, mount |
| Twin extra structure | 0 kg | CAD: twin airframe minus single airframe |
| Wing area / aspect ratio | 1.0 m² / 4 | CAD or XFLR5 (electric wing values) |
| Oswald efficiency | 0.8 | XFLR5 / OpenVSP |
| Wing drag coefficient | 0.008 | OpenVSP Parasite Drag or CFD |
| Max lift coefficient | 1.0 | XFLR5 at stall (launch check only) |
| Body drag coefficient | 0.2 | OpenVSP, then CFD |
| Body wider than engine | 0 mm | CAD fuselage diameter minus engine diameter |
| Twin area factors | 2.3 side by side, 2.2 pods | CAD cross-section ÷ one engine's area |
| Drag rise | Starts Mach 0.80, 2× peak at Mach 1.05 | CFD sweep of drag vs Mach |
| Thrust factor k | 1.0 | Manufacturer data or NASA EngineSim |
| Installation thrust loss | 0% | Test stand, installed vs bare engine |
| Fuel density | 0.80 kg/L | Weigh 1 L of the fuel mix |
| Fuel reserve | 1 min | Team decision |
| Most fuel that fits | 8 kg | Tank volume × fuel density |
| Launch speed | 35 m/s | Launcher design; measure with video or radar |
| Altitude / temperature offset | 0 m / 0 °C | Field elevation (Boulder ≈ 1,655 m); test-day weather |

Built in (not inputs): ISA standard atmosphere, γ = 1.4, R = 287 J/(kg·K), g = 9.81 m/s², thrust and fuel flow scaled by air density, 0.1 s time step, 0.25 kg fuel steps.

The drag-rise settings and wing area move the results the most. Treat absolute speeds as estimates until they come from CFD or flight data; the ranking between engines is more reliable.

## MATLAB

`turbine_optimizer.m` is the same model in base MATLAB (R2016b or newer, no toolboxes). Edit the inputs at the top and run it. It prints the ranking and plots speed vs time and thrust vs drag. In Octave, move the functions block to the top of the file.

## Engine data

Specs are from manufacturer and dealer pages as of November 2026. Fuel given in ml/min is converted with the fuel density input. The Swiwin SW240B and SW300B fuel burns are estimated, since they're listed at 90% power. Prices are US dealer list prices where found.
