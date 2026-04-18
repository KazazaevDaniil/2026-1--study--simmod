using DrWatson
@quickactivate "project"
include(srcdir("DiningPhilosophers.jl"))
using .DiningPhilosophers
using Random, Plots

# Параметры
Ns = [3, 4, 5, 6]
tmax = 50.0

for N in Ns
    net, u0, _ = build_classical_network(N)
    df = simulate_stochastic(net, u0, tmax)
    
    dead = detect_deadlock(df, net)
    println("N = $N: Deadlock = $dead")
    
    # Строим график (четыре панели: Think, Hungry, Eat, Fork)
    p = plot_marking_evolution(df, N)
    savefig(plotsdir("classic_N$(N).png"))
    println("   Сохранён график: plots/classic_N$(N).png")
end

println("Готово!")
