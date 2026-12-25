# SPDX-License-Identifier: MPL-2.0
# Copyright (c) 2026 Jonathan D.A. Jewell <j.d.a.jewell@open.ac.uk>

ENV["GKSwstype"] = "100"  # draw without a display

@testset "Plotting" begin
    event = ContinuousZeroProbEvent(Normal(0, 1), 0.5)

    # Before Plots is loaded, the error says what to do
    if Base.get_extension(ZeroProb, :ZeroProbPlotsExt) === nothing
        @test_throws "using Plots" plot_zero_probability(event)
    end

    @eval using Plots
    @test Base.get_extension(ZeroProb, :ZeroProbPlotsExt) !== nothing

    calls = [
        "plot_zero_probability" => () -> plot_zero_probability(event),
        "plot_continuum_paradox" => () -> plot_continuum_paradox(Normal(0, 1); num_points=20),
        "plot_density_vs_probability" => () -> plot_density_vs_probability(event; ε_max=2.0),
        "plot_epsilon_neighborhood" => () -> plot_epsilon_neighborhood(event; ε=0.5),
        "plot_black_swan_impact" => () -> plot_black_swan_impact(MarketCrashEvent(); samples=1000),
    ]
    for (name, call) in calls
        @testset "$name" begin
            p = Base.invokelatest(call)
            @test p isa Plots.Plot
            @test !isempty(p.series_list)
            mktempdir() do dir
                file = joinpath(dir, "plot.png")
                Base.invokelatest(Plots.savefig, p, file)
                @test filesize(file) > 0
            end
        end
    end

    @test_throws ArgumentError Base.invokelatest(plot_zero_probability, "not an event")
end
