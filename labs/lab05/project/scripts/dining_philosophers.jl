# # Моделирование задачи «Обедающие философы» с помощью сетей Петри
# 
# **Цель:** сравнить классическую сеть Петри, при которой возможена блокировка, и сеть с арбитром, который предотвращает блокировку
#  для задачи N философов.
# 
# ## Инициализация проекта и загрузка пакетов
using DrWatson
@quickactivate "project"

# Подключаем модуль с определением сетей Петри и функций симуляции
include(srcdir("DiningPhilosophers.jl"))
using .DiningPhilosophers
using DataFrames, CSV, Plots

# ## Параметры эксперимента
# Количество философов.
N = 5
# Максимальное время симуляции.
tmax = 50.0

# ## Эксперимент 1: Классическая сеть
println("=== Классическая сеть (без арбитра) ===")

# Строим сеть Петри для N философов.
net_classic, u0_classic, _ = build_classical_network(N)

# Стохастическая симуляция.
df_classic = simulate_stochastic(net_classic, u0_classic, tmax)

# Сохраняем историю маркировок в CSV.
CSV.write(datadir("dining_classic.csv"), df_classic)

# Проверяем, возник ли deadlock в конечном состоянии.
dead = detect_deadlock(df_classic, net_classic)
println("Deadlock обнаружен: $dead")

# Строим графики эволюции маркировки (4 панели: Think, Hungry, Eat, Fork).
plot_classic = plot_marking_evolution(df_classic, N)
savefig(plotsdir("classic_simulation.png"))

# ## Эксперимент 2: Сеть с арбитром
println("\n=== Сеть с арбитром ===")

# Строим сеть с арбитром.
net_arb, u0_arb, _ = build_arbiter_network(N)

# Симуляция.
df_arb = simulate_stochastic(net_arb, u0_arb, tmax)

# Сохранение данных.
CSV.write(datadir("dining_arbiter.csv"), df_arb)

# Проверка deadlock.
dead_arb = detect_deadlock(df_arb, net_arb)
println("Deadlock обнаружен: $dead_arb")

# Визуализация.
plot_arb = plot_marking_evolution(df_arb, N)
savefig(plotsdir("arbiter_simulation.png"))
