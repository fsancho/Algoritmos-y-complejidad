#============================================================================

Avaricia.jl — decidir sobre la marcha

Los algoritmos del capítulo «Coger lo mejor ahora»: elegir charlas que no se
solapen siguiendo una regla sencilla, compararlas con la mejor elección
posible, y dar el cambio con la moneda más grande.

Una charla es una pareja (empieza, acaba).

    include("Avaricia.jl")
    charlas = [(9, 11), (10, 12), (11, 13)]
    por_regla(charlas, acaba)                   # [(9, 11), (11, 13)]
    el_mejor_valor(charlas, [1, 5, 1])          # 5: a veces conviene la de en medio
    cambio_avaro(30, [1, 15, 25])               # [25, 1, 1, 1, 1, 1]

============================================================================#

"""
    empieza(charla), acaba(charla), dura(charla)

Las tres cosas en las que se puede fijar una regla.
"""
empieza(charla) = charla[1]
acaba(charla) = charla[2]
dura(charla) = charla[2] - charla[1]

"""
    se_solapan(a, b) -> Bool

¿Coinciden en algún momento? Si una acaba justo cuando empieza la otra, no.
"""
se_solapan(a, b) = a[1] < b[2] && b[1] < a[2]

"""
    por_regla(charlas, regla) -> Vector

Recorre las charlas de menor a mayor `regla(charla)`, y se queda con cada una
que no se solape con las que ya tiene.
"""
function por_regla(charlas, regla)
    elegidas = similar(charlas, 0)
    for c in sort(charlas; by = regla)
        any(e -> se_solapan(c, e), elegidas) || push!(elegidas, c)
    end
    return elegidas
end

"""
    el_mejor_valor(charlas, valores) -> Number

El mayor valor total de unas charlas que no se solapan, con una tabla: para
cada charla, por orden de final, o se da o no se da.
"""
function el_mejor_valor(charlas, valores)
    orden = sortperm(charlas; by = acaba)
    mejor = zeros(eltype(valores), length(charlas) + 1)
    for (k, i) in enumerate(orden)
        # cuántas de las anteriores acaban antes de que empiece esta
        antes = count(j -> acaba(charlas[j]) <= empieza(charlas[i]), orden[1:k-1])
        mejor[k+1] = max(mejor[k], mejor[antes+1] + valores[i])
    end
    return mejor[end]
end

"""
    cambio_avaro(cantidad, monedas) -> Vector

Las monedas que salen dando siempre la más grande que quepa.
"""
function cambio_avaro(cantidad, monedas)
    dadas = Int[]
    for m in sort(monedas; rev = true)
        while m <= cantidad
            push!(dadas, m)
            cantidad -= m
        end
    end
    return dadas
end
