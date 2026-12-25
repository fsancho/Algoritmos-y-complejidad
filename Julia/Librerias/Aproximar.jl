#============================================================================

Aproximar.jl — soluciones casi mejores, con garantía o sin ella

Vueltas por unas ciudades y vigilantes para un museo, del capítulo «Casi lo
mejor». Las distancias van en una matriz; una vuelta es el orden en que se
visitan las ciudades (y de la última se vuelve a la primera).

    include("Aproximar.jl")
    D = distancias([(0, 0), (3, 0), (3, 4), (0, 4)])
    por_el_arbol(D)                             # una vuelta
    lo_que_mide(D, por_el_arbol(D))             # nunca más del doble de la mejor
    desenredar(D, [1, 3, 2, 4])                 # quita los cruces

============================================================================#

include("Arboles.jl")

"""
    distancias(puntos) -> Matrix

La distancia en línea recta entre cada dos puntos.
"""
distancias(puntos) = [hypot((p .- q)...) for p in puntos, q in puntos]

"""
    lo_que_mide(D, vuelta) -> Number

La longitud de la vuelta, con el regreso al principio.
"""
lo_que_mide(D, vuelta) =
    sum(D[vuelta[i], vuelta[mod1(i + 1, end)]] for i in eachindex(vuelta))

"""
    al_mas_cercano(D; desde = 1) -> Vector{Int}

Ir siempre a la ciudad más cercana de las que faltan. Sin garantías.
"""
function al_mas_cercano(D; desde = 1)
    vuelta, faltan = [desde], Set(axes(D, 1))
    delete!(faltan, desde)
    while !isempty(faltan)
        siguiente = argmin(c -> D[vuelta[end], c], faltan)
        push!(vuelta, siguiente)
        delete!(faltan, siguiente)
    end
    return vuelta
end

"""
    arbol_mas_barato(D) -> Vector

Los tramos (coste, a, b) del árbol que une todas las ciudades gastando menos.
Ninguna vuelta mide menos que él.
"""
arbol_mas_barato(D) = kruskal(size(D, 1),
    [(D[a, b], a, b) for a in axes(D, 1) for b in a+1:size(D, 1)])

"""
    por_el_arbol(D) -> Vector{Int}

Recorre el árbol más barato rodeándolo, y se salta las ciudades ya visitadas.
Si se cumple la desigualdad triangular, no pasa del doble de la mejor vuelta.
"""
function por_el_arbol(D)
    ramas = [Int[] for _ in axes(D, 1)]
    for (_, a, b) in arbol_mas_barato(D)
        push!(ramas[a], b)
        push!(ramas[b], a)
    end
    vuelta, vista = Int[], falses(size(D, 1))
    function visitar(u)
        vista[u] = true
        push!(vuelta, u)
        foreach(v -> vista[v] || visitar(v), ramas[u])
    end
    visitar(1)
    return vuelta
end

"""
    desenredar(D, vuelta) -> Vector{Int}

Mientras haya dos tramos que convenga cambiar por los otros dos posibles, los
cambia (es dar la vuelta a un trozo). En el plano, quita todos los cruces.
"""
function desenredar(D, vuelta)
    v, n = copy(vuelta), length(vuelta)
    mejora = true
    while mejora
        mejora = false
        for i in 1:n-1, j in i+1:n
            a, b, c, d = v[i], v[i+1], v[j], v[mod1(j + 1, n)]
            if D[a, c] + D[b, d] < D[a, b] + D[c, d] - 1e-9
                reverse!(v, i + 1, j)
                mejora = true
            end
        end
    end
    return v
end

"""
    vigilantes_a_pares(parejas) -> Vector{Int}

Recorre los pasillos y, si uno no está vigilado, pone un vigilante en CADA
extremo. Nunca usa más del doble de los necesarios.
"""
function vigilantes_a_pares(parejas)
    puestos = Int[]
    for (a, b) in parejas
        a in puestos || b in puestos || push!(puestos, a, b)
    end
    return puestos
end
