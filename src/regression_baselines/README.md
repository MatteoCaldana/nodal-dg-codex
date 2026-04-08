# Regression Baselines

This directory stores the saved final workspace state for every driver invoked by `TestAll.m`.
Each `*.mat` file is a baseline snapshot for one driver script and can be used later for regression comparisons during refactoring.

## Files involved

- `/workspace/src/TestAllDrivers.m`: the canonical list of drivers from `TestAll.m`
- `/workspace/src/RunTestAllDriver.m`: shared runner that prepares the path, disables visible figures, resets the random seed, and executes one driver in isolation
- `/workspace/src/CaptureTestAllBaselines.m`: regenerates the saved baseline `.mat` files
- `/workspace/src/CompareBaselineStates.m`: general recursive state comparison helper
- `/workspace/src/VerifyTestAllBaselines.m`: reruns every driver and checks the result against its baseline

## How baselines are created

`CaptureTestAllBaselines.m` does the following for each driver from `TestAll.m`:

- changes into `/workspace/src`
- adds the same source and grid directories used by the legacy suite
- resets the random number generator so stochastic cases are reproducible
- runs the driver in isolation
- saves the final workspace variables into `regression_baselines/<DriverName>.mat`
- records the result in `regression_baselines/manifest.tsv`

## How baseline verification works

`VerifyTestAllBaselines.m` reruns the same drivers through the same shared runner and compares the resulting workspace against the saved `.mat` baseline.
The comparison is general and recursive, so it works across structs, cells, numeric arrays, logical arrays, strings, chars, and function handles without adding per-driver checks.
Numeric values are accepted if they match exactly or are within a small absolute/relative tolerance.
The verification result for each driver is written to `regression_baselines/verification.tsv`.

## How to reproduce

From the repository root, regenerate the baselines with:

```bash
octave --quiet --eval "cd('/workspace/src'); CaptureTestAllBaselines"
```

Then verify all current results against the saved baselines with:

```bash
octave --quiet --eval "cd('/workspace/src'); VerifyTestAllBaselines"
```

Inspect the recorded outcomes with:

```bash
sed -n '1,40p' /workspace/src/regression_baselines/manifest.tsv
sed -n '1,40p' /workspace/src/regression_baselines/verification.tsv
find /workspace/src/regression_baselines -maxdepth 1 -type f | sort
```

## Current status

The baseline capture and verification were both run successfully in Octave on this machine.
`manifest.tsv` contains 20 successful captures, and `verification.tsv` contains 20 successful baseline matches.

## Notes

- The legacy drivers are verbose and print progress during long runs.
- Octave emits compatibility warnings from the original MATLAB-era code, but these warnings did not prevent successful capture or verification.
- Re-running the capture step overwrites the existing baseline files with the current solver output.
