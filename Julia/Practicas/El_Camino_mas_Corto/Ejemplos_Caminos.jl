#=
Ejemplos_Caminos.jl — prácticas del capítulo «El camino más corto»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un laberinto y su salida
  2. De una palabra a otra, cambiando una letra
  3. Las dos jarras de agua
  4. Con montículo o sin él
=#

## Preparación
include("../../Librerias/Caminos.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Un laberinto y su salida
plano = ["█████████████████████",
         "S   █     █         █",
         "███ █ ███ █ ███████ █",
         "█   █ █   █ █     █ █",
         "█ ███ █ ███ █ ███ █ █",
         "█     █     █ █   █ █",
         "███████ █████ █ ███ █",
         "█       █     █     █",
         "█ ███████ █████████ █",
         "█                   T",
         "█████████████████████"]
M = permutedims(reduce(hcat, collect.(plano)))
F, C = size(M)
lugar(f, c) = (f - 1) * C + c
libres = [(f, c) for f in 1:F for c in 1:C if M[f, c] != '█']
tramos = [(lugar(f, c), lugar(f + df, c + dc), 1) for (f, c) in libres for (df, dc) in ((0, 1), (1, 0))
          if f + df <= F && c + dc <= C && M[f+df, c+dc] != '█']
red = red_con(F * C, tramos)
salida, llegada = (lugar(Tuple(findfirst(==(x), M))...) for x in ('S', 'T'))
pasos, previo = por_capas(red, salida)
dibujo = copy(M)
for u in camino(previo, llegada)[2:end-1]
    dibujo[(u-1)÷C+1, (u-1)%C+1] = '·'
end
foreach(f -> println(join(f)), eachrow(dibujo))
println("la salida está a ", pasos[llegada], " pasos")

## 2. De una palabra a otra, cambiando una letra
# Los lugares son palabras; hay un tramo entre las que se diferencian en una sola letra.
palabras = split("gato gata rata rato pato pata bata bota boca roca rosa cosa casa cara cama capa copa cola bola mola " *
                 "mora moro toro tono mono pelo pera perro cera para pala sala saga vaga vaca")
una_letra(a, b) = length(a) == length(b) && count(collect(a) .!= collect(b)) == 1
n = length(palabras)
red = red_con(n, [(i, j, 1) for i in 1:n for j in i+1:n if una_letra(palabras[i], palabras[j])])
i, j = findfirst(==("gato"), palabras), findfirst(==("toro"), palabras)
println(join(palabras[camino(por_capas(red, i)[2], j)], " → "))

## 3. Las dos jarras de agua
#=
Una jarra de 5 litros, otra de 3, y hay que dejar 4 exactos en la grande. Los lugares son lo que hay en cada jarra; los
tramos, llenar, vaciar o pasar de una a otra. No hace falta construir la red entera: se va descubriendo.
=#
function jarras(A, B, meta)
    previo, cola = Dict((0, 0) => (0, 0)), [(0, 0)]
    for (a, b) in cola
        if a == meta
            ruta = [(a, b)]
            while ruta[1] != (0, 0)
                pushfirst!(ruta, previo[ruta[1]])
            end
            return ruta
        end
        p, q = min(a, B - b), min(b, A - a)
        for e in ((A, b), (a, B), (0, b), (a, 0), (a - p, b + p), (a + q, b - q))
            haskey(previo, e) || (previo[e] = (a, b); push!(cola, e))
        end
    end
    return nothing
end
println(join(jarras(5, 3, 4), " → "))

## 4. Con montículo o sin él
#=
Sin montículo hay que recorrer todos los lugares para encontrar el más cercano: n² en total. En una red con pocos tramos
se nota muchísimo; si casi todos los lugares están unidos entre sí, al revés, el montículo sobra.
=#
function dijkstra_sencillo(red, salida)
    dist, cerrado = fill(Inf, length(red)), falses(length(red))
    dist[salida] = 0
    for _ in eachindex(red)
        u = argmin(v -> cerrado[v] ? Inf : dist[v], eachindex(red))
        cerrado[u] = true
        for (v, c) in red[u]
            dist[v] = min(dist[v], dist[u] + c)
        end
    end
    return dist
end
pocos = cuadricula(60, 60, () -> rand(1:9))
muchos = red_con(700, [(i, j, rand(1:1000)) for i in 1:700 for j in i+1:700])
for (nombre, red) in ("pocos tramos" => pocos, "todos con todos" => muchos)
    dijkstra(red, 1); dijkstra_sencillo(red, 1)
    @printf("%-16s con montículo %7.2f ms    sin él %7.2f ms\n", nombre,
            1000 * minimum(@elapsed(dijkstra(red, 1)) for _ in 1:5), 1000 * minimum(@elapsed(dijkstra_sencillo(red, 1)) for _ in 1:5))
end
