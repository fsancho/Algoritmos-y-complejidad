#=
Ejemplos_Certificados.jl — prácticas del capítulo «Fácil de comprobar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un comprobador de sudokus, y un buscador
  2. ¿Cuántos repartos justos se espera que haya?
  3. Repartir bien, aunque no perfecto: las diferencias
  4. Una firma de juguete
=#

## Preparación
include("../../Librerias/Certificados.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Un comprobador de sudokus, y un buscador
# El comprobador son tres líneas. El buscador prueba y vuelve atrás; con este sudoku, unas decenas de miles de pruebas.
zona(f, c) = ((f - 1) ÷ 3 * 3 + 1:(f - 1) ÷ 3 * 3 + 3, (c - 1) ÷ 3 * 3 + 1:(c - 1) ÷ 3 * 3 + 3)
bien(S) = all(i -> sort(S[i, :]) == 1:9 && sort(S[:, i]) == 1:9, 1:9) && all(sort(vec(S[zona(f, c)...])) == 1:9 for f in 1:3:9, c in 1:3:9)
function resolver!(S, pruebas = Ref(0))
    hueco = findfirst(==(0), S)
    hueco === nothing && return pruebas[]
    f, c = Tuple(hueco)
    for d in 1:9
        (d in S[f, :] || d in S[:, c] || d in S[zona(f, c)...]) && continue
        S[f, c] = d
        pruebas[] += 1
        resolver!(S, pruebas) !== nothing && return pruebas[]
    end
    S[f, c] = 0
    return nothing
end
texto = "530070000600195000098000060800060003400803001700020006060000280000419005000080079"
S = permutedims(reshape(parse.(Int, collect(texto)), 9, 9))
println("pruebas: ", resolver!(S), "    ¿está bien? ", bien(S))
foreach(f -> println(join(f, " ")), eachrow(S))

## 2. ¿Cuántos repartos justos se espera que haya?
#=
Hay 2ⁿ⁻¹ repartos y sus sumas se amontonan alrededor de la mitad. Con valores hasta M, el número de los justos es del orden
de 2ⁿ / (M√n): muchos si 2ⁿ es mucho mayor que M, y casi seguro ninguno si es mucho menor. En medio están los difíciles.
=#
function cuantos_justos(v)
    s = sum(v)
    isodd(s) && return 0.0
    P = zeros(s ÷ 2 + 1)
    P[1] = 1
    for x in v, k in length(P):-1:x+1
        P[k] += P[k-x]
    end
    return P[end] / 2
end
println("objetos   probabilidad de que haya reparto (valores hasta 1000)")
for n in 6:2:16
    pares = filter(v -> iseven(sum(v)), [rand(1:1000, n) for _ in 1:600])          # (con suma impar es imposible)
    @printf("%7d   %.2f\n", n, mean(v -> cuantos_justos(v) > 0, pares))
end

## 3. Repartir bien, aunque no perfecto: las diferencias
#=
Una idea de 1982: los dos objetos mayores, a lados distintos; en su lugar se deja su DIFERENCIA, y se repite. Lo que
queda al final es la diferencia del reparto. No siempre es la menor, pero es minúscula, y cuesta n log n.
=#
function por_diferencias(v)
    v = sort(v)
    while length(v) > 1
        a, b = pop!(v), pop!(v)
        insert!(v, searchsortedfirst(v, a - b), a - b)
    end
    return v[1]
end
function avaro(v)                                              # cada uno, a quien menos tenga
    a = b = 0
    foreach(x -> a <= b ? (a += x) : (b += x), sort(v; rev = true))
    return abs(a - b)
end
for n in (20, 100, 1000)
    v = rand(1:10^9, n)
    @printf("%4d objetos de hasta mil millones: diferencia, %d (dando a quien menos tiene: %d)\n", n, por_diferencias(v), avaro(v))
end

## 4. Una firma de juguete
#=
p y q son secretos; n = p·q es público. Quien conoce p y q puede calcular d y firmar; cualquiera comprueba con n y e.
(Con estos números se rompe en un instante: los de verdad tienen más de 600 cifras.)
=#
p, q, e = big(1_000_003), big(1_000_033), big(65_537)
n = p * q
d = invmod(e, (p - 1) * (q - 1))
mensaje = big(123_456_789)
firma = powermod(mensaje, d, n)
println("firma: ", firma, "    ¿es suya? ", powermod(firma, e, n) == mensaje)
divisor = first(k for k in 3:2:10^7 if n % k == 0)
println("sin conocer p y q hubo que probar ", divisor ÷ 2, " divisores para falsificarla")
