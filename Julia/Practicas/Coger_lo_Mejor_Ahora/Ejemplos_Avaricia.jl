#=
Ejemplos_Avaricia.jl — prácticas del capítulo «Coger lo mejor ahora»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Buscar el contraejemplo más pequeño
  2. El código de Huffman
  3. La mochila: por kilos y por sacos enteros
  4. ¿Qué monedas convendría tener?
=#

## Preparación
include("../../Librerias/Avaricia.jl")
include("../../Librerias/Edicion.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Buscar el contraejemplo más pequeño
#=
Una regla dudosa se tira con un ejemplo, y el ejemplo más pequeño es el que mejor se entiende. Se prueban días con pocas
charlas de horas enteras hasta que la regla falle.
=#
function contraejemplo(regla; tope = 8)
    for n in 1:5, _ in 1:20_000
        dia = [(a, a + rand(1:4)) for a in rand(1:tope, n)]
        mejor = el_mejor_valor(dia, ones(Int, n))
        length(por_regla(dia, regla)) < mejor && return sort(dia), mejor
    end
    return nothing
end
println("la más corta falla con:         ", contraejemplo(dura))
println("la que antes empieza falla con: ", contraejemplo(empieza))
println("la que antes acaba falla con:   ", contraejemplo(acaba))

## 2. El código de Huffman
#=
Los dos símbolos menos frecuentes se juntan en uno, y se repite. Al deshacer las parejas, uno lleva un 0 delante y el otro
un 1. Los símbolos frecuentes acaban con códigos cortos, y ningún código es el principio de otro.
=#
function huffman(texto)
    grupos = [(count(==(s), texto), Dict(s => "")) for s in unique(texto)]
    while length(grupos) > 1
        sort!(grupos; by = first, rev = true)
        (f1, a), (f2, b) = pop!(grupos), pop!(grupos)
        push!(grupos, (f1 + f2, merge(Dict(s => "0" * c for (s, c) in a), Dict(s => "1" * c for (s, c) in b))))
    end
    return grupos[1][2]
end
texto = "una regla sensata no es una regla correcta; pide que te enseñen el intercambio"
codigo = huffman(texto)
bits = sum(length(codigo[s]) for s in texto)
fijo = ceil(Int, log2(length(codigo)))
println("«e» → ", codigo['e'], "    «b» → ", codigo['b'])
println(length(texto), " símbolos: ", bits, " bits, frente a ", fijo * length(texto), " con un código de longitud fija")
frecuencias = [count(==(s), texto) / length(texto) for s in keys(codigo)]
@printf("bits por símbolo: %.3f; la entropía, que nadie puede bajar: %.3f\n", bits / length(texto), -sum(p * log2(p) for p in frecuencias))

## 3. La mochila: por kilos y por sacos enteros
# La regla «el más valioso por kilo» es perfecta si se puede coger parte de un saco, y puede ser muy mala si no.
pesos, valores, cabe = [1, 10], [2, 10], 10
orden = sortperm(valores ./ pesos; rev = true)
function a_sacos(orden, cabe)
    total = 0
    for i in orden
        pesos[i] <= cabe && ((total, cabe) = (total + valores[i], cabe - pesos[i]))
    end
    return total
end
println("con sacos enteros, la regla consigue ", a_sacos(orden, cabe), " y se podía ", maximum(valores))

## 4. ¿Qué monedas convendría tener?
#=
Con cuatro monedas menores de un euro, ¿cuáles hacen que el cambio medio lleve menos monedas? Se prueban todas las ternas
(la de 1 céntimo hace falta), y se marca si con ellas se puede dar el cambio sin pensar.
=#
medio(monedas) = mean(menos_monedas(99, monedas)[2:end])
candidatas = [([1, a, b, c], medio([1, a, b, c])) for a in 2:12 for b in a+1:35 for c in b+1:60]
sort!(candidatas; by = last)
avara(m) = all(c -> length(cambio_avaro(c, m)) == menos_monedas(c, m)[end], 1:99)
for (m, media) in candidatas[1:4]
    @printf("%-16s %.2f monedas de media   ¿vale la regla? %s\n", m, media, avara(m) ? "sí" : "no")
end
@printf("%-16s %.2f monedas de media\n", [1, 5, 10, 25], medio([1, 5, 10, 25]))
