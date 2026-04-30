using DrWatson
@quickactivate "project"

using DataFrames, CSV, Plots

df_det = CSV.read(datadir("sir_det.csv"), DataFrame)
df_stoch = CSV.read(datadir("sir_stoch.csv"), DataFrame)
df_scan = CSV.read(datadir("sir_scan.csv"), DataFrame)

max_time_det = maximum(df_det.time)
df_stoch_cut = filter(row -> row.time <= max_time_det, df_stoch)

p1 = plot(
    df_det.time, df_det.I, label = "Deterministic I", linewidth = 2, title = "Comparison",
    xlabel = "Time", ylabel = "Infected"
)
plot!(p1, df_stoch_cut.time, df_stoch_cut.I, label = "Stochastic I", linewidth = 2, linestyle = :dash)
savefig(plotsdir("comparison.png"))

p2 = plot(
    df_scan.β, df_scan.peak_I, marker = :circle, linewidth = 2,
    xlabel = "β", ylabel = "Peak I", title = "Sensitivity"
)
savefig(plotsdir("sensitivity.png"))

println("Отчётные графики сохранены в plots/")
