#=
Ejemplos_Busqueda.jl — prácticas del capítulo «Adivinar un número»

CÓMO USARLO EN VS CODE
  Cada bloque que empieza con «##» es una CELDA: ponte en ella y pulsa Alt+Intro para ejecutarla entera, o Mayús+Intro
  para ir línea a línea. Ejecuta las celdas en orden.

Esta práctica completa el capítulo: no repite sus ejemplos, sino que va un poco más allá.

ÍNDICE
  1. La raíz de dos, bit a bit
  2. La versión que lo estropeó
  3. Adivinar dónde estará: la búsqueda por interpolación
  4. ¿Desde cuándo compensa ordenar?
=#

## Preparación
include("../../Librerias/Busqueda.jl")
using Random, Statistics, Plots, Printf
Random.seed!(1)

## 1. La raíz de dos, bit a bit
function biseccion(cumple, a, b; pasos = 50)
    for paso in 1:pasos
        medio = (a + b) / 2
        cumple(medio) ? (b = medio) : (a = medio)
        paso % 10 == 0 && println(lpad(paso, 3), " preguntas: ", medio)
    end
    return (a + b) / 2
end
biseccion(x -> x^2 >= 2, 1.0, 2.0)
println("    y sqrt(2): ", sqrt(2))

## 2. La versión que lo estropeó
#=
Mil versiones de un programa. A partir de una de ellas, una función da un resultado mal. Cada prueba es cara (hay que
instalar la versión y ejecutarla), así que se cuentan.
=#
mala = rand(1:1000)
falla = Contador(version -> version >= mala)
println("La estropeó la versión ", primera(falla, 1000), " (era la ", mala, "), con ", falla.veces, " pruebas")

## 3. Adivinar dónde estará: la búsqueda por interpolación
#=
En un diccionario nadie busca «zapato» por la mitad: se abre por el final. Si los datos están repartidos de manera
uniforme, se puede calcular dónde debería estar cada uno. Con otros repartos, sale peor.
=#
function buscar_interpolando(lista, x; mirar = getindex)
    a, b = 1, length(lista)
    while a <= b
        va, vb = mirar(lista, a), mirar(lista, b)
        (x < va || x > vb) && return nothing
        medio = va == vb ? a : a + floor(Int, (b - a) * ((x - va) / (vb - va)))
        v = mirar(lista, medio)
        v == x && return medio
        v < x ? (a = medio + 1) : (b = medio - 1)
    end
    return nothing
end
for (nombre, datos) in (("uniformes", sort(rand(10^5))), ("muy desiguales", sort(rand(10^5) .^ 12)))
    muestra = rand(datos, 500)
    interpolando = mean(veces(m -> buscar_interpolando(datos, x; mirar = m), getindex) for x in muestra)
    binaria = mean(veces(m -> buscar(datos, x; menor = m), <) for x in muestra)
    @printf("%-15s  interpolando mira %8.1f casillas; por la mitad, %.1f\n", nombre, interpolando, binaria)
end

## 4. ¿Desde cuándo compensa ordenar?
#=
Buscar en una lista de n elementos sin ordenar cuesta, de media, n/2 comparaciones. Ordenarla cuesta unas n·log₂(n), y
después cada búsqueda cuesta log₂(n). ¿Cuántas búsquedas hay que hacer para que compense?
=#
n = 10_000
b = 0:60
plot(b, b .* n / 2; label = "sin ordenar", xlabel = "búsquedas", ylabel = "comparaciones", linewidth = 2, legend = :topleft)
plot!(b, n * log2(n) .+ b .* log2(n); label = "ordenando antes", linewidth = 2)
