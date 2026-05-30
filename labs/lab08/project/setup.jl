#!/usr/bin/env julia
using Pkg
Pkg.activate(".")
packages = [
    "DrWatson",
    "DifferentialEquations",
    "Plots",
    "Literate",
    "DataFrames",
    "JLD2"
]
Pkg.add(packages)
println("Все пакеты установлены.")
