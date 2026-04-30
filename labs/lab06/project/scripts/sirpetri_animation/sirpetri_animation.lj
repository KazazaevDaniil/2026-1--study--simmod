using DrWatson
@quickactivate "project"

include(srcdir("SIRPetri.jl"))
using .SIRPetri
using Plots

β = 0.3
γ = 0.1
tmax = 100.0
saveat = 0.2

net, u0, _ = build_sir_network(β, γ)
df = simulate_deterministic(net, u0, (0.0, tmax), saveat = saveat, rates = [β, γ])

# Анимация с плавными линиями
anim = @animate for i in 1:length(df.time)
    plot(df.time[1:i], df.S[1:i], label = "S", linewidth = 2,
         xlims = (0, tmax), ylims = (0, 1050), legend = :topright)
    plot!(df.time[1:i], df.I[1:i], label = "I", linewidth = 2)
    plot!(df.time[1:i], df.R[1:i], label = "R", linewidth = 2)
    title!("Time = $(round(df.time[i], digits=1))")
    xlabel!("Time")
    ylabel!("Population")
end

gif(anim, plotsdir("sir_animation.gif"), fps = 20)
println("Анимация сохранена: $(plotsdir("sir_animation.gif"))")
