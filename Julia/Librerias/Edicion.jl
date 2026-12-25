#============================================================================

Edicion.jl — cuánto se parecen dos palabras

La distancia de edición del capítulo «No calcular dos veces»: primero a
ciegas, como la define la recurrencia; después con una tabla en la que cada
cuenta se hace una sola vez.

    include("Edicion.jl")
    distancia("algoritmo", "logaritmo")         # 3
    cambios("algoritmo", "logaritmo")           # cuáles son
    tabla_de_edicion("sol", "sal")              # la tabla entera

============================================================================#

include("Contar.jl")

"""
    distancia_a_ciegas(a, b; igual = ==) -> Int

La recurrencia, tal cual. Correcta y carísima: resuelve lo mismo muchas veces.
"""
function distancia_a_ciegas(a, b; igual = ==)
    a, b = collect(a), collect(b)
    function d(i, j)
        (i == 0 || j == 0) && return i + j
        return min(d(i - 1, j) + 1,             # borrar la última de a
                   d(i, j - 1) + 1,             # añadir la última de b
                   d(i - 1, j - 1) + !igual(a[i], b[j]))        # cambiarla
    end
    return d(length(a), length(b))
end

"""
    tabla_de_edicion(a, b; igual = ==) -> Matrix{Int}

En la fila i+1 y la columna j+1, la distancia entre las `i` primeras letras de
`a` y las `j` primeras de `b`.
"""
function tabla_de_edicion(a, b; igual = ==)
    a, b = collect(a), collect(b)
    n, m = length(a), length(b)
    D = [i == 0 || j == 0 ? i + j : 0 for i in 0:n, j in 0:m]
    for i in 1:n, j in 1:m
        D[i+1, j+1] = min(D[i, j+1] + 1, D[i+1, j] + 1,
                          D[i, j] + !igual(a[i], b[j]))
    end
    return D
end

"""
    distancia(a, b; igual = ==) -> Int

El menor número de letras que hay que borrar, añadir o cambiar para pasar de
`a` a `b`.
"""
distancia(a, b; igual = ==) = tabla_de_edicion(a, b; igual)[end, end]

"""
    cambios(a, b) -> Vector{String}

Los cambios de una de las maneras más cortas de pasar de `a` a `b`: se recorre
la tabla desde el final, preguntando de dónde viene cada número.
"""
function cambios(a, b)
    D = tabla_de_edicion(a, b)
    a, b = collect(a), collect(b)
    i, j, pasos = length(a), length(b), String[]
    while i > 0 || j > 0
        if i > 0 && j > 0 && D[i+1, j+1] == D[i, j] + (a[i] != b[j])
            a[i] != b[j] && push!(pasos, "cambiar $(a[i]) por $(b[j])")
            i, j = i - 1, j - 1
        elseif i > 0 && D[i+1, j+1] == D[i, j+1] + 1
            push!(pasos, "borrar $(a[i])")
            i -= 1
        else
            push!(pasos, "añadir $(b[j])")
            j -= 1
        end
    end
    return reverse(pasos)
end

"""
    menos_monedas(cantidad, monedas) -> Vector

El menor número de monedas que suman 0, 1, 2, …, `cantidad` (`Inf`, si no se
puede). La respuesta para `cantidad` es la última.
"""
function menos_monedas(cantidad, monedas)
    menos = fill(Inf, cantidad + 1)
    menos[1] = 0
    for c in 1:cantidad, m in monedas
        m <= c && (menos[c+1] = min(menos[c+1], menos[c-m+1] + 1))
    end
    return menos
end
