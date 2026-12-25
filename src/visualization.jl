# SPDX-License-Identifier: MPL-2.0
# (MPL-2.0 preferred; MPL-2.0 required for Julia ecosystem)
# Copyright (c) 2026 Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>

# Plotting functions. The methods live in ext/ZeroProbPlotsExt.jl, which Julia
# loads once both ZeroProb and Plots are loaded. The catch-all methods below only
# run before that, or when the arguments match no plotting method.

function _plots_error(name)
    if Base.get_extension(@__MODULE__, :ZeroProbPlotsExt) === nothing
        error("$name needs Plots.jl: install it with `using Pkg; Pkg.add(\"Plots\")`, then run `using Plots`")
    end
    throw(ArgumentError("$name has no method for these arguments; see `?$name`"))
end

"""
    plot_zero_probability(event::ContinuousZeroProbEvent; kwargs...)

Visualize why a point has zero probability but non-zero relevance.

Shows:
- The probability density function (PDF)
- The specific zero-probability point
- The PDF value at that point (relevance measure)

# Examples

```julia
using Plots
event = ContinuousZeroProbEvent(Normal(0, 1), 0.0, :density)
plot_zero_probability(event)
```
"""
plot_zero_probability(args...; kwargs...) = _plots_error("plot_zero_probability")

"""
    plot_continuum_paradox(dist::Distribution; num_points::Int=10)

Visualize the continuum paradox: uncountably many zero-probability points
sum to probability 1.

# Examples

```julia
plot_continuum_paradox(Normal(0, 1), num_points=20)
```
"""
plot_continuum_paradox(args...; kwargs...) = _plots_error("plot_continuum_paradox")

"""
    plot_density_vs_probability(event::ContinuousZeroProbEvent; ε_max::Float64=1.0)

Compare probability vs. density for a zero-probability event.

Shows how P(|X - x| < ε) grows as ε increases, while P(X = x) = 0.

# Examples

```julia
event = ContinuousZeroProbEvent(Normal(0, 1), 0.0, :density)
plot_density_vs_probability(event, ε_max=2.0)
```
"""
plot_density_vs_probability(args...; kwargs...) = _plots_error("plot_density_vs_probability")

"""
    plot_epsilon_neighborhood(event::ContinuousZeroProbEvent; ε::Float64=0.1)

Visualize the ε-neighborhood around a zero-probability point.

# Examples

```julia
event = ContinuousZeroProbEvent(Normal(0, 1), 0.0, :epsilon)
plot_epsilon_neighborhood(event, ε=0.5)
```
"""
plot_epsilon_neighborhood(args...; kwargs...) = _plots_error("plot_epsilon_neighborhood")

"""
    plot_black_swan_impact(event::BlackSwanEvent; samples::Int=10000)

Visualize the distribution of outcomes and the black swan threshold.

# Examples

```julia
crash = MarketCrashEvent(severity = :catastrophic)
plot_black_swan_impact(crash, samples=10000)
```
"""
plot_black_swan_impact(args...; kwargs...) = _plots_error("plot_black_swan_impact")

