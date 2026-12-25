#=
Ejemplos_Multiplicar.jl — prácticas del capítulo «Multiplicar con menos»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Qué método usa Julia con los números grandes
  2. Dónde dejar de partir
  3. El trabajo de cada nivel, dibujado
  4. El Fibonacci un millón, en un instante
=#

## Preparación
include("../../Librerias/Multiplicar.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Qué método usa Julia con los números grandes
#=
Los BigInt de Julia los multiplica la biblioteca GMP. Con la prueba del doble se ve su exponente: empieza cerca del de la
escuela, pasa por el de Karatsuba y acaba cerca de 1. Usa un método distinto para cada tamaño.
=#
al_azar(cifras) = parse(BigInt, String(rand('1':'9', cifras)))
function tiempo(cifras)
    a, b = al_azar(cifras), al_azar(cifras)
    vueltas = max(1, 2_000_000 ÷ cifras)
    return minimum(@elapsed(for _ in 1:vueltas; a * b; end) for _ in 1:5) / vueltas
end
tamanos = 250 .* 2 .^ (0:9)
tiempos = tiempo.(tamanos)
for k in 2:length(tamanos)
    @printf("de %6d a %6d cifras: exponente %.2f\n", tamanos[k-1], tamanos[k], log2(tiempos[k] / tiempos[k-1]))
end

## 2. Dónde dejar de partir
a, b = rand(1:9, 2048), rand(1:9, 2048)
karatsuba(a, b; hasta = 32)
umbrales = 2 .^ (1:10)
ms = [1000 * minimum(@elapsed(karatsuba(a, b; hasta = h)) for _ in 1:5) for h in umbrales]
println("el mejor umbral en este ordenador: ", umbrales[argmin(ms)], " cifras")
plot(umbrales, ms; xscale = :log2, marker = :circle, label = "Karatsuba", xlabel = "cifras a las que se deja de partir", ylabel = "ms")
hline!([1000 * minimum(@elapsed(de_escuela(a, b)) for _ in 1:5)]; label = "escuela")

## 3. El trabajo de cada nivel, dibujado
#=
T(n) = a·T(n/2) + n: con a = 1 manda el primer nivel; con a = 2 todos cuestan igual; con a = 3 manda el último.
=#
n = 256
graficas = [bar(0:8, [a^k * (n / 2^k) for k in 0:8]; label = "", title = "a = $a", xlabel = "nivel", ylabel = "trabajo") for a in 1:3]
plot(graficas...; layout = (1, 3), size = (900, 260))

## 4. El Fibonacci un millón, en un instante
#=
[1 1; 1 0]ⁿ tiene en una esquina el n-ésimo número de Fibonacci. Con la potencia rápida son unos 30 productos de
matrices, aunque de números cada vez más largos.
=#
function potencia_rapida(M, n)
    n == 1 && return M
    mitad = potencia_rapida(M, n ÷ 2)
    return iseven(n) ? mitad * mitad : mitad * mitad * M
end
fibonacci(n) = potencia_rapida(big.([1 1; 1 0]), n)[1, 2]
println("los primeros: ", join(fibonacci.(1:12), ", "))
t = @elapsed f = fibonacci(1_000_000)
println("el millón tiene ", ndigits(f), " cifras, y ha tardado ", round(t; digits = 2), " s")
