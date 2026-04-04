# # Базовый эксперимент: один прогон модели SIR
# 
# Запускается один симуляционный прогон с параметрами по умолчанию.
# Сохраняется динамика численности S, I, R и строится график.

using DrWatson
@quickactivate "projec"

using Agents, DataFrames, Plots
using JLD2

include(srcdir("sir_model.jl"))

# ## Параметры эксперимента
params = Dict(
  :Ns => [1000, 1000, 1000],
  :β_und => [0.5, 0.5, 0.5],
  :β_det => [0.05, 0.05, 0.05],
  :infection_period => 14,
  :detection_time => 7,
  :death_rate => 0.02,
  :reinfection_probability => 0.1,
  :Is => [0, 0, 1],
  :seed => 42,
  :n_steps => 100,
)

# Инициализация модели
model = initialize_sir(; params...)

# ## Подготовка массивов для хранения данных
times = Int[]
S_vals = Int[]
I_vals = Int[]
R_vals = Int[]
total_vals = Int[]

# Запуск симуляции вручную
for step = 1:params[:n_steps]
	Agents.step!(model, 1)
	push!(times, step)
	push!(S_vals, susceptible_count(model))
	push!(I_vals, infected_count(model))
	push!(R_vals, recovered_count(model))
	push!(total_vals, total_count(model))
end

# ## Сохранение данных
agent_df = DataFrame(time = times, susceptible = S_vals, infected = I_vals, recovered = R_vals)
model_df = DataFrame(time = times, total = total_vals)

# ## Визуализация
plot(
  agent_df.time,
  agent_df.susceptible,
  label = "Восприимчивые",
  xlabel = "Дни",
  ylabel = "Количество",
)
plot!(agent_df.time, agent_df.infected, label = "Инфицированные")
plot!(agent_df.time, agent_df.recovered, label = "Выздоровевшие")
plot!(agent_df.time, model_df.total, label = "Всего (включая умерших)", linestyle = :dash)
savefig(plotsdir("sir_basic_dynamics.png"))

# Сохранение данных
@save datadir("sir_basic_agent.jld2") agent_df
@save datadir("sir_basic_model.jld2") model_df

y = 1 / params[:infection_period]
β_eff = params[:β_und][1]  # берём значение для первого города
R0 = β_eff / y

println("ТеSоретическое R0 = ", round(R0, digits=2))
if R0 > 1
    println("Прогноз: эпидемия будет расти")
else
    println("Прогноз: эпидемия затухнет")
end

# Проверка: действительно ли пик I > 5% популяции?
peak_fraction = maximum(I_vals) / sum(params[:Ns])
println("Наблюдаемый пик: ", round(peak_fraction*100, digits=1), "%")
