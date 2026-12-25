#============================================================================

Pivote.jl — partir alrededor de un elemento elegido al azar

Ordenar y buscar la mediana con la misma idea: elegir un elemento, el pivote,
y separar los que van antes de los que van después. Reciben la función que
compara (`cmp`: −1, 0 o 1) y la que elige el pivote.

    include("Pivote.jl")
    rapido([3, 1, 2])                           # [1, 2, 3]
    el_que_ocupa(5, [9, 2, 7, 4, 5, 1, 8])      # 7: el quinto de menor a mayor
    veces(c -> rapido(1:100; comparar = c), cmp)

============================================================================#

include("Contar.jl")

"""
    partir(lista, k; comparar = cmp) -> (menores, iguales, mayores)

Separa la lista según lo que resulte de comparar cada elemento con el que está
en el lugar `k`, el pivote. Hace una comparación por cada uno de los demás.
"""
function partir(lista, k; comparar = cmp)
    pivote = lista[k]
    menores, iguales, mayores = [similar(lista, 0) for _ in 1:3]
    push!(iguales, pivote)
    for i in eachindex(lista)
        i == k && continue
        c = comparar(lista[i], pivote)
        push!(c < 0 ? menores : c > 0 ? mayores : iguales, lista[i])
    end
    return menores, iguales, mayores
end

"""
    rapido(lista; comparar = cmp, elegir = rand) -> Vector

Ordena partiendo alrededor de un pivote y haciendo lo mismo con cada lado.
`elegir(1:n)` dice qué lugar ocupa el pivote: al azar, si no se indica otra cosa.
"""
function rapido(lista; comparar = cmp, elegir = rand)
    length(lista) <= 1 && return collect(lista)
    menores, iguales, mayores = partir(lista, elegir(1:length(lista)); comparar)
    return vcat(rapido(menores; comparar, elegir), iguales,
                rapido(mayores; comparar, elegir))
end

"""
    el_que_ocupa(k, lista; comparar = cmp, elegir = rand)

El elemento que quedaría en el lugar `k` si se ordenara la lista, sin
ordenarla: tras partir, solo se sigue por el lado en el que está.
"""
function el_que_ocupa(k, lista; comparar = cmp, elegir = rand)
    menores, iguales, mayores = partir(lista, elegir(1:length(lista)); comparar)
    m, i = length(menores), length(iguales)
    k <= m && return el_que_ocupa(k, menores; comparar, elegir)
    k <= m + i && return iguales[1]
    return el_que_ocupa(k - m - i, mayores; comparar, elegir)
end
