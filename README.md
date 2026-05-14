# Widefield-pattern DOT reconstruction simulation

MATLAB/Octave simulation comparing how different illumination/detection pattern
bases (Hadamard, Fourier, sliding bars) affect reconstruction quality in
widefield diffuse optical tomography. Built on top of
[redbird](https://github.com/fangq/redbird) and
[iso2mesh](https://github.com/fangq/iso2mesh).

## What this does

- Generates a heterogeneous slab phantom (two spherical absorbing inclusions).
- Projects a pattern basis on the source plane, applies the same basis on the
  detection plane (matched all-pairs source/detector), simulates the forward
  diffusion problem with redbird's FEM solver.
- Reconstructs the absorption map via Gauss-Newton + Tikhonov regularization
  on a coarser inversion mesh.
- Sweeps over (basis type, number of patterns) and scores each reconstruction
  (peak μ_a recovery, contrast, localization error, CNR).

No noise model, no chromophore decomposition, no MLSVD pattern optimization —
this is the predetermined-pattern baseline (`⟨P_basis : P_basis⟩` in the
medium-adaptive-DOT paper notation).

## Folder layout

```
sim/
├── code/                              driver scripts (run from here)
│   ├── smoke_test.m                   single-config sanity check
│   ├── sweep_main.m                   full Npat ladder sweep
│   ├── visualize_phantom.m            3D plot of slab + 2 inclusions
│   ├── visualize_sweep.m              axial cuts of each sweep recon + table
│   ├── visualize_patterns_{hadamard,fourier,bar}.m     tile views of bases
│   └── save_individual_patterns_{hadamard,fourier,bar}.m
│                                      one PDF/SVG/PNG per pattern
│
├── functions/                         reusable helpers (added to path by setup_paths)
│   ├── setup_paths.m                  adds iso2mesh + redbird + this folder
│   ├── make_phantom.m                 slab + 2 spheres -> cfg0, cfg, recon
│   ├── patterns_hadamard.m            signed +/-1 (Sylvester order)
│   ├── patterns_fourier.m             non-negative cosine fringes
│   ├── patterns_bar.m                 0/1 sliding stripes
│   ├── run_one_case.m                 forward + Gauss-Newton recon wrapper
│   └── metrics.m                      peak, contrast, loc_err, CNR
│
├── data/                              .mat outputs + run logs
│   └── sweep_results.mat              {results, cases} from sweep_main
│
└── figures/                           generated plots
    ├── inclusions/two_spheres/        3D phantom geometry
    ├── patterns/{hadamard,fourier,bar}/   tile views per config
    ├── individual_source_patterns/    one image per pattern (3 formats)
    └── individual_detector_patterns/  mirror of source (matched detection)
```

## Prerequisites

- GNU Octave 11+ (or MATLAB R2021a+); tested on Octave 11.1 on macOS arm64
- [iso2mesh](https://github.com/fangq/iso2mesh) and
  [redbird](https://github.com/fangq/redbird) cloned in sibling directories
  (`../iso2mesh/`, `../redbird/`)
- A C++ compiler — needed once to build redbird's MEX:
  `cd ../redbird/matlab && make oct`

No Octave-Forge add-on packages required (everything needed is in core).

## Quick start

```bash
cd sim/code
octave --no-gui --eval "smoke_test"        # ~3 min, single Hadamard config
octave --no-gui --eval "sweep_main"        # 60-90 min, full ladder
octave --no-gui --eval "visualize_sweep"   # render reconstructions + print table
```

Each script auto-discovers its sibling folders via `mfilename('fullpath')`,
so it doesn't matter what your cwd is.

## Phantom

Defaults set in [`functions/make_phantom.m`](functions/make_phantom.m):

- Slab: 120 × 60 × 40 mm
- Background: μ_a = 0.008 mm⁻¹, μ_s' = 1 mm⁻¹, n = 1.37
- Inclusion 1: center (40, 40, 20), r = 5, μ_a = 0.032 (4× contrast)
- Inclusion 2: center (90, 20, 20), r = 7.5, μ_a = 0.032
- Source plane (z = 0): 100 × 40 mm patterned panel
- Detector plane (z = 40): same footprint, matched patterns
- CW (ω = 0), no noise

Override by passing an opts struct to `make_phantom`.

## Sweep ladder

Current `sweep_main.m` runs an Npat-matched ladder so the three bases can be
compared at the same total number of patterns per source/detector side.

| Npat | Hadamard       | Fourier (Nfreq, Nshift) | Bar (Npos) |
|-----:|----------------|-------------------------|------------|
|   16 | `[2, 8]`       | `(16, 1)`               | `8`        |
|   32 | `[4, 8]`       | `(32, 1)`               | `16`       |
|   48 | `[3, 16]`      | `(16, 3)`               | — *(cap)*  |
|   64 | `[4, 16]`      | `(32, 2)`               | — *(cap)*  |
|   96 | `[6, 16]`      | `(32, 3)`               | — *(cap)*  |

Bars cap at Npat=32 because there are only 2×N = 32 unique single-pixel bar
positions on an N=16 grid. Above 32, `linspace`-rounded positions produce
duplicates.

All-pairs source × detector means each case produces Npat² measurements.

## Pattern conventions

**Hadamard** (`functions/patterns_hadamard.m`)
- Outer products of pairs of `hadamard(N)` rows: `P_{i,j} = H[i,:]ᵀ × H[j,:]`
- Signed ±1, displayed with caxis `[-1, 1]` (white = +1, black = −1)
- (1,1) is the DC pattern (all +1) — rendered as solid black for visibility,
  not because the math says so
- Sylvester row order (not sequency-sorted). See
  [hada_ordering_note.txt](figures/individual_source_patterns/hadamard/hada_ordering_note.txt)
  for why row 2 is the highest-frequency row
- Argument: scalar `Npat` (legacy linear order) or `[imax, jmax]` rectangular
  subset

**Fourier** (`functions/patterns_fourier.m`)
- `P(x, y) = 0.5 + 0.5 · cos(2π(f_x · x + f_y · y) / N + φ)`
- Non-negative (in [0, 1]), directly projectable on a DMD
- Frequencies sorted by `f_x² + f_y²` ascending, DC excluded
- Args: `(Nfreq, Nshift)` — Nfreq distinct (f_x, f_y) pairs, Nshift evenly
  spaced phases each

**Bar** (`functions/patterns_bar.m`)
- 0/1, single column (or row) lit per pattern
- Args: `(Npos, [bar_width])` — Npos vertical bars + Npos horizontal bars
- Bar positions: `round(linspace(1, N - width + 1, Npos))`

## Reconstruction

- Forward: redbird FEM diffusion solver (`rbrun`), single forward mesh from
  iso2mesh tetgen output
- Inverse: redbird Gauss-Newton with Tikhonov regularization
  (`rbrunrecon`), `λ = 1e-4`, 5 GN iterations
- Recon mesh: coarse 15-mm-spaced regular slab grid (much smaller than the
  forward mesh) for tractable Jacobian
- `make_phantom` returns `cfg0` (truth, heterogeneous) + `cfg` (homogeneous
  starting point, single-mesh) + `recon` (coarse dual mesh)

## Results format

`data/sweep_results.mat` contains:
- `cases` — cell array of `(basis, params)` structs that were run
- `results` — cell array, one per case, with fields:
  - `Npat`, `Nmeas`, `t_forward`, `t_recon`
  - `mua`, `node`, `elem` — reconstructed property on the coarse mesh
  - `metrics` — peak μ_a, contrast, localization error per inclusion + CNR
  - `info` — basis-specific provenance (frequencies, positions, etc.)

## Known limitations

- No noise model — measurements are deterministic (linear FEM)
- Source/detector panels are 100 × 40 mm (non-square pixels in the 16 × 16
  logical grid)
- Hadamard "two-shot positive" hardware realization is modeled by feeding
  signed ±1 directly (mathematically equivalent for linear forward; noise
  would differ)
- All-pairs source × detector means `Nmeas = Npat²` — large Npat = large
  Jacobian = memory pressure
- Bars limited to Npat ≤ 2N at fixed grid; for richer comparisons at higher
  Npat, increase `N` or allow multi-width bars

## File naming conventions

- Tile views: `figures/patterns/<basis>/<basis>_<config-id>.{png,pdf,svg}`
- Individual patterns: `figures/individual_<role>_patterns/<basis>/<config-dir>/<index-dir>/<size>pixels.{pdf,svg,png}`
  - `<config-dir>` examples: `imax_4_jmax_8` (Hadamard), `Nfreq_16/Nshift_3` (Fourier), `Npos_16` (bar)
  - `<index-dir>` examples: `i_2_j_5` (Hadamard), `fx_4_fy_5` (Fourier), `vertical_col10` (bar)
- Pattern resolution: nearest-neighbor upsampled from N×N logical to upsample_to × upsample_to (default 48 × 48)
