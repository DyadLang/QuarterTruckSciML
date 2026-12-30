# Presenter notes for the quarter truck demo

Open [the offline deck](deck.html) locally. Use the arrow keys to advance. The [PDF](deck.pdf) shows the saved comparisons. The Studio request still needs rehearsal.

## 1. Quarter truck suspension analysis

- Trace the path from the tire to the driver. The masses and connections stay in place while one neural network supplies three force terms.
- A quarter truck isolates vertical motion at one wheel. It excludes pitch and roll.

## 2. A truck crosses a smooth road

- Press Play and watch the highlighted driver. Compare the linear prediction with the nonlinear simulation.
- The target is half the linear model’s acceleration error. The team chose this target for the demonstration.

## 3. Driver acceleration error

- Point out where tire contact, friction and seat damping change the forces transmitted to the driver.
- The reference comes from simulation. A vehicle test would need measured motion.

## 4. Mechanical connections

- Switch diagrams and follow the same mechanical path. The network trains on sinusoidal motion.
- Validation uses a separate simulated Class A road. All models start at the same positions and receive the same road input.

## 5. Force connections

- Select Tire, Friction and Seat. One block supplies two force corrections and a friction force.
- Different combinations of forces can produce similar motion. Return to this limit on the final slide.

## 6. Fit and test

- Step through the workflow. The network takes tire displacement and two relative velocities. The fit uses tire position, driver position and driver acceleration.
- Select Repeat on another road. Follow the [reproduction guide](../by-hand.md) in a project copy. A measured road trace needs a different input source.

## 7. Training benchmark

- Switch from Baseline to Revised. Time from the first reported iteration to iteration 300 fell from 230.9 to 22.8 seconds. Both losses rounded to 5.77.
- The implementation and solver tolerances changed together. Only the revised run continued to 5,000 iterations.

## 8. Road comparison

- Start on Linear and select Adam. Use the saved results until you rehearse the Studio request with `runs/adam_weights.csv`.
- Point out the drop in acceleration error from 0.0835 to 0.0323 m/s².

## 9. Refinement

- Select L-BFGS. Acceleration error fell further, but position error rose from 0.389 to 1.377 mm.
- The candidate reached its iteration limit and missed the gradient target. Keep the Adam fit for the comparison.

## 10. Dyad capabilities

- Select each item and connect the diagram, training analysis and transient response to the same force connections.
- The refinement reuses the saved weights without repeating Adam training.

## 11. Verification

- Compare the traces. Excluding the first second of settling still gives about a 62% reduction.
- See the [technical notes](../docs/notes.md) for the error calculation and solver settings.

## 12. Error during the drive

- Press Play. Compare the two predictions on the same clock.
- Each sample adds squared error. The denominator stays fixed at the full sample count, so the curve can only rise or stay level. Its endpoint gives the root mean square error.

## 13. Finding

- Return to the force connections. One neural network block captures enough of their combined nonlinear effect to more than halve driver acceleration error on a road excluded from training.
- The reduction was 61.3%. A different road, speed or vehicle needs a separate test.

**Ask the audience** Which road profile would you reserve for validation?
