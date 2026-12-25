#=
Ejemplos_Dispersion.jl — prácticas del capítulo «Encontrar sin buscar»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Una tabla que crece sola
  2. ¿Cómo de lleno está el cajón más lleno?
  3. Una función que parece buena y no lo es
  4. El filtro que a veces dice sí cuando es no
=#

## Preparación
include("../../Librerias/Dispersion.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Una tabla que crece sola
# Se amplía cuando hay tantas claves como cajones: la búsqueda sigue costando comparación y media, con 10 o con 100 000.
function llenar(claves)
    t = Tabla(1, universal(1))
    for x in claves
        meter!(t, x)
        t.cuantos == length(t.cajones) && (t = ampliar(t))
    end
    return t
end
for n in (10, 1000, 100_000)
    claves = randperm(10^7)[1:n]
    t = llenar(claves)
    @printf("%7d claves, %7d cajones: %.2f comparaciones de media, y %d en el cajón más lleno\n", n, length(t.cajones),
            mean(veces(ig -> esta(t, x; igual = ig), ==) for x in claves), el_mas_lleno(t))
end

## 2. ¿Cómo de lleno está el cajón más lleno?
#=
Con tantas claves como cajones, la media es una por cajón; el más lleno tiene unas cuantas más, pero crece muy despacio.
Y si cada clave mira DOS cajones y va al menos lleno, crece todavía menos: mirar dos veces ayuda muchísimo.
=#
function reparto(n; opciones)
    cajones = zeros(Int, n)
    for _ in 1:n
        candidatos = rand(1:n, opciones)
        cajones[argmin(c -> cajones[c], candidatos)] += 1
    end
    return maximum(cajones)
end
for n in 10 .^ (2:6)
    @printf("%8d claves: el más lleno, %d; eligiendo entre dos, %d\n", n, reparto(n; opciones = 1), reparto(n; opciones = 2))
end

## 3. Una función que parece buena y no lo es
#=
Sumar los códigos de las letras de una palabra. Las palabras se parecen, sus sumas también, y además los anagramas
colisionan siempre. Multiplicar por un número antes de sumar cada letra lo arregla.
=#
suma_de_letras(p) = sum(Int, p)
con_posicion(p) = foldl((r, c) -> (31 * r + Int(c)) % PRIMO, p; init = 7)
silabas = [c * v for c in ["b", "c", "d", "l", "m", "n", "p", "r", "s", "t"] for v in ["a", "e", "i", "o", "u"]]
palabras = [a * b * c for a in silabas for b in silabas[1:20] for c in silabas[1:5:50]]
m = length(palabras)
for (nombre, f) in ("suma de letras" => suma_de_letras, "con la posición" => con_posicion)
    usados = length(Set(mod(f(p), m) for p in palabras))
    @printf("%-16s %d palabras en %d cajones distintos\n", nombre, m, usados)
end

## 4. El filtro que a veces dice sí cuando es no
#=
Si basta con una respuesta casi segura, no hace falta guardar las claves: solo marcar unos cuantos cajones por cada una.
Si alguno de los suyos está sin marcar, la clave no está, seguro. Si están todos marcados, seguramente está. (Se llama
filtro de Bloom.) Aquí, 8 marcas de memoria por clave.
=#
n = 10_000
marcas, funciones = falses(8n), [universal(8n) for _ in 1:5]
claves = randperm(10^7)[1:2n]
dentro, fuera = claves[1:n], claves[n+1:2n]
foreach(x -> foreach(f -> marcas[f(x)] = true, funciones), dentro)
quiza(x) = all(f -> marcas[f(x)], funciones)
println("de las que están, dice que sí: ", 100 * mean(quiza, dentro), " %")
println("de las que no están, dice que sí: ", 100 * mean(quiza, fuera), " %")
