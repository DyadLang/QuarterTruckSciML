# Quarter truck force estimation

## What the model measures

A quarter truck represents vertical motion at one wheel. The tire, body, seat and driver have separate masses. Relative motion generates forces between them. The model excludes pitch, roll and coupling between wheels. The output of interest is vertical driver acceleration. It describes part of the ride response. It cannot establish a comfort rating.

The nonlinear reference includes tire stiffening and loss of contact, friction between tire and body, and velocity-dependent seat damping. The neural model keeps the mechanical connections. A network receives tire displacement and two relative velocities. It supplies tire and seat force corrections and a friction force. Agreement in driver acceleration does not identify each force uniquely.

## Fitting and validation

The training record contains tire position, driver position and driver acceleration under sinusoidal excitation. The objective is the Euclidean norm of the stacked residuals. Position and acceleration have different units. The objective therefore depends on the numerical scales of the channels. It is useful for comparing runs with the same definitions, but it has no direct interpretation as a force error.

The validation record uses a separate synthetic Class A road. All models receive the same input. The driver acceleration error equals predicted minus reference acceleration. The root mean square error uses all 1,001 samples, including the initial state. The example target is half the linear error. It is a demonstration criterion, not an industry limit. The replay shows the square root of accumulated squared error divided by the total sample count. The fixed denominator makes the final value equal to the full record error.

The simulations share initial positions. The nonlinear tire law changes the static force at the initial compression, so the first second includes settling. Over seconds 1 through 10, linear and Adam errors are 0.08250 and 0.03171 m/s². The reduction remains 61.6%.

## Timing

The benchmark uses one Julia thread and one BLAS thread. The measured interval starts at the first reported Adam iteration and ends at iteration 300. The baseline used Lux at absolute and relative solver tolerances of 1e-8. The revised configuration used SimpleChains at 1e-4. Both started at reported loss 51.1668. Elapsed time fell from 230.91 to 22.82 seconds. The two changes were tested together. Different reporting frequencies and machine load can affect timing. Only the revised schedule ran all 5,000 steps in this comparison.

## Refinement

The default L-BFGS stopping rule admits small changes in objective before the gradient has settled. In the baseline refinement the optimizer reported success after two iterations. The residual was 0.0644 against a required 1e-8. Tightening the absolute objective-change tolerance from 1e-4 to 1e-12 allowed the full 200 steps. The gradient check remains separate.

An exploratory run at solver tolerances of 1e-4 reached loss 0.28990 and acceleration error 0.02791 m/s². Tightening both solver tolerances to 1e-8 took 95 seconds instead of 31 seconds in the optimizer. The loss reached 0.28945 and acceleration error reached 0.02760 m/s². Both runs exhausted the iteration budget. Driver position error rose from 0.389 mm with Adam to 1.394 and 1.116 mm respectively. An acceleration improvement alone cannot justify replacing the previous fit. Repeat optimizations can follow different paths. The CSV files identify the exact fit used in the presentation.

The packaged refinement script produced the saved candidate at loss 0.29096. Its gradient residual was 0.478. Acceleration error fell from 0.03232 to 0.02744 m/s², but driver position error rose from 0.389 to 1.377 mm. The linear model achieved 0.963 mm. The Adam checkpoint is the better choice for this demonstration because it improves both signals relative to the linear model. The comparison uses one road realization. Further model selection requires separate validation and final test roads.

A longer diagnostic run changed several settings together. With solver tolerances of 1e-6, zero absolute function-change tolerance and 2,000 iterations, the training loss fell to 0.20350. The gradient residual remained 0.209. Road acceleration error increased to 0.04606 m/s² and driver position error reached 1.520 mm. This test does not isolate the effect of iteration count. The exploratory files use the labels tight, accurate and long for these three configurations.

Repeating the Adam and linear road simulations with absolute and relative solver tolerances of 1e-8 gave 0.032318 and 0.083509 m/s². The reduction remained 61.3%.

## Next steps

- Scale each residual by an independently justified measurement uncertainty and compare all three signals.
- Test several road seeds and speeds. Reserve a final profile until the fitting decisions are complete.
- Compare force predictions with instrumented suspension measurements to check whether the fitted forces are physically plausible.
