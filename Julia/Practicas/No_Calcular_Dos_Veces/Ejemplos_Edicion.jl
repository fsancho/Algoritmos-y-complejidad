#=
Ejemplos_Edicion.jl — prácticas del capítulo «No calcular dos veces»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Un corrector de verdad, en pequeño
  2. Apuntar sin cambiar el programa: un diccionario
  3. El texto más parecido, dentro de otro más largo
  4. Partir un texto en líneas que queden bonitas
=#

## Preparación
include("../../Librerias/Edicion.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Un corrector de verdad, en pequeño
diccionario = split("algoritmo logaritmo ritmo árbol camino caminos cambio cambios moneda monedas tabla table tablero " *
                    "palabra palabras letra letras distancia instancia problema problemas programa programas número números")
corregir(p) = argmin(q -> distancia(p, q), diccionario)
for p in ("algoritno", "prolema", "distansia", "caminso", "nomero")
    println(rpad(p, 12), "→ ", corregir(p), "  (a distancia ", distancia(p, corregir(p)), ")")
end

## 2. Apuntar sin cambiar el programa: un diccionario
#=
No hace falta pensar en qué orden se llena la tabla: se deja la recurrencia como está y, antes de calcular, se mira si ya
se había calculado. Es la misma idea, con otro reparto del trabajo.
=#
function distancia_apuntando(a, b)
    a, b, apuntes = collect(a), collect(b), Dict{Tuple{Int, Int}, Int}()
    d(i, j) = get!(apuntes, (i, j)) do
        (i == 0 || j == 0) ? i + j : min(d(i - 1, j) + 1, d(i, j - 1) + 1, d(i - 1, j - 1) + (a[i] != b[j]))
    end
    return d(length(a), length(b)), length(apuntes)
end
println("distancia y preguntas distintas: ", distancia_apuntando("algoritmo", "logaritmo"))

## 3. El texto más parecido, dentro de otro más largo
#=
Buscar una palabra mal escrita DENTRO de un texto. Solo cambia la primera fila: empezar en cualquier lugar es gratis. Y la
respuesta es el menor número de la última.
=#
function donde_se_parece(palabra, texto)
    a, b = collect(palabra), collect(texto)
    D = [j == 0 ? i : 0 for i in 0:length(a), j in 0:length(b)]
    for i in eachindex(a), j in eachindex(b)
        D[i+1, j+1] = min(D[i, j+1] + 1, D[i+1, j] + 1, D[i, j] + (a[i] != b[j]))
    end
    fin = argmin(D[end, :]) - 1
    return D[end, fin+1], join(b[max(1, fin - length(a) + 1):fin])
end
texto = "en este libro cada capítulo empieza con un problema y acaba con un algoritmo que lo resuelve"
for p in ("prolbema", "algorimo", "capitulo")
    println(p, ": ", donde_se_parece(p, texto))
end

## 4. Partir un texto en líneas que queden bonitas
#=
Llenar cada línea todo lo que se pueda deja a veces una muy corta detrás. Mejor: que la suma de los CUADRADOS de los huecos
sea la menor posible. La pregunta: lo mejor para las primeras k palabras. Lo último es una línea.
=#
function en_lineas(palabras, ancho)
    n = length(palabras)
    mejor, desde = [0.0; fill(Inf, n)], zeros(Int, n)
    for k in 1:n
        for i in k:-1:1
            hueco = ancho - (sum(length, palabras[i:k]) + k - i)
            hueco < 0 && break
            coste = mejor[i] + (k == n ? 0 : hueco^2)          # en la última línea, el hueco no importa
            coste < mejor[k+1] && ((mejor[k+1], desde[k]) = (coste, i))
        end
    end
    lineas, k = String[], n
    while k > 0
        pushfirst!(lineas, join(palabras[desde[k]:k], " "))
        k = desde[k] - 1
    end
    return lineas
end
foreach(println, en_lineas(split(texto), 24))
