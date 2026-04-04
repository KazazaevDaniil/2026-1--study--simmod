using DrWatson
@quickactivate "project"

using BlackBoxOptim, Random, Statistics
include(srcdir("sir_model.jl"))

function cost_multi(x)
    β_und = x[1]
    detection_time = round(Int, x[2])
    death_rate = x[3]

    replicates = 5
    peak_vals = Float64[]
    death_vals = Int[]

    for rep in 1:replicates
        model = initialize_sir(;
            Ns = [1000, 1000, 1000],
            β_und = fill(β_und, 3),
            β_det = fill(β_und / 10, 3),
            infection_period = 14,
            detection_time = detection_time,
            death_rate = death_rate,
            reinfection_probability = 0.1,
            Is = [0, 0, 1],
            seed = 42 + rep,
        )
        peak = 0.0
        for step in 1:100
            Agents.step!(model, 1)
            frac = infected_count(model) / nagents(model)
            if frac > peak
                peak = frac
            end
        end
        push!(peak_vals, peak)
        push!(death_vals, sum(model.Ns) - nagents(model))
    end
    return (mean(peak_vals), mean(death_vals) / 3000)
end

result = bboptimize(
    cost_multi;
    Method = :borg_moea,
    FitnessScheme = ParetoFitnessScheme{2}(is_minimizing = true),
    SearchRange = [(0.1, 1.0),   # β_und
                   (3.0, 14.0),  # detection_time
                   (0.01, 0.1)], # death_rate
    NumDimensions = 3,
    MaxTime = 120,
    TraceMode = :compact
)

best = best_candidate(result)
fitness = best_fitness(result)

println("Оптимальные параметры:")
println("β_und = $(best[1])")
println("Время выявления = $(round(Int, best[2])) дней")
println("Смертность = $(best[3])")
println("Достигнутые показатели:")
println("Пик заболеваемости: $(fitness[1])")
println("Доля умерших: $(fitness[2])")

using JLD2
save(datadir("optimization_result.jld2"), Dict("best" => best, "fitness" => fitness))
