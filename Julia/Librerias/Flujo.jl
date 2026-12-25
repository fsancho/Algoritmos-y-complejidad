#============================================================================

Flujo.jl — cuánto cabe por una red de tuberías

El método de Ford y Fulkerson del capítulo «El cuello de botella»: buscar un
camino con sitio, llenarlo y repetir, pudiendo devolver lo que ya se envió. Al
acabar, los lugares a los que aún se llega dan el corte más estrecho.

Un tubo es (desde, hasta, capacidad).

    include("Flujo.jl")
    tubos = [(1, 2, 3), (1, 3, 2), (2, 3, 5), (2, 4, 2), (3, 4, 3)]
    r = flujo_maximo(4, tubos, 1, 4)
    r.total                                     # 5
    r.corte                                     # los tubos que lo impiden

============================================================================#

"""
    a_lo_ancho(libre, s, t) -> Vector{Int}

Un camino de `s` a `t` con el menor número de tubos, entre los que tienen
sitio (`libre[u, v] > 0`). Vacío, si no hay ninguno.
"""
function a_lo_ancho(libre, s, t)
    previo = zeros(Int, size(libre, 1))
    previo[s], cola = s, [s]
    for u in cola, v in axes(libre, 2)
        if previo[v] == 0 && libre[u, v] > 0
            previo[v] = u
            push!(cola, v)
        end
    end
    previo[t] == 0 && return Int[]
    ruta = [t]
    while ruta[1] != s
        pushfirst!(ruta, previo[ruta[1]])
    end
    return ruta
end

"""
    flujo_maximo(n, tubos, s, t; buscar = a_lo_ancho, devolver = true)
        -> (total, flujo, lado, corte, rondas)

Lo máximo que puede ir de `s` a `t`, cuánto lleva cada tubo (en el mismo orden
que `tubos`), los lugares del lado de `s` en el corte más estrecho, los tubos
de ese corte y cuántos caminos ha usado. `buscar` elige el camino; con
`devolver = false` no se puede deshacer lo enviado (y puede salir mal).
"""
function flujo_maximo(n, tubos, s, t; buscar = a_lo_ancho, devolver = true)
    cabe = zeros(Int, n, n)
    for (u, v, c) in tubos
        cabe[u, v] += c
    end
    libre, total, rondas = copy(cabe), 0, 0
    while true
        ruta = buscar(libre, s, t)
        isempty(ruta) && break
        pasos = collect(zip(ruta, ruta[2:end]))
        mas = minimum(libre[u, v] for (u, v) in pasos)
        for (u, v) in pasos
            libre[u, v] -= mas
            devolver && (libre[v, u] += mas)    # ahora se puede deshacer
        end
        total, rondas = total + mas, rondas + 1
    end
    lado = [v for v in 1:n if v == s || !isempty(a_lo_ancho(libre, s, v))]
    corte = [(u, v, c) for (u, v, c) in tubos if u in lado && !(v in lado)]
    pendiente = max.(cabe .- libre, 0)          # lo enviado, de lugar a lugar
    flujo = map(tubos) do (u, v, c)
        f = min(c, pendiente[u, v])
        pendiente[u, v] -= f
        f
    end
    return (; total, flujo, lado, corte, rondas)
end

"""
    emparejar(quieren, cosas) -> Vector{Int}

`quieren[i]` son las cosas (de 1 a `cosas`) que le valen a la persona i.
Reparte una como mucho a cada persona, a cuantas más mejor. Un 0 es que se ha
quedado sin ninguna.
"""
function emparejar(quieren, cosas)
    p = length(quieren)
    s, t = p + cosas + 1, p + cosas + 2
    tubos = [[(s, i, 1) for i in 1:p];
             [(i, p + c, 1) for i in 1:p for c in quieren[i]];
             [(p + c, t, 1) for c in 1:cosas]]
    flujo = flujo_maximo(t, tubos, s, t).flujo
    suya = zeros(Int, p)
    for ((u, v, _), f) in zip(tubos, flujo)
        u <= p && f == 1 && (suya[u] = v - p)
    end
    return suya
end
