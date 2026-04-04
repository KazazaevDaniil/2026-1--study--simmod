using DrWatson, Agents, DataFrames, Plots
include(srcdir("sir_model.jl"))

# Параметры с разной заразностью по городам
params = Dict(
    :Ns => [1000, 1000, 1000],
    :β_und => [0.8, 0.3, 0.1],   # разная заразность
    :β_det => [0.08, 0.03, 0.01],
    :infection_period => 14,
    :detection_time => 7,
    :death_rate => 0.02,
    :reinfection_probability => 0.1,
    :Is => [1, 0, 0],   # инфекция только в первом городе
    :seed => 42,
    :n_steps => 100,
)

model = initialize_sir(; params...)

# Хранилище для данных по городам
city_data = [DataFrame(time=Int[], infected=Int[]) for _ in 1:3]

for step in 1:params[:n_steps]
    Agents.step!(model, 1)
    for city in 1:3
        agents_in_city = [a for a in allagents(model) if a.pos == city]
        infected = count(a.status == :I for a in agents_in_city)
        push!(city_data[city], (step, infected))
    end
end

# Построение графиков
p = plot()
for city in 1:3
    plot!(p, city_data[city].time, city_data[city].infected,
          label="Город $city, β=$(params[:β_und][city])", linewidth=2)
end
xlabel!(p, "Дни")
ylabel!(p, "Инфицированные")
title!(p, "Влияние гетерогенности β")
savefig(plotsdir("heterogeneity.png"))
