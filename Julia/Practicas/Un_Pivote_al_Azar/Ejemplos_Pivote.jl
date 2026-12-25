#=
Ejemplos_Pivote.jl — prácticas del capítulo «Un pivote al azar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La ordenación rápida, en el sitio
  2. La cola de la mala suerte
  3. La mediana de las medianas
  4. Con el cronómetro, contra la mezcla
=#

## Preparación
include("../../Librerias/Pivote.jl")
include("../../Librerias/Ordenar.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. La ordenación rápida, en el sitio
#=
Sin crear listas nuevas: los menores que el pivote se van llevando al principio del trozo. (Los iguales van con los
mayores, así que con muchos repetidos sufre, como se vio en el capítulo.)
=#
function rapido!(l, a = 1, b = length(l))
    a >= b && return l
    k = rand(a:b)
    l[k], l[b] = l[b], l[k]                                    # el pivote, al final
    frontera = a
    for i in a:b-1
        if l[i] < l[b]
            l[i], l[frontera] = l[frontera], l[i]
            frontera += 1
        end
    end
    l[b], l[frontera] = l[frontera], l[b]                      # el pivote, a su sitio
    rapido!(l, a, frontera - 1)
    return rapido!(l, frontera + 1, b)
end
l = rand(10^5)
println("¿ordenada? ", issorted(rapido!(copy(l))))

## 2. La cola de la mala suerte
# ¿con qué frecuencia cuesta un 20, un 50 o un 100 % más que la media?
costes = [veces(c -> rapido(1:200; comparar = c), cmp) for _ in 1:20_000]
for exceso in (0.1, 0.2, 0.3, 0.5, 1.0)
    @printf("más de un %3.0f %% por encima de la media: %.5f\n", 100exceso, mean(costes .> (1 + exceso) * mean(costes)))
end

## 3. La mediana de las medianas
#=
Un pivote elegido sin azar que garantiza un reparto razonable: la mediana de las medianas de grupos de cinco. (No se
cuenta lo que cuesta elegirlo; con todo incluido, el método es lineal, pero con una constante mayor.)
=#
mediana_de_cinco(g) = sort(g)[(length(g) + 1) ÷ 2]
function el_que_ocupa_sin_azar(k, l)
    length(l) <= 5 && return sort(l)[k]
    medianas = [mediana_de_cinco(l[i:min(i + 4, end)]) for i in 1:5:length(l)]
    pivote = el_que_ocupa_sin_azar((length(medianas) + 1) ÷ 2, medianas)
    menores, iguales = filter(<(pivote), l), count(==(pivote), l)
    k <= length(menores) && return el_que_ocupa_sin_azar(k, menores)
    k <= length(menores) + iguales && return pivote
    return el_que_ocupa_sin_azar(k - length(menores) - iguales, filter(>(pivote), l))
end
l = rand(100_001)
println("¿coinciden? ", el_que_ocupa_sin_azar(50_001, l) == median(l))
# a qué altura cae ese pivote (0 = el menor, 1 = el mayor): siempre entre 0.3 y 0.7, más o menos
altura(l) = (m = [mediana_de_cinco(l[i:i+4]) for i in 1:5:length(l)]; mean(l .< median(m)))
println("alturas: ", join(round.(sort([altura(rand(1005)) for _ in 1:8]); digits = 2), "  "))

## 4. Con el cronómetro, contra la mezcla
l = rand(200_000)
rapido!(copy(l)); por_mezcla(l)
@printf("en el sitio: %.3f s    mezcla: %.3f s    sort de Julia: %.3f s\n", minimum(@elapsed(rapido!(copy(l))) for _ in 1:3),
        minimum(@elapsed(por_mezcla(l)) for _ in 1:3), minimum(@elapsed(sort(l)) for _ in 1:3))
