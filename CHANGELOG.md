# Changelog

## 0.2.0

### Breaking changes

- `hausdorff_dimension` counts boxes on a regular grid instead of sampling at random, so its results change. `n_boxes` is now the limit on grid points (default 4096). Too few points for the dimension, or a scale finer than the grid, throws an `ArgumentError`.
- The CUDA, Metal and ROCm extensions are no longer declared. They could not load.

### Fixed

- The five `plot_*` functions work once Plots is loaded with `using Plots`. They used to fail always.
- `hausdorff_dimension` gives 2 for a filled square at the default settings. It used to give about 1.5.
- README examples run, and its API tables match the real signatures.
- `LinearAlgebra` has a `[compat]` bound.
