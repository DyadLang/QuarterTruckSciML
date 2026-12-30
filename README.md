# QuarterTruckSciMLDemo

<!-- story:start sources=9f701c8d95b6 body=c5dff70ae71a - generated from deck/deck.json; edit that and build the deck again -->
**Quarter truck suspension analysis.** Learning nonlinear suspension forces from motion data.

## Problem

Linear models simplify tire stiffness, friction and seat damping. These forces affect driver acceleration. Engineers need to check whether a fit from sinusoidal motion predicts the response on a different road.

**Requirement:** Reduce the root mean square error in driver acceleration by at least half on the simulated Class A road.

## Model

The same suspension supplies the linear baseline and the nonlinear reference. The force laws differ.

![Mechanical suspension diagram](media/diagrams/QuarterTruckConfigurable.png)

## Result

**The neural network block captures how suspension nonlinearities affect driver acceleration.**

![Accumulated error against time](media/readme-result.svg)

| Result | Value |
|---|---|
| Linear root mean square error | 0.0835 m/s² |
| Neural model root mean square error | 0.0323 m/s² |
| Reduction in acceleration error | 61.3 % |

On a simulated Class A road excluded from training, the neural model more than halves the linear model’s root mean square error. This test measures the combined effect of the forces. It cannot identify each force law.

**Limits:** One simulated road, vertical motion only. Vehicle measurements and other road profiles remain untested.

**Technical notes:** [`docs/notes.md`](docs/notes.md) discusses the model, the decisions behind it and what we learned.
<!-- story:end -->

## Get this demo

This demo is part of the [DyadDemos](https://github.com/DyadLang/DyadDemos) collection.
Get it on its own with:

```sh
git clone https://github.com/DyadLang/QuarterTruckSciMLDemo.git
cd QuarterTruckSciMLDemo
```

## Layout

| Path                                  | What                                                     |
|---------------------------------------|----------------------------------------------------------|
| `dyad/road_signals.dyad`              | `HalfSineBump`, `ISO8608Road`, `DenseISO8608Road`        |
| `dyad/truck_model.dyad`               | `QuarterTruckConfigurable` + custom components           |
| `dyad/truck_full_nn.dyad`             | `QuarterTruckFullNN` gray-box + ISO 8608 test harnesses  |
| `dyad/nn_analyses.dyad`               | Adam + LBFGS NN training analyses                        |
| `dyad/calibration.dyad`               | Calibration harness + `CalibrationAnalysis`              |
| `src/QuarterTruckSciMLDemo.jl`            | ISO 8608 spectrum helpers (Julia)                        |
| `scripts/generate_training_data.jl`   | Produce `assets/data/truck_sin_full_train.csv`           |
| `scripts/train.jl`                    | Run Adam + LBFGS to retrain the NN                       |
| `scripts/evaluate_training_fit.jl`    | Replay exported NN weights against all training samples |
| `scripts/validate.jl`                 | 3-panel overlay PNG (linear / NN / truth) on ISO 8608    |
| `scripts/export_validation_csv.jl`    | Same data as `validate.jl` but as a tidy CSV             |
| `scripts/generate_calibration_data.jl`| Simulate perturbed truth → synthetic measurements        |
| `scripts/run_calibration.jl`          | Run `CalibrationAnalysis`, print recovered vs. truth     |
| `assets/data/`                        | Pre-trained NN weights + cached training/measurement CSVs|

## Running the demo

Set the JuliaHub juliaup env vars once per shell (not needed for the VS Code
REPL command), then activate this project:

```bash
export JULIAUP_SERVER="https://juliahub.com/juliabin"
export JULIAUP_DEPOT_PATH="$HOME/.julia/juliaup-depots/juliahub.com"
cd QuarterTruckSciMLDemo
julia +dyad-3.6.0 --project -e 'using Pkg; Pkg.instantiate()'
```

### Recompiling with Dyad Studio or CLI

Recompile with the Dyad 3.6 CLI; no post-processing is needed:

```bash
dyad compile .
```

Dyad 3.5 needed a `scripts/fix_analysis_codegen.jl` pass after every compile
to correct a generated `@parameters (data::DyadData.DyadTimeseries)` annotation
([dyad-lang#1958](https://github.com/JuliaComputing/dyad-lang/issues/1958)).
The Dyad 3.6 compiler no longer emits a symbolic `data` parameter, so that
script has been removed. The tests construct the calibration and both NN
training analyses without running them.

### NN-augmented gray-box validation

To reproduce the presentation, use the **Adam** checkpoint. The [step-by-step guide](by-hand.md) covers both error calculations.

```bash
QUARTERTRUCK_WEIGHTS="$PWD/runs/adam_weights.csv" QUARTERTRUCK_VALIDATION_OUTPUT="$PWD/training-results/adam-road" \
  julia +dyad-3.6.0 --project=. scripts/export_validation_csv.jl
```

#### Historical replay

The pre-trained LBFGS weights are checked in at
`assets/data/nn_weights_full_sin_lbfgs.csv`,
so validation runs immediately:

```bash
julia +dyad-3.6.0 --project scripts/validate.jl              # → assets/validation_iso_a.png
julia +dyad-3.6.0 --project scripts/export_validation_csv.jl # → assets/validation_iso_a.csv
```

Expected output: 3-panel overlay (tire position, driver position, driver
acceleration) showing the NN-augmented model tracking the nonlinear truth
several times more accurately than the linear baseline.

To retrain from scratch at the declared 5000 Adam / 200 LBFGS budgets
(runtime depends on the machine and backend; see the measured follow-up report):

```bash
julia +dyad-3.6.0 --project scripts/train.jl /path/to/fresh-training-output  # Adam → LBFGS
```

The training script preserves the committed dataset and pretrained weights. It
records actual optimizer return codes, losses, raw stopping criteria and timings
in `training-results.txt`. Adam's full-budget finite checkpoint is written as
`adam_weights.csv`; accepted LBFGS weights are exported only after checking both
the success code and Optim's gradient criterion (`|g| ≤ 1e-8`).

### Refine an existing Adam fit

Run a separate diagnostic experiment with the saved Adam checkpoint. Choose a new output directory.
The script tightens the function-change tolerance from `1e-4` to `1e-12` and keeps the 200-step budget.
The strict training command above retains the original acceptance check.

```bash
julia +dyad-3.6.0 --project=. scripts/refine.jl runs/adam_weights.csv trial
QUARTERTRUCK_WEIGHTS="$PWD/trial/lbfgs_candidate.csv" QUARTERTRUCK_VALIDATION_OUTPUT="$PWD/trial" \
  julia +dyad-3.6.0 --project=. scripts/export_validation_csv.jl
```

A completed budget can produce a finite candidate with `MaxIters`. Inspect `trial/diagnostics.txt`.
The candidate filename distinguishes it from accepted weights. Check all outputs on the same road.
The exact candidate used for the presentation is in `runs/lbfgs_candidate.csv`.
The [technical notes](docs/notes.md) explain the trade-off. Check the saved results without retraining or changing files with
`julia +dyad-3.6.0 --project=. test/score_runs.jl`. To regenerate the derived CSVs and metrics, run
`julia +dyad-3.6.0 --project=. scripts/score_runs.jl`. The [slides](deck/deck.pdf) and [offline presentation](deck/deck.html)
use these saved runs. Download the HTML before opening it. See the [presenter notes](deck/notes.md) for slide cues.

### Earlier validation

The measured RC2 full run took 82 min 38.64 s. Adam completed 5000 iterations
with `Default`. LBFGS returned `Success` after two iterations because its
function change was `6.05e-5 ≤ f_abstol=1e-4`; its gradient residual was
`0.0943 > 1e-8`. **This fit is not stationary.** The current script rejects that
result, exits nonzero and does not export `lbfgs_weights.csv`. The optimizer
configuration and budgets remain unchanged; successful optimality-based training
is still unresolved. See the [follow-up report](docs/followup-validation.md) and
[unfiled adapter note](docs/followup-upstream-issues.md).

Direct analysis exports default to the ignored `training-results/` directory,
with LBFGS reading Adam's checkpoint there. Direct `ResultsExport` requests
bypass the script's acceptance checks; a CSV alone does not certify optimality.
Historical task-local weights remain useful for diagnostic replay. To evaluate
an explicitly selected exported file against the training samples and held-out road:

```bash
julia +dyad-3.6.0 --project scripts/evaluate_training_fit.jl /path/to/fresh-training-output/lbfgs_weights.csv
QUARTERTRUCK_WEIGHTS=/path/to/fresh-training-output/lbfgs_weights.csv \
QUARTERTRUCK_VALIDATION_OUTPUT=/path/to/validation-output \
julia +dyad-3.6.0 --project scripts/validate.jl
```

The validation output directory receives a PNG and
`validation_iso_a_metrics.csv` with full-precision errors.

Regenerate `assets/data/truck_sin_full_train.csv` only deliberately with
`scripts/generate_training_data.jl`; an optional output filename keeps the
committed dataset untouched.

### Parameter calibration

Run the calibrator against the committed synthetic measurements from the
perturbed nonlinear truth (mass +5%, stiffness +10%, damping +20%, friction +50%):

```bash
julia +dyad-3.6.0 --project scripts/run_calibration.jl
```

The calibration uses squared residuals, a strict optimizer tolerance and `1e-10`
ODE tolerances. On Dyad 3.6.0 it recovers all four parameters within 0.1% of truth
and returns `Success` in 64 iterations. With the earlier `1e-8` ODE tolerances it
stalled at the 100-iteration limit (`MaxIters`) on the Dyad 3.5.0 and 3.6.0
distributions, because integration error in the objective hid the last small
improvements from the line search; see the
[3.6 validation](docs/upgrade-3.6-validation.md). The weak damping/friction
distinction makes a loose stopping tolerance inadequate. See [follow-up validation](docs/followup-validation.md) for residuals
and limitations. To deliberately regenerate the synthetic measurements, use
`scripts/generate_calibration_data.jl`; an optional output filename preserves
the committed file. The generator checks integration success and uses explicit
`1e-10` solver tolerances for future regeneration. The committed measurements
retain error from the older generation settings; they were not regenerated.

The ground-truth parameters are:

| parameter              | nominal | truth |
|------------------------|---------|-------|
| `model.body_m`         | 300     | 315   |
| `model.tire_to_body_c` | 20e3    | 22e3  |
| `model.tire_to_body_d` | 1500    | 1800  |
| `model.friction_Fc`    | 500     | 750   |

### Smoke tests

```bash
julia +dyad-3.6.0 --project -e 'using Pkg; Pkg.test()'
```

Verifies that:

- the Dyad library compiles
- the ISO 8608 helpers work
- all three ISO 8608 test harnesses simulate
- the pre-trained NN weights load, and beat a zero-weight NN against the
  nonlinear truth
- physical calibration returns success and recovers the synthetic parameters
  within 0.1%

The follow-up validation records measured test-set times, including the full
physical-calibration regression.

## Dyad 3.6 validation

The project targets Dyad 3.6 (`dyad-3.6.0`, Julia 1.13.4). See
[the 3.6 upgrade validation report](docs/upgrade-3.6-validation.md) for the
analysis inventory, 3.5/3.6 numerical comparisons, and test results. The earlier
[3.5 upgrade report](docs/upgrade-3.5-validation.md),
[follow-up validation](docs/followup-validation.md) and
[unfiled upstream issue drafts](docs/followup-upstream-issues.md) are retained
as historical records.
