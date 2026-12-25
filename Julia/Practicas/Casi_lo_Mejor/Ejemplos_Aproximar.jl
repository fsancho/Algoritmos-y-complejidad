#=
Ejemplos_Aproximar.jl — prácticas del capítulo «Casi lo mejor»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La mochila, tan cerca como se quiera
  2. Un suelo mejor para la vuelta
  3. Enfriar poco a poco
  4. Vigilantes: la regla que parece mejor y no lo es
=#

## Preparación
include("../../Librerias/Aproximar.jl")
include("../../Librerias/Exacto.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. La mochila, tan cerca como se quiera
#=
La tabla guarda, para cada valor, el menor peso con el que se consigue. Redondeando los valores, la tabla encoge. El error
que asegura el teorema es épsilon; el que sale suele ser muchísimo menor.
=#
function mochila_por_valor(pesos, valores, cabe)
    V = sum(valores)
    ligero = [0.0; fill(Inf, V)]                               # ligero[v+1]: el menor peso con valor v
    cogido = falses(length(pesos), V + 1)
    for i in eachindex(pesos), v in V:-1:valores[i]
        if ligero[v-valores[i]+1] + pesos[i] < ligero[v+1]
            ligero[v+1] = ligero[v-valores[i]+1] + pesos[i]
            cogido[i, v+1] = true
        end
    end
    v, elegidos = findlast(<=(cabe), ligero) - 1, Int[]
    for i in reverse(eachindex(pesos))
        cogido[i, v+1] && (push!(elegidos, i); v -= valores[i])
    end
    return elegidos, length(pesos) * V
end
n = 40
pesos, valores = rand(1:100, n), rand(1:10_000, n)
cabe = sum(pesos) ÷ 3
exacta, casillas = mochila_por_valor(pesos, valores, cabe)
println("exacta: ", sum(valores[exacta]), "  (", casillas, " casillas)")
for eps in (0.5, 0.1, 0.01)
    K = eps * maximum(valores) / n
    elegidos, estas = mochila_por_valor(pesos, floor.(Int, valores ./ K), cabe)
    @printf("épsilon %.2f: %d (le falta un %.2f %%), con %d casillas\n", eps, sum(valores[elegidos]),
            100 * (1 - sum(valores[elegidos]) / sum(valores[exacta])), estas)
end

## 2. Un suelo mejor para la vuelta
#=
Se aparta una ciudad: las demás se unen con su árbol, y a la apartada llegan dos tramos, que como poco son sus dos más
cortos. Ninguna vuelta mide menos. Es el suelo que usa la pieza del capítulo.
=#
function suelo_apartando(D, c)
    otras = setdiff(axes(D, 1), c)
    return sum(first, arbol_mas_barato(D[otras, otras])) + sum(sort(D[c, otras])[1:2])
end
mapas = [distancias([(rand(), rand()) for _ in 1:11]) for _ in 1:40]
optimo = [mejor_vuelta(D)[1] for D in mapas]
@printf("el árbol llega al %.1f %% de la mejor vuelta; apartando la mejor ciudad, al %.1f %%\n",
        100 * mean(sum(first, arbol_mas_barato(D)) / o for (D, o) in zip(mapas, optimo)),
        100 * mean(maximum(suelo_apartando(D, c) for c in 1:11) / o for (D, o) in zip(mapas, optimo)))

## 3. Enfriar poco a poco
#=
Cambios al azar que se aceptan si mejoran, y a veces también si empeoran: al principio a menudo, al final casi nunca.
Así se sale de los atascos de la búsqueda local. (Se llama temple simulado.)
=#
function templar(D, vuelta; pasos = 300_000, caliente = 0.3, frio = 0.001)
    v, n = copy(vuelta), length(vuelta)
    for k in 1:pasos
        T = caliente * (frio / caliente)^(k / pasos)
        i, j = minmax(rand(1:n), rand(1:n))
        (i == j || (i == 1 && j == n)) && continue
        a, b, c, d = v[mod1(i - 1, n)], v[i], v[j], v[mod1(j + 1, n)]
        sube = D[a, c] + D[b, d] - D[a, b] - D[c, d]
        (sube < 0 || rand() < exp(-sube / T)) && reverse!(v, i, j)
    end
    return v
end
D = distancias([(rand(), rand()) for _ in 1:80])
@printf("desenredada: %.3f    templada: %.3f    templada y desenredada: %.3f\n", lo_que_mide(D, desenredar(D, randperm(80))),
        lo_que_mide(D, templar(D, randperm(80))), lo_que_mide(D, desenredar(D, templar(D, randperm(80)))))

## 4. Vigilantes: la regla que parece mejor y no lo es
#=
Poner cada vez un vigilante en la sala con más pasillos sin vigilar parece más listo que poner dos a ciegas. En museos
corrientes gana. Pero no tiene garantía: hay museos en los que usa tantas veces más de las necesarias como se quiera.
=#
function vigilantes_por_salas(parejas)
    puestos, quedan = Int[], copy(parejas)
    while !isempty(quedan)
        salas = unique(Iterators.flatten(quedan))
        v = argmax(s -> count(p -> s in p, quedan), salas)
        push!(puestos, v)
        filter!(p -> !(v in p), quedan)
    end
    return puestos
end
# un museo hecho para engañarla: k salas buenas, y grupos de salas que las rodean, cada vez con más pasillos
function museo_tramposo(k)
    parejas, sala = Tuple{Int, Int}[], k
    for i in k:-1:2, bloque in 0:k÷i-1
        sala += 1
        append!(parejas, [(sala, bloque * i + j) for j in 1:i])
    end
    return parejas
end
for k in (6, 30, 100)
    m = museo_tramposo(k)
    println("bastan ", k, "; por salas, ", length(vigilantes_por_salas(m)), "; a pares, ", length(vigilantes_a_pares(m)))
end
