using DrWatson
@quickactivate "project"

using DataFrames, CSV, Plots, Statistics

df = CSV.read(datadir("beta_scan_all.csv"), DataFrame)

grouped = combine(groupby(df, :beta),
                  :peak => mean => :mean_peak,
                  :final_inf => mean => :mean_final_inf,
                  :final_rec => mean => :mean_final_rec,
                  :deaths => mean => :mean_deaths)

p1 = plot(grouped.beta, grouped.mean_peak,
          label = "Пик эпидемии", marker = :circle, linewidth = 2,
          xlabel = "β", ylabel = "Доля инфицированных")
plot!(p1, grouped.beta, grouped.mean_final_inf,
      label = "Конечная доля инфицированных", marker = :square)

p2 = plot(grouped.beta, grouped.mean_final_rec,
          label = "Доля выздоровевших", marker = :diamond, linewidth = 2,
          xlabel = "β", ylabel = "Доля", legend = :bottomright)

p3 = plot(grouped.beta, grouped.mean_deaths ./ 3000,
          label = "Доля умерших", marker = :x, linewidth = 2,
          xlabel = "β", ylabel = "Доля", legend = :topleft)

plot(p1, p2, p3, layout = (3, 1), size = (600, 800))
savefig(plotsdir("comprehensive_analysis.png"))

println("Сводный график сохранён в plots/comprehensive_analysis.png")
