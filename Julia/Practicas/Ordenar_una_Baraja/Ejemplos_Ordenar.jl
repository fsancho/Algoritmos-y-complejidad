#=
Ejemplos_Ordenar.jl — prácticas del capítulo «Ordenar una baraja»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. Insertar buscando con la búsqueda binaria: comparar poco y mover mucho
  2. Mezclar trozos que ya vienen ordenados
  3. ¿Desde cuántas cartas compensa la mezcla?
  4. El segundo mejor de un torneo
=#

## Preparación
include("../../Librerias/Ordenar.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. Insertar buscando con la búsqueda binaria: comparar poco y mover mucho
#=
El sitio de cada carta se busca partiendo por la mitad. Las comparaciones quedan muy cerca del límite, log₂ n!, pero para
abrir el hueco hay que correr las cartas de una en una, y eso no ha cambiado.
=#
function insercion_binaria(lista; menor = <)
    orden, movimientos = collect(lista), 0
    for i in 2:length(orden)
        carta, a, b = orden[i], 1, i                           # el sitio está entre a y b
        while a < b
            m = (a + b) ÷ 2
            menor(carta, orden[m]) ? (b = m) : (a = m + 1)
        end
        for k in i:-1:a+1
            orden[k] = orden[k-1]; movimientos += 1
        end
        orden[a] = carta
    end
    return orden, movimientos
end
println("     n   comparaciones   límite   movimientos    n²/4")
for n in (52, 500, 5000)
    lista = shuffle(1:n)
    @printf("%6d %15d %8.0f %13d %7d\n", n, veces(m -> insercion_binaria(lista; menor = m), <), sum(log2, 1:n),
            insercion_binaria(lista)[2], n^2 ÷ 4)
end

## 2. Mezclar trozos que ya vienen ordenados
#=
En la lista de abajo hay rachas ya ordenadas. Un método que las aproveche solo tiene que mezclarlas. Es la idea de los
métodos de ordenar de muchos lenguajes: funcionan muy bien con datos reales, que rara vez vienen del todo desordenados.
=#
function por_rachas(lista; menor = <)
    rachas = [[lista[1]]]
    for k in 2:length(lista)
        menor(lista[k], lista[k-1]) ? push!(rachas, [lista[k]]) : push!(rachas[end], lista[k])
    end
    while length(rachas) > 1
        rachas = [k < length(rachas) ? mezclar(rachas[k], rachas[k+1]; menor) : rachas[k] for k in 1:2:length(rachas)]
    end
    return rachas[1]
end
for (nombre, lista) in ("cinco tramos ordenados" => reduce(vcat, sort(rand(200)) for _ in 1:5), "al azar" => rand(1000))
    println(rpad(nombre, 24), "por rachas: ", lpad(veces(m -> por_rachas(lista; menor = m), <), 6),
            "    por mezcla: ", veces(m -> por_mezcla(lista; menor = m), <))
end

## 3. ¿Desde cuántas cartas compensa la mezcla?
# (en comparaciones; con un cronómetro sale un número mayor, porque la mezcla además reserva memoria)
tamanos = 2:30
medias(metodo) = [mean(veces(m -> metodo(shuffle(1:n); menor = m), <) for _ in 1:400) for n in tamanos]
plot(tamanos, medias(por_insercion); label = "inserción", linewidth = 2, xlabel = "cartas", ylabel = "comparaciones", legend = :topleft)
plot!(tamanos, medias(por_mezcla); label = "mezcla", linewidth = 2)
plot!(tamanos, [log2(factorial(big(n))) for n in tamanos]; label = "límite", color = :black, linestyle = :dash)

## 4. El segundo mejor de un torneo
#=
El segundo solo ha podido perder con el primero, así que basta con comparar a quienes perdieron con él. Con 2ᵏ
participantes son k, y se necesitan k − 1 partidos más.
=#
function primero_y_segundo(fuerzas; gana = >)
    ronda = [(f, eltype(fuerzas)[]) for f in fuerzas]          # cada cual, con la lista de a quiénes ha ganado
    while length(ronda) > 1
        siguiente = []
        for k in 1:2:length(ronda)-1
            (a, va), (b, vb) = ronda[k], ronda[k+1]
            push!(siguiente, gana(a, b) ? (a, [va; b]) : (b, [vb; a]))
        end
        isodd(length(ronda)) && push!(siguiente, ronda[end])
        ronda = siguiente
    end
    primero, vencidos = ronda[1]
    return primero, reduce((x, y) -> gana(x, y) ? x : y, vencidos)
end
for n in (16, 64, 1024)
    println(n, " participantes: ", primero_y_segundo(shuffle(1:n)), " con ",
            veces(g -> primero_y_segundo(shuffle(1:n); gana = g), >), " partidos (n + log₂ n − 2 = ", n + Int(log2(n)) - 2, ")")
end
