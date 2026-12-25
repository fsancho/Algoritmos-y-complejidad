#=
Ejemplos_Primos.jl — prácticas del capítulo «Dudar un poco»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un mensaje cifrado con dos primos
  2. Encontrar un divisor, también al azar
  3. ¿Cuántos primos hay?
  4. Comparar dos ficheros enormes sin enviarlos
=#

## Preparación
include("../../Librerias/Primos.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Un mensaje cifrado con dos primos
#=
El sistema RSA en su versión de pizarra (la de verdad añade precauciones que aquí faltan: no lo uses para nada serio). Todo
el mundo conoce n y e; solo quien conoce los dos primos puede calcular d.
=#
p, q = primo_al_azar(60)[1], primo_al_azar(60)[1]
n, e = p * q, big(65537)
d = invmod(e, (p - 1) * (q - 1))
a_numero(texto) = parse(BigInt, bytes2hex(codeunits(texto)); base = 16)
a_texto(x) = String(hex2bytes((h = string(x; base = 16); isodd(length(h)) ? "0" * h : h)))
mensaje = "nos vemos en la plaza a las seis"
cifrado = potencia(a_numero(mensaje), e, n)
println("cifrado:    ", cifrado)
println("descifrado: ", a_texto(potencia(cifrado, d, n)))

## 2. Encontrar un divisor, también al azar
#=
Se da un paseo «al azar» x → x² + c entre los restos de n. Si p divide a n, los restos entre p se repiten tras unos √p pasos
(como los cumpleaños), y entonces la diferencia comparte con n el divisor p. Es el método rho de Pollard: mucho mejor que
dividir, y aun así exponencial en las cifras.
=#
function un_divisor(n)
    while true
        c, x, y, g, pasos = rand(1:n-1), big(2), big(2), big(1), 0
        paso(z) = mod(z^2 + c, n)
        while g == 1
            x, y = paso(x), paso(paso(y))
            g = gcd(abs(x - y), n)
            pasos += 1
        end
        g != n && return g, pasos
    end
end
for cifras in (4, 6, 8, 10)
    m = primo_al_azar(cifras)[1] * primo_al_azar(cifras)[1]
    t = @elapsed (g, pasos) = un_divisor(m)
    @printf("%d = %d · %d   (%d pasos, %.2f s)\n", m, g, m ÷ g, pasos, t)
end

## 3. ¿Cuántos primos hay?
#=
Cerca de n, la proporción de primos es 1 / ln(n). Se comprueba con números de muchas cifras, donde nadie los ha contado
uno a uno.
=#
for cifras in (5, 10, 20, 40)
    parte = mean(parece_primo(rand(big(10)^(cifras-1):big(10)^cifras)) for _ in 1:20_000)
    @printf("%2d cifras: uno de cada %5.1f    (ln 10 · cifras = %.1f)\n", cifras, 1 / parte, log(10) * cifras)
end

## 4. Comparar dos ficheros enormes sin enviarlos
#=
Dos copias de un mismo archivo en dos ciudades. En vez de enviarlo entero, se elige un primo al azar y se envía solo el
resto del archivo (visto como un número) entre ese primo: unas pocas cifras. Si son distintos, casi seguro que se nota.
=#
resto(datos, p) = foldl((r, b) -> (256r + b) % p, datos; init = 0)
archivo = rand(UInt8, 2_000_000)
copia = copy(archivo)
copia[1_234_567] ⊻= 0x01                                    # un solo bit distinto
descubiertas = 0
for _ in 1:20
    divisor = Int(primo_al_azar(12; rondas = 10)[1])
    global descubiertas += resto(archivo, divisor) != resto(copia, divisor)
end
println("de 20 comprobaciones, descubren la diferencia ", descubiertas, ", enviando 24 cifras en vez de 2 MB")
