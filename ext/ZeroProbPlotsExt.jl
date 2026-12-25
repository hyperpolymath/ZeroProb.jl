# SPDX-License-Identifier: MPL-2.0
# (MPL-2.0 preferred; MPL-2.0 required for Julia ecosystem)
# Copyright (c) 2026 Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>

# Plotting methods for ZeroProb, loaded when Plots is loaded.

module ZeroProbPlotsExt

using ZeroProb
using Distributions
using Plots
import ZeroProb: plot_zero_probability,
                 plot_continuum_paradox,
                 plot_density_vs_probability,
                 plot_epsilon_neighborhood,
                 plot_black_swan_impact

function plot_zero_probability(event::ContinuousZeroProbEvent{T};
                               xlims=nothing, title="") where T
    dist = event.distribution
    point = event.point

    # Determine plot range
    if xlims === nothing
        if isa(dist, Normal)
            μ, σ = params(dist)
            xlims = (μ - 4σ, μ + 4σ)
        else
            xlims = (point - 5, point + 5)
        end
    end

    # Generate x values
    xs = range(xlims[1], xlims[2], length=500)
    ys = pdf.(dist, xs)

    # Plot PDF
    p = plot(xs, ys, label="PDF", linewidth=2, legend=:topright)
    xlabel!("x")
    ylabel!("Density")

    # Highlight the zero-probability point
    point_density = pdf(dist, point)
    scatter!([point], [point_density], markersize=8, color=:red,
             label="Zero-prob point (x=$point)")

    # Add vertical line
    vline!([point], linestyle=:dash, color=:red, alpha=0.5, label="")

    # Add annotation
    annotate!(point, point_density * 1.1,
              text("P(X=$point) = 0\nDensity = $(round(point_density, digits=4))",
                   :center, 8))

    # Title
    if title == ""
        title = "Zero-Probability Event: P(X=$point) = 0 but PDF=$( round(point_density, digits=4))"
    end
    plot!(title=title)

    return p
end

function plot_continuum_paradox(dist::Distribution; num_points::Int=10)
    # Sample points
    points = rand(dist, num_points)
    sort!(points)

    # Each has zero probability
    probs = zeros(num_points)

    # But their union (the whole space) has probability 1
    xs = range(minimum(points) - 1, maximum(points) + 1, length=500)
    cdf_vals = cdf.(dist, xs)

    p = plot(xs, cdf_vals, label="CDF (total probability)", linewidth=2,
             legend=:bottomright)
    xlabel!("x")
    ylabel!("Cumulative Probability")

    # Show sample points
    scatter!(points, cdf.(dist, points), markersize=6, color=:red,
             label="Sample points (each P=0)")

    # Add annotations
    annotate!(minimum(xs), 0.9,
              text("Each point: P=0\nUnion: P=1", :left, 8))

    title!("Continuum Paradox: Uncountably Many Zeros Sum to One")

    return p
end

function plot_density_vs_probability(event::ContinuousZeroProbEvent{T};
                                     ε_max::Float64=1.0) where T
    εs = range(0.001, ε_max, length=100)
    probs = [epsilon_neighborhood(event, ε) for ε in εs]

    p = plot(εs, probs, label="P(|X - $(event.point)| < ε)", linewidth=2)
    xlabel!("ε (neighborhood size)")
    ylabel!("Probability")

    # Add horizontal line at density value
    density = density_ratio(event)
    hline!([density], linestyle=:dash, color=:red,
           label="PDF at point (relevance)")

    title!("Probability vs. Density for Zero-Probability Event")

    return p
end

function plot_epsilon_neighborhood(event::ContinuousZeroProbEvent{T};
                                   ε::Float64=0.1) where T
    dist = event.distribution
    point = event.point

    # Determine plot range
    if isa(dist, Normal)
        μ, σ = params(dist)
        xlims = (μ - 4σ, μ + 4σ)
    else
        xlims = (point - 5, point + 5)
    end

    xs = range(xlims[1], xlims[2], length=500)
    ys = pdf.(dist, xs)

    # Plot PDF
    p = plot(xs, ys, label="PDF", linewidth=2, legend=:topright)
    xlabel!("x")
    ylabel!("Density")

    # Highlight neighborhood
    neighborhood_xs = filter(x -> abs(x - point) < ε, xs)
    neighborhood_ys = pdf.(dist, neighborhood_xs)

    plot!(neighborhood_xs, neighborhood_ys, fillrange=0, fillalpha=0.3,
          color=:blue, label="ε-neighborhood")

    # Add vertical lines at boundaries
    vline!([point - ε, point + ε], linestyle=:dash, color=:blue,
           label="")
    vline!([point], linestyle=:dash, color=:red, label="Zero-prob point")

    # Compute neighborhood probability
    neighborhood_prob = epsilon_neighborhood(event, ε)

    title!("ε-Neighborhood: P(|X-$point| < $ε) = $(round(neighborhood_prob, digits=4))")

    return p
end

function plot_black_swan_impact(event::BlackSwanEvent; samples::Int=10000)
    dist = event.distribution
    threshold = event.threshold

    # Generate samples
    xs_sample = rand(dist, samples)

    # Plot histogram
    p = histogram(xs_sample, bins=50, alpha=0.6, label="Sampled outcomes",
                  normalize=:probability, legend=:outerbottom)
    xlabel!("Outcome")
    ylabel!("Probability")

    # Add threshold line
    vline!([threshold], linewidth=3, color=:red, linestyle=:dash,
           label="Black swan threshold")

    # Count how many exceed threshold
    beyond_threshold = sum(xs_sample .<= threshold)
    pct = beyond_threshold / samples * 100

    # Annotate
    annotate!(threshold, maximum(ylims()) * 0.9,
              text("  $(beyond_threshold)/$samples = $(round(pct, digits=2))%\n  exceed threshold",
                   :left, 8))

    title!("Black Swan Event: $(round(probability(event) * 100, digits=4))% probability")

    return p
end

end # module
