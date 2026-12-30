The commands below use Bash on Linux.

# Reproduce the road comparison

1. Open the renamed project in Dyad Studio with the Dyad 3.6 Julia distribution.
2. Open a terminal at the project root.
3. Run `julia +dyad-3.6.0 --project=. -e 'using Pkg; Pkg.instantiate()'`.
4. Open QuarterTruckConfigurable and trace the mechanical connections from the tire to the driver.
5. Open QuarterTruckFullNN and inspect the three force connections.
6. Select the saved fit with `export QUARTERTRUCK_WEIGHTS="$PWD/runs/adam_weights.csv"`.
7. Run `julia +dyad-3.6.0 --project=. scripts/export_validation_csv.jl`.
8. Open `assets/validation_iso_a.csv` in a spreadsheet.
9. Subtract driver_a_truth from driver_a_linear and driver_a_nn in separate columns.
10. Plot both differences against timestamp in seconds.
11. Calculate the square root of each column’s mean squared difference.
12. Compare the results with the acceleration errors in the deck.

## Repeat the refinement

1. Run `julia +dyad-3.6.0 --project=. scripts/refine.jl runs/adam_weights.csv trial` with a new directory name.
2. Read the gradient residual in `trial/diagnostics.txt`.
3. Run the following command to preserve the Adam export.

```bash
QUARTERTRUCK_WEIGHTS="$PWD/trial/lbfgs_candidate.csv" \
QUARTERTRUCK_VALIDATION_OUTPUT="$PWD/trial" \
julia +dyad-3.6.0 --project=. scripts/export_validation_csv.jl
```

4. Open `trial/validation_iso_a.csv`.
5. Repeat the acceleration calculation from steps 9 through 11 above.
6. Subtract driver_s_truth from driver_s_nn in both exports.
7. Multiply each position difference by 1,000 to convert metres to millimetres.
8. Compare the root mean square position errors.

## Test another simulated road

1. Copy the project to another folder.
2. Open `dyad/truck_full_nn.dyad`.
3. Set identical roughness values on all three DenseISO8608Road instances in the validation models.
4. Keep the speed and initial conditions fixed.
5. Run `dyad compile .`.
6. Choose a new output directory with `export QUARTERTRUCK_VALIDATION_OUTPUT="$PWD/another-road"`.
7. Repeat steps 6 and 7 of the road comparison.
8. Check both driver signals in `another-road/validation_iso_a.csv`.
