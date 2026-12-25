#============================================================================

Exacto.jl — la solución exacta, sin mirarlo todo

Los métodos del capítulo «Buscar sin mirarlo todo»: podar, partir en dos
mitades, recordar conjuntos, deducir lo obligado y aprovechar que un número
sea pequeño. Todos son exponenciales, y todos llegan mucho más lejos que
probar todas las posibilidades.

    include("Exacto.jl")
    mochila([3, 4, 5], [4, 5, 6], 8)            # (valor = 10, …)
    resolver([[1, 2], [-1, 2], [-2, 3]], 3)     # valores que cumplen la fórmula
    length(reinas(8))                           # 92

============================================================================#

"""
    mochila(pesos, valores, cabe; podar = :cota) -> (valor, elegidos, nodos)

Qué objetos meter para que valgan lo más posible sin pasar de `cabe`. Decide
objeto a objeto. `podar` dice cuándo se abandona un camino: `:nada` (nunca),
`:peso` (cuando ya no cabe) o `:cota` (además, cuando ni en el mejor de los
casos se mejora lo que ya se tiene). `nodos` cuenta las decisiones tomadas.
"""
function mochila(pesos, valores, cabe; podar = :cota)
    n = length(pesos)
    orden = sortperm(valores ./ pesos; rev = true)      # el más valioso por kilo
    p, v = pesos[orden], valores[orden]
    mejor, elegidos, nodos = 0, Int[], 0

    # lo que se podría añadir si los objetos se pudieran cortar
    function cota(k, queda)
        total = 0.0
        while k <= n && p[k] <= queda
            total += v[k]
            queda -= p[k]
            k += 1
        end
        return k <= n ? total + v[k] * queda / p[k] : total
    end

    function decidir(k, peso, valor, dentro)
        nodos += 1
        podar != :nada && peso > cabe && return
        if peso <= cabe && valor > mejor
            mejor, elegidos = valor, dentro
        end
        k > n && return
        podar == :cota && valor + cota(k, cabe - peso) <= mejor && return
        decidir(k + 1, peso + p[k], valor + v[k], [dentro; orden[k]])
        decidir(k + 1, peso, valor, dentro)
    end
    decidir(1, 0, 0, Int[])
    return (valor = mejor, elegidos = sort(elegidos), nodos)
end

"""
    reinas(n) -> Vector

Todas las maneras de poner `n` reinas en un tablero de n × n sin que se
amenacen: en cada fila, la columna de la suya.
"""
function reinas(n)
    soluciones = Vector{Int}[]
    libre(columnas, c) = all(i -> columnas[i] != c &&
        abs(columnas[i] - c) != length(columnas) + 1 - i, eachindex(columnas))
    function poner(columnas)
        length(columnas) == n && return push!(soluciones, columnas)
        foreach(c -> libre(columnas, c) && poner([columnas; c]), 1:n)
    end
    poner(Int[])
    return soluciones
end

"""
    todas_las_sumas(valores) -> Vector

Las 2ⁿ sumas que se pueden hacer con unos valores.
"""
todas_las_sumas(valores) =
    foldl((sumas, x) -> [sumas; sumas .+ x], valores; init = [0])

"""
    suma_en_dos_mitades(valores, objetivo) -> Bool

¿Hay unos cuantos que sumen justo `objetivo`? Hace las sumas de cada mitad y
busca una de cada que lo completen.
"""
function suma_en_dos_mitades(valores, objetivo)
    medio = length(valores) ÷ 2
    izquierda = Set(todas_las_sumas(valores[1:medio]))
    return any(s -> objetivo - s in izquierda,
               todas_las_sumas(valores[medio+1:end]))
end

"""
    mejor_vuelta(D) -> (mide, vuelta)

La vuelta más corta por todas las ciudades (Held y Karp). Para cada conjunto
de ciudades y cada final, recuerda el mejor camino desde la primera.
"""
function mejor_vuelta(D)
    n = size(D, 1) - 1                          # la última hace de salida
    n == 0 && return 0.0, [1]
    C = fill(Inf, 2^n, n)                       # C[conjunto + 1, final]
    for c in 1:n
        C[1<<(c-1)+1, c] = D[n+1, c]
    end
    for S in 1:2^n-1, c in 1:n
        (S >> (c - 1)) & 1 == 1 && C[S+1, c] < Inf || continue
        for d in 1:n
            (S >> (d - 1)) & 1 == 1 && continue
            T = S | 1 << (d - 1)
            C[T+1, d] = min(C[T+1, d], C[S+1, c] + D[c, d])
        end
    end
    S, c = 2^n - 1, argmin(c -> C[2^n, c] + D[c, n+1], 1:n)
    mide, vuelta = C[2^n, c] + D[c, n+1], [c]
    while count_ones(S) > 1                     # hacia atrás
        antes = S & ~(1 << (c - 1))
        c = argmin(b -> (antes >> (b - 1)) & 1 == 1 ?
                        C[antes+1, b] + D[b, c] : Inf, 1:n)
        S = antes
        pushfirst!(vuelta, c)
    end
    return mide, [n + 1; vuelta]
end

"""
    resolver(formula, n) -> (valor, pruebas)

Unos valores que cumplen la fórmula, o `nothing`. Antes de probar, deduce: si
en una condición solo queda una posibilidad, es obligada. (Es el método de
Davis, Logemann y Loveland.) `pruebas` cuenta las veces que hubo que suponer.
"""
function resolver(formula, n)
    pruebas = 0
    function buscar(f, valor)
        while true                              # lo obligado
            any(isempty, f) && return nothing
            i = findfirst(c -> length(c) == 1, f)
            i === nothing && break
            valor[abs(f[i][1])] = f[i][1] > 0
            f = suponiendo(f, f[i][1])
        end
        isempty(f) && return valor
        l = argmin(length, f)[1]                # una de las más apretadas
        for s in (l, -l)
            pruebas += 1
            v = copy(valor)
            v[abs(s)] = s > 0
            r = buscar(suponiendo(f, s), v)
            r === nothing || return r
        end
        return nothing
    end
    return buscar(formula, falses(n)), pruebas
end

# la fórmula que queda si `l` es verdad: sobran las condiciones que lo tienen,
# y en las demás desaparece su contrario
suponiendo(f, l) = [filter(!=(-l), c) for c in f if !(l in c)]

"""
    pocos_vigilantes(parejas, k) -> Vector{Int} | nothing

¿Bastan `k` vigilantes? Un pasillo sin vigilar necesita uno en alguno de sus
extremos: se prueba cada uno. Como mucho 2ᵏ pruebas, sea como sea el museo.
"""
function pocos_vigilantes(parejas, k)
    isempty(parejas) && return Int[]
    k == 0 && return nothing
    for v in parejas[1]
        resto = pocos_vigilantes(filter(p -> !(v in p), parejas), k - 1)
        resto === nothing || return [v; resto]
    end
    return nothing
end
