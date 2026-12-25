#=
Ejemplos_Arboles.jl — prácticas del capítulo «Unir todos los pueblos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. El método de Borůvka: todos a la vez
  2. Laberintos con Kruskal
  3. ¿Cuánto mide el árbol de muchos puntos al azar?
  4. Dos postes para cuatro pueblos
=#

## Preparación
include("../../Librerias/Arboles.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. El método de Borůvka: todos a la vez
#=
En cada ronda, cada grupo elige su tramo de salida más barato, y se ponen todos. El número de grupos baja al menos a la
mitad, así que bastan log₂ n rondas. Es el más antiguo de los tres, y el que mejor se reparte entre muchos ordenadores.
=#
function boruvka(n, tramos)
    jefe, talla, elegidos, rondas = collect(1:n), ones(Int, n), similar(tramos, 0), 0
    while length(elegidos) < n - 1
        mejor = Dict{Int, eltype(tramos)}()
        for t in tramos
            a, b = raiz!(jefe, t[2]), raiz!(jefe, t[3])
            a == b && continue
            for g in (a, b)
                (!haskey(mejor, g) || t < mejor[g]) && (mejor[g] = t)
            end
        end
        foreach(t -> unir!(jefe, talla, t[2], t[3]) && push!(elegidos, t), values(mejor))
        rondas += 1
    end
    return elegidos, rondas
end
puntos = [(rand(), rand()) for _ in 1:500]
tramos = tramos_entre(puntos)
b, rondas = boruvka(500, tramos)
println("¿el mismo coste? ", sum(first, b) ≈ sum(first, kruskal(500, tramos)), ", en ", rondas, " rondas")

## 2. Laberintos con Kruskal
#=
Las casillas son los pueblos, y cada tramo, una pared que se tira. Con precios al azar sale un laberinto en el que se
puede ir de cualquier casilla a cualquier otra, y de una sola manera.
=#
F, C = 9, 24
casilla(f, c) = (f - 1) * C + c
paredes = [[(rand(), casilla(f, c), casilla(f, c + 1)) for f in 1:F for c in 1:C-1];
           [(rand(), casilla(f, c), casilla(f + 1, c)) for f in 1:F-1 for c in 1:C]]
abiertas = Set((a, b) for (_, a, b) in kruskal(F * C, paredes))
println("┌", "──"^C, "┐")
for f in 1:F
    println("│", join((c < C && (casilla(f, c), casilla(f, c + 1)) in abiertas) ? "  " : c < C ? " │" : "  " for c in 1:C), "│")
    f < F && println("│", join((casilla(f, c), casilla(f + 1, c)) in abiertas ? "  " : "──" for c in 1:C), "│")
end
println("└", "──"^C, "┘")

## 3. ¿Cuánto mide el árbol de muchos puntos al azar?
# En un cuadrado de lado 1, crece como la RAÍZ del número de puntos: con cuatro veces más pueblos, el doble de cable.
for n in (50, 200, 800)
    medio = mean(sum(first, kruskal(n, tramos_entre([(rand(), rand()) for _ in 1:n]))) for _ in 1:10)
    @printf("%4d puntos: %6.2f    entre √n: %.3f\n", n, medio, medio / sqrt(n))
end

## 4. Dos postes para cuatro pueblos
esquinas = [(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (1.0, 1.0)]
largo(postes) = sum(first, kruskal(4 + length(postes), tramos_entre([esquinas; postes])))
postes = [(0.3, 0.5), (0.7, 0.5)]
paso = 0.1
while paso > 1e-6                                              # se mueven un poco los postes, mientras mejore
    vecinos = [[p .+ paso .* (dx, dy), q .+ paso .* (ex, ey)] for p in postes[1:1] for q in postes[2:2]
               for dx in -1:1 for dy in -1:1 for ex in -1:1 for ey in -1:1]
    mejor = argmin(largo, vecinos)
    largo(mejor) < largo(postes) - 1e-12 ? (global postes = mejor) : (global paso /= 2)
end
@printf("sin postes %.4f, con uno %.4f, con dos %.4f (1 + √3 = %.4f)\n", largo([]), largo([(0.5, 0.5)]), largo(postes), 1 + sqrt(3))
