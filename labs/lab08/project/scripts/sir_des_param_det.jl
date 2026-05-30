using DrWatson
@quickactivate "project"
include(srcdir("sir_model_det.jl"))
using Random, StatsPlots, BenchmarkTools

# Параметры модели
tmax = 40.0
c = 10.
γ = 0.25
u0 = [990, 10, 0] # S, I, R
betas = [0.03, 0.05, 0.07] 

Random.seed!(1234)

results = Dict()

for β in betas
    p = [β, c, γ]
    model = MakeSIRModel(u0, p)
    activate(model)
    sir_run(model, tmax)
    data = out(model)
    results[β] = data
    
    # Построение графика для текущего β
    plot(data.t, [data.S data.I data.R],
         label = ["S" "I" "R"],
         xlabel = "Время",
         ylabel = "Численность",
         title = "SIR модель, β = $β")
    savefig("plots/sir_beta_det_$β.png")
end
