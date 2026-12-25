#============================================================================

Reducciones.jl — convertir un problema en otro

Los disfraces del capítulo «El mismo problema, disfrazado». Una red es un
número de lugares y una lista de parejas unidas. Una fórmula es una lista de
condiciones; cada condición, una lista de números: 3 pide que la tercera
variable sea verdadera, −3 que sea falsa, y basta con que se cumpla uno.

    include("Reducciones.jl")
    f = [[1, 2], [-1, 3], [-2, -3]]             # (x1 o x2) y (no x1 o x3) y …
    una_solucion(f, 3)                          # [true, false, true]
    n, parejas = de_formula_a_red(f)            # la misma pregunta, en una red
    sin_roces(n, parejas, length(f))            # tres lugares sin unir entre sí

============================================================================#

"""
    sin_unir(parejas, grupo) -> Bool

¿Ninguna pareja del grupo está unida?
"""
sin_unir(parejas, grupo) = !any(((a, b),) -> a in grupo && b in grupo, parejas)

"""
    vigila(parejas, grupo) -> Bool

¿Tiene cada unión al menos un extremo en el grupo?
"""
vigila(parejas, grupo) = all(((a, b),) -> a in grupo || b in grupo, parejas)

"""
    todos_con_todos(parejas, grupo) -> Bool

¿Están unidas todas las parejas del grupo?
"""
function todos_con_todos(parejas, grupo)
    unidas = Set(minmax(a, b) for (a, b) in parejas)
    return all(minmax(a, b) in unidas for a in grupo for b in grupo if a < b)
end

"""
    al_reves(n, parejas) -> Vector

La red contraria: están unidos los que no lo estaban.
"""
function al_reves(n, parejas)
    unidas = Set(minmax(a, b) for (a, b) in parejas)
    return [(a, b) for a in 1:n for b in a+1:n if !((a, b) in unidas)]
end

"""
    cumple(formula, valor) -> Bool

¿Se cumplen todas las condiciones con esos valores?
"""
cumple(formula, valor) =
    all(c -> any(l -> valor[abs(l)] == (l > 0), c), formula)

"""
    una_solucion(formula, n) -> Vector{Bool} | nothing

Unos valores de las `n` variables que cumplen la fórmula, probándolos todos.
"""
function una_solucion(formula, n)
    for k in 0:2^n-1
        valor = [(k >> (i - 1)) & 1 == 1 for i in 1:n]
        cumple(formula, valor) && return valor
    end
    return nothing
end

"""
    de_colores_a_formula(n, parejas, k) -> formula

«¿Se pueden pintar los lugares con k colores?», escrito como fórmula. La
variable (v − 1)·k + c dice que el lugar v es del color c.
"""
function de_colores_a_formula(n, parejas, k)
    x(v, c) = (v - 1) * k + c
    alguno = [[x(v, c) for c in 1:k] for v in 1:n]
    distintos = [[-x(a, c), -x(b, c)] for (a, b) in parejas for c in 1:k]
    return [alguno; distintos]
end

"""
    de_formula_a_red(formula) -> (n, parejas)

Una red con un lugar por cada número de cada condición. Se unen los de una
misma condición, y cada x con cada no x. La fórmula se puede cumplir justo
cuando hay tantos lugares sin unir entre sí como condiciones.
"""
function de_formula_a_red(formula)
    lugares = [(i, l) for (i, c) in enumerate(formula) for l in c]
    n = length(lugares)
    parejas = [(a, b) for a in 1:n for b in a+1:n
               if lugares[a][1] == lugares[b][1] || lugares[a][2] == -lugares[b][2]]
    return n, parejas
end

"""
    sin_roces(n, parejas, k) -> Vector{Int} | nothing

Un grupo de `k` lugares sin unir entre sí. Se fija en un lugar: en un grupo
que no se pueda ampliar está él o está alguno de los unidos a él (si no, se
podría añadir). Prueba con cada uno, y si no sale, vuelve atrás.
"""
function sin_roces(n, parejas, k)
    unidas = falses(n, n)
    for (a, b) in parejas
        unidas[a, b] = unidas[b, a] = true
    end
    function buscar(grupo, quedan)
        length(grupo) == k && return sort(grupo)
        length(grupo) + length(quedan) < k && return nothing
        v = argmin(u -> count(w -> unidas[u, w], quedan), quedan)
        for u in [v; filter(w -> unidas[v, w], quedan)]
            r = buscar([grupo; u],
                       filter(w -> w != u && !unidas[u, w], quedan))
            r === nothing || return r
        end
        return nothing
    end
    return buscar(Int[], collect(1:n))
end
