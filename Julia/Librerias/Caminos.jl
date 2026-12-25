#============================================================================

Caminos.jl — caminos más cortos en una red

Una red es, para cada lugar, la lista de sus vecinos con lo que cuesta llegar
a cada uno: `red[u]` es un vector de parejas (v, coste). Con eso trabajan los
tres métodos del capítulo «El camino más corto».

    include("Caminos.jl")
    red = red_con(4, [(1, 2, 5), (2, 3, 1), (1, 3, 9), (3, 4, 2)])
    dist, previo = dijkstra(red, 1)
    dist[4]                                     # 8
    camino(previo, 4)                           # [1, 2, 3, 4]

============================================================================#

include("Contar.jl")

"""
    red_con(n, tramos; dirigida = false) -> Vector

La red con `n` lugares y los tramos (u, v, coste) que se dan. Si no es
dirigida, cada tramo se puede recorrer en los dos sentidos.
"""
function red_con(n, tramos; dirigida = false)
    red = [Tuple{Int, Int}[] for _ in 1:n]
    for (u, v, coste) in tramos
        push!(red[u], (v, coste))
        dirigida || push!(red[v], (u, coste))
    end
    return red
end

"""
    cuadricula(filas, columnas, coste) -> Vector

Un mapa de casillas: de cada una se pasa a sus cuatro vecinas, y `coste()` da
lo que cuesta cada tramo. La casilla (f, c) es el lugar (f − 1)·columnas + c.
"""
function cuadricula(filas, columnas, coste)
    lugar(f, c) = (f - 1) * columnas + c
    tramos = Tuple{Int, Int, Int}[]
    for f in 1:filas, c in 1:columnas
        c < columnas && push!(tramos, (lugar(f, c), lugar(f, c + 1), coste()))
        f < filas && push!(tramos, (lugar(f, c), lugar(f + 1, c), coste()))
    end
    return red_con(filas * columnas, tramos)
end

"""
    por_capas(red, salida) -> (pasos, previo)

El menor número de tramos desde la salida, sin mirar lo que cuestan: primero
los lugares a un paso, después los que están a dos…
"""
function por_capas(red, salida)
    pasos, previo = fill(-1, length(red)), zeros(Int, length(red))
    pasos[salida] = 0
    cola = [salida]                             # visitados, por orden de llegada
    for u in cola                               # (la cola crece mientras se recorre)
        for (v, _) in red[u]
            if pasos[v] == -1
                pasos[v], previo[v] = pasos[u] + 1, u
                push!(cola, v)
            end
        end
    end
    return pasos, previo
end

# Un montículo: un vector en el que cada elemento no es mayor que los de los
# lugares 2i y 2i+1. El menor está el primero, y entrar o salir cuesta log n.
function apuntar!(m, x)
    push!(m, x)
    i = length(m)
    while i > 1 && m[i] < m[i÷2]
        m[i], m[i÷2] = m[i÷2], m[i]
        i ÷= 2
    end
    return m
end

function sacar_menor!(m)
    menor, ultimo = m[1], pop!(m)
    isempty(m) && return menor
    m[1], i, n = ultimo, 1, length(m)
    while 2i <= n
        h = 2i < n && m[2i+1] < m[2i] ? 2i + 1 : 2i
        m[i] <= m[h] && break
        m[i], m[h] = m[h], m[i]
        i = h
    end
    return menor
end

"""
    dijkstra(red, salida; hasta = 0, sumar = +) -> (dist, previo)

Las distancias desde la salida, si ningún tramo cuesta menos que cero. Con
`hasta`, se detiene al llegar a ese lugar.
"""
function dijkstra(red, salida; hasta = 0, sumar = +)
    dist, previo = fill(Inf, length(red)), zeros(Int, length(red))
    cerrado = falses(length(red))
    dist[salida] = 0
    pendientes = [(0.0, salida)]
    while !isempty(pendientes)
        d, u = sacar_menor!(pendientes)
        cerrado[u] && continue                  # ya se había llegado antes
        cerrado[u] = true
        u == hasta && break
        for (v, coste) in red[u]
            nueva = sumar(d, coste)
            if nueva < dist[v]
                dist[v], previo[v] = nueva, u
                apuntar!(pendientes, (nueva, v))
            end
        end
    end
    return dist, previo
end

"""
    bellman(red, salida) -> (dist, previo, hay_ciclo)

Las distancias desde la salida, también con tramos de coste negativo: se
repasan todos los tramos hasta n − 1 veces. `hay_ciclo` avisa de que hay una
vuelta de coste negativo, y entonces no hay camino más corto.
"""
function bellman(red, salida)
    n = length(red)
    dist, previo = fill(Inf, n), zeros(Int, n)
    dist[salida] = 0
    for ronda in 1:n
        mejora = false
        for u in 1:n, (v, coste) in red[u]
            if dist[u] + coste < dist[v]
                dist[v], previo[v], mejora = dist[u] + coste, u, true
            end
        end
        mejora || return dist, previo, false
    end
    return dist, previo, true
end

"""
    camino(previo, llegada) -> Vector{Int}

El camino hasta `llegada`, siguiendo hacia atrás de dónde se vino.
"""
function camino(previo, llegada)
    ruta = [llegada]
    while previo[ruta[1]] != 0
        pushfirst!(ruta, previo[ruta[1]])
    end
    return ruta
end
