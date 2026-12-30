# Quarter truck suspension analysis

Use the arrow keys to advance. Open the HTML locally. The PDF shows the saved comparisons. The agent request still needs rehearsal in Studio.

## 1. Quarter truck suspension analysis

Point to the force network. The suspension retains its masses and mechanical connections. We will test whether the model predicts vertical driver acceleration on a road excluded from fitting.

**Why a quarter truck?** It isolates one wheel and its load. It excludes pitch and roll.

## 2. A truck crosses a smooth road

Our goal is to halve the error in predicted driver acceleration. Press Play. The highlighted driver receives motion from the seat. Watch the linear prediction diverge from the reference. Each sample contributes squared error. Divide the accumulated sum by the full sample count and take the square root.

**Is this a safety threshold?** No. We chose half the linear error as the demonstration target.

## 3. Driver acceleration error

Point to the tire and seat effects. A linear force law cannot represent every change in contact and damping.

**What supplies the reference?** A nonlinear simulation generates the motion signals.

## 4. Mechanical connections

Switch between the mechanical and neural diagrams. Follow the same chain from tire to driver. We use a sinusoidal training input and a separate simulated Class A road.

**What changes between models?** The selected forces change. The road and initial positions stay fixed during validation.

## 5. Force connections

Select Tire, Friction and Seat. Each highlighted connection links the model to its source.

**Does the fit identify each force?** Motion alone cannot establish a unique force law.

## 6. Fit and test

Select each workflow step. Distinguish the training observations from the relative displacement and velocities that enter the network.

Select Repeat on another road. In a project copy, change the roughness in all three road models and recompile. The export script repeats the simulations with the saved weights. The guide explains how to calculate both errors. A measured road trace would require a different input source.

**Which measurements would we need?** The fit uses tire position, driver position and driver acceleration.

## 7. Training benchmark

Switch from Baseline to Revised. The elapsed times were 230.9 and 22.8 seconds from the first iteration through iteration 300. Both losses rounded to 5.77.

**Does the full training run improve tenfold?** We timed a matched interval on one thread. Both the network implementation and solver tolerances changed. Only the revised run continued to 5,000 iterations.

## 8. Road comparison

Present both traces as saved simulations until you rehearse the live request. Start on Linear and select Adam. During rehearsal, verify that the agent uses runs/adam_weights.csv.

**How large is the reduction?** The error fell from 0.0835 to 0.0323 m/s².

## 9. Refinement

Select L-BFGS. Acceleration error fell further, but position error rose from 0.389 to 1.377 mm. The candidate exhausted its iteration budget.

**Why keep Adam?** It improves both signals over the linear model. The candidate also missed the gradient requirement. The shipped weights remain separate.

## 10. Dyad capabilities

Select each item. Connect the model diagram, training analysis and transient response to the same force connections.

**Can we change the fitting method?** The refinement starts from the saved weights without repeating Adam.

## 11. Verification

Compare the traces. The models share the same initial positions. Removing the first second of settling still gives a reduction of about 62 percent.

**Did the solver determine the result?** Tighter validation tolerances preserved the reduction to one decimal place.

## 12. Error during the drive

Press Play. Compare the two results on one clock. Both diagrams locate the driver on the common mechanical path. The Adam fit stays below the target.

**Why does the curve only increase?** Each sample adds a squared difference to the total.

## 13. Finding

Point to the errors first and timing last. The Adam fit meets the example target on this profile. This result does not establish performance on a real truck.

**Will the result transfer to another speed?** We need another test to answer that question.

**Closing question** Which road profile would you reserve for validation?
