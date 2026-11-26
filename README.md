# RC Turbine Speed Optimizer

An interactive tool for picking the RC turbine setup that makes our plane go as fast as possible.

It flies every engine in the database (Kingtech, JetCat, Swiwin, Xicoy, 24 engines) as a **single**, a **twin side by side** and a **twin in separate pods**, through a time-step simulation from the launcher until speed levels off or the dash fuel reaches the reserve. For each setup it picks the best fuel load, then ranks them.

**Live site:** open this repository's GitHub Pages link.

## What it shows

- **Ranking** of every setup by top speed, balanced score, time to top speed, closeness to Mach 1, fuel left or cost per mph
- **Analysis** of one selected setup: top speed, time to reach it, fuel left, takeoff mass, frontal area, cost, a to-scale front view, a speed-vs-time chart, and a thrust-vs-drag chart with a comparison setup
- **Engine database** with specs and US availability; you can add your own engines (saved in your browser only)

## The model

Each 0.1 s step:

- Thrust: `T = n · T_rated · k · (ρ/ρ0)`
- Zero-lift drag: `D0 = q · f(M) · (Cd_body · A + Cd_wing · S)`, with `q = ½ρV²` and `f(M)` a transonic drag-rise multiplier
- Lift drag: `Di = (m·g)² / (q · π · e · AR · S)`
- Acceleration: `dV/dt = (T − D0 − Di) / m`
- Fuel burn: mass drops at the engines' full-power fuel flow

Air is the ISA standard atmosphere. Level flight and full power are assumed for the whole dash.

## Default inputs (change them on the page)

| Input | Default | Notes |
|---|---|---|
| Airframe mass | 17 kg | No engines or fuel |
| Systems per engine | 0.45 kg | ECU, pump, battery, mount |
| Wing area / aspect ratio | 0.30 m² / 4 | |
| Oswald efficiency | 0.8 | Typical value |
| Wing drag coefficient | 0.008 | Skin friction, on wing area |
| Body drag coefficient | 0.2 | On frontal area |
| Twin area factors | 2.3 side by side, 2.2 pods | × one engine's frontal area |
| Drag rise | Starts Mach 0.80, 2× by Mach 1.05 | Rough assumption; replace with CFD |
| Thrust factor k | 1.0 | Thrust = rated static thrust |
| Fuel reserve | 1 min | |
| Launch speed | 35 m/s | |
| Altitude | 0 m | Boulder ≈ 1,655 m |

The drag-rise settings move the results the most. Treat absolute speeds as estimates until they come from CFD or flight data; the ranking between engines is more reliable.

## MATLAB

`turbine_optimizer.m` is the same model in base MATLAB (R2016b or newer, no toolboxes). Edit the inputs at the top and run it. It prints the ranking and plots speed vs time and thrust vs drag. In Octave, move the functions block to the top of the file.

## Engine data

Specs are from manufacturer and dealer pages as of November 2026. Fuel given in ml/min was converted at 0.8 kg/L. The Swiwin SW240B and SW300B fuel burns are estimated, since they're listed at 90% power. Prices are US dealer list prices where found.
