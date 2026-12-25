#============================================================================

Ordenar.jl — ordenar comparando

Los dos métodos del capítulo «Ordenar una baraja»: por inserción, como se
ordenan las cartas en la mano, y por mezcla, a mitades. Reciben la función
`menor(a, b)` con la que se compara, para poder contar las comparaciones o
para ordenar con otro criterio.

    include("Ordenar.jl")
    por_insercion([3, 1, 2])                    # [1, 2, 3]
    por_mezcla([3, 1, 2]; menor = >)            # [3, 2, 1]
    veces(m -> por_mezcla(1:52; menor = m), <)

============================================================================#

include("Contar.jl")

"""
    por_insercion(lista; menor = <) -> Vector

Ordena insertando cada elemento en su sitio entre los anteriores, que ya
están ordenados: se compara con ellos de derecha a izquierda.
"""
function por_insercion(lista; menor = <)
    orden = collect(lista)
    for i in 2:length(orden)
        carta, hueco = orden[i], i
        while hueco > 1 && menor(carta, orden[hueco-1])
            orden[hueco] = orden[hueco-1]       # la mayor se corre un lugar
            hueco -= 1
        end
        orden[hueco] = carta
    end
    return orden
end

"""
    mezclar(a, b; menor = <) -> Vector

Une dos listas ordenadas en una sola lista ordenada: la siguiente siempre es
la menor de las dos primeras.
"""
function mezclar(a, b; menor = <)
    junta = similar(a, 0)
    i = j = 1
    while i <= length(a) && j <= length(b)
        if menor(b[j], a[i])
            push!(junta, b[j]); j += 1
        else
            push!(junta, a[i]); i += 1
        end
    end
    return append!(junta, a[i:end], b[j:end])
end

"""
    por_mezcla(lista; menor = <) -> Vector

Parte la lista en dos mitades, ordena cada una del mismo modo y las mezcla.
"""
function por_mezcla(lista; menor = <)
    n = length(lista)
    n <= 1 && return collect(lista)
    medio = n ÷ 2
    izquierda = por_mezcla(lista[1:medio]; menor)
    derecha = por_mezcla(lista[medio+1:n]; menor)
    return mezclar(izquierda, derecha; menor)
end

"""
    todos_los_ordenes(n) -> Vector

Las n! maneras de ordenar los números 1, 2, …, n.
"""
function todos_los_ordenes(n)
    n == 0 && return [Int[]]
    return [vcat(o[1:k], n, o[k+1:end]) for o in todos_los_ordenes(n - 1)
            for k in 0:n-1]
end
