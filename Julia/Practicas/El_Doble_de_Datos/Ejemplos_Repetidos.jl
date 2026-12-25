#=
Ejemplos_Repetidos.jl — prácticas del capítulo «El doble de datos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Adivinar el coste de una función que no conoces
  2. El bucle engañoso
  3. Cuántas veces cambia el récord
  4. La escalera, dibujada
=#

## Preparación
include("../../Librerias/Repetidos.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Adivinar el coste de una función que no conoces
#=
La prueba del doble, con un cronómetro. Pruébala con funciones de Julia: ¿cómo crecen sort, sum, el producto de matrices
o «in» en una lista? El exponente medido baila un poco: la memoria y la compilación también cuentan.
=#
function prueba_del_doble(f, datos, tamanos)
    f(datos(tamanos[1]))                                       # para que compile
    tiempos = [minimum(@elapsed(f(x)) for _ in 1:5) for x in datos.(tamanos)]
    return round.(log2.(tiempos[2:end] ./ tiempos[1:end-1]); digits = 2)
end
println("sum:                 ", prueba_del_doble(sum, n -> rand(n), 10^6 .* (1, 2, 4, 8)))
println("sort:                ", prueba_del_doble(sort, n -> rand(n), 10^5 .* (1, 2, 4, 8)))
println("matriz por matriz:   ", prueba_del_doble(A -> A * A, n -> rand(n, n), (200, 400, 800)))

## 2. El bucle engañoso
vueltas(n) = sum(n ÷ i for i in 1:n)
for n in (1000, 2000, 4000, 8000)
    @printf("%6d  vueltas: %7d   al doblar: × %.2f   n·ln(n) = %.0f\n", n, vueltas(n), vueltas(2n) / vueltas(n), n * log(n))
end

## 3. Cuántas veces cambia el récord
#=
Buscar el máximo cuesta siempre n − 1 comparaciones. Pero ¿cuántas veces se CAMBIA el máximo que se recuerda? En el peor
caso, n. En una lista desordenada, muchísimas menos: es una suma 1 + 1/2 + 1/3 + …
=#
function records(lista)
    maximo, cambios = -Inf, 0
    for x in lista
        x > maximo && ((maximo, cambios) = (x, cambios + 1))
    end
    return cambios
end
for n in (10, 100, 1000, 10_000)
    media = mean(records(randperm(n)) for _ in 1:2000)
    @printf("n = %5d   récords, de media: %5.2f   1 + 1/2 + … + 1/n = %5.2f\n", n, media, sum(1 / k for k in 1:n))
end

## 4. La escalera, dibujada
n = 1:60
plot(n, log2.(n) .+ 1; label = "log₂ n", yscale = :log10, ylims = (1, 1e12), xlabel = "n", linewidth = 2, legend = :topleft)
for (nombre, f) in ("n" => identity, "n²" => (x -> x^2), "n³" => (x -> x^3), "2ⁿ" => (x -> 2.0^x))
    plot!(n, f.(n); label = nombre, linewidth = 2)
end
plot!()
