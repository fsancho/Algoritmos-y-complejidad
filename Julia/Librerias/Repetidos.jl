#============================================================================

Repetidos.jl — el mismo problema, resuelto con costes muy distintos

En el capítulo «El doble de datos» se comparan varias maneras de saber si en
una lista hay algo repetido, y de encontrar el tramo que más suma. Todas
aciertan; lo que cambia es cómo crece su coste.

    include("Repetidos.jl")
    repetidos_por_parejas([3, 1, 4, 1])         # true
    repetidos_ordenando([3, 1, 4, 1])           # true
    veces(ig -> repetidos_por_parejas(1:100; igual = ig), ==)       # 4950

============================================================================#

include("Contar.jl")

"""
    repetidos_por_parejas(lista; igual = ==) -> Bool

¿Hay dos elementos iguales? Compara cada uno con todos los que le siguen.
"""
function repetidos_por_parejas(lista; igual = ==)
    n = length(lista)
    for i in 1:n, j in i+1:n
        igual(lista[i], lista[j]) && return true
    end
    return false
end

"""
    repetidos_ordenando(lista; menor = <) -> Bool

¿Hay dos elementos iguales? Ordena la lista, y entonces los iguales quedan
juntos: basta con comparar cada uno con el siguiente.
"""
function repetidos_ordenando(lista; menor = <)
    ordenada = sort(lista; lt = menor)
    for i in 1:length(ordenada)-1
        menor(ordenada[i], ordenada[i+1]) || return true
    end
    return false
end

"""
    tramo_cubico(xs; mas = +) -> Number

La mayor suma de un tramo seguido de `xs`, sumando cada tramo desde cero.
"""
function tramo_cubico(xs; mas = +)
    n, mejor = length(xs), xs[1]
    for i in 1:n, j in i:n
        suma = xs[i]
        for k in i+1:j
            suma = mas(suma, xs[k])
        end
        mejor = max(mejor, suma)
    end
    return mejor
end

"""
    tramo_cuadratico(xs; mas = +) -> Number

Lo mismo, aprovechando que cada tramo es el anterior con un número más.
"""
function tramo_cuadratico(xs; mas = +)
    n, mejor = length(xs), xs[1]
    for i in 1:n
        suma = xs[i]
        mejor = max(mejor, suma)
        for j in i+1:n
            suma = mas(suma, xs[j])
            mejor = max(mejor, suma)
        end
    end
    return mejor
end

"""
    tramo_lineal(xs; mas = +) -> Number

Lo mismo en una sola pasada: el mejor tramo que acaba en un lugar es el mejor
que acaba en el anterior, alargado, o empieza ahí.
"""
function tramo_lineal(xs; mas = +)
    acaba_aqui = mejor = xs[1]
    for x in xs[2:end]
        acaba_aqui = acaba_aqui > 0 ? mas(acaba_aqui, x) : x
        mejor = max(mejor, acaba_aqui)
    end
    return mejor
end
