#============================================================================

Arboles.jl — unirlo todo gastando lo menos posible

El algoritmo de Kruskal del capítulo «Unir todos los pueblos», con los grupos
que le hacen falta para saber si un tramo cierra una vuelta, y la manera de
recorrer TODOS los árboles, para comprobar que el suyo es el más barato.

Un tramo es (coste, a, b): así, ordenar los tramos es ordenarlos por coste.

    include("Arboles.jl")
    tramos = [(4, 1, 2), (1, 2, 3), (3, 1, 3)]
    kruskal(3, tramos)                          # [(1, 2, 3), (3, 1, 3)]
    sum(first, kruskal(3, tramos))              # 4

============================================================================#

"""
    raiz!(jefe, x) -> Int

Quién representa al grupo de `x`: se pregunta a su jefe, al jefe de su jefe…
De paso, todos los del camino quedan apuntando directamente a la raíz.
"""
function raiz!(jefe, x)
    r = x
    while jefe[r] != r
        r = jefe[r]
    end
    while jefe[x] != r
        jefe[x], x = r, jefe[x]
    end
    return r
end

"""
    unir!(jefe, talla, a, b) -> Bool

Junta los grupos de `a` y de `b`, el menor debajo del mayor. Devuelve `false`,
sin hacer nada, si ya estaban en el mismo.
"""
function unir!(jefe, talla, a, b)
    a, b = raiz!(jefe, a), raiz!(jefe, b)
    a == b && return false
    talla[a] < talla[b] && ((a, b) = (b, a))
    jefe[b] = a
    talla[a] += talla[b]
    return true
end

"""
    kruskal(n, tramos; grupos = 1) -> Vector

Los tramos que unen los `n` lugares gastando lo menos posible: se recorren del
más barato al más caro, y se toma cada uno que no cierre una vuelta. Con
`grupos` mayor que 1, se detiene cuando quedan esos grupos sueltos.
"""
function kruskal(n, tramos; grupos = 1)
    jefe, talla, elegidos = collect(1:n), ones(Int, n), similar(tramos, 0)
    for (coste, a, b) in sort(tramos)
        length(elegidos) == n - grupos && break
        unir!(jefe, talla, a, b) && push!(elegidos, (coste, a, b))
    end
    return elegidos
end

"""
    tramos_entre(puntos) -> Vector

Todos los tramos entre unos puntos del plano, con su longitud.
"""
tramos_entre(puntos) = [(hypot((puntos[i] .- puntos[j])...), i, j)
                        for i in eachindex(puntos) for j in i+1:length(puntos)]

"""
    arbol_del_codigo(codigo) -> Vector

El árbol que corresponde a una lista de n − 2 números entre 1 y n (su código
de Prüfer). A cada lista le corresponde un árbol distinto, y salen todos.
"""
function arbol_del_codigo(codigo)
    n = length(codigo) + 2
    faltan = [1 + count(==(v), codigo) for v in 1:n]
    ramas = Tuple{Int, Int}[]
    for v in codigo
        hoja = findfirst(==(1), faltan)
        push!(ramas, minmax(hoja, v))
        faltan[hoja] -= 1
        faltan[v] -= 1
    end
    push!(ramas, Tuple(findall(==(1), faltan)))
    return ramas
end

"""
    todos_los_arboles(n)

Los n^(n−2) árboles que unen `n` lugares.
"""
todos_los_arboles(n) = (arbol_del_codigo(c)
                        for c in Iterators.product(ntuple(_ -> 1:n, n - 2)...))
