#============================================================================

Busqueda.jl — buscar preguntando lo menos posible

En el capítulo «Adivinar un número» se busca en qué lugar una pregunta pasa de
contestarse «no» a contestarse «sí». La pregunta es una función `cumple`, y las
respuestas, en orden, tienen que ser primero todas `false` y luego todas `true`.

    include("Busqueda.jl")
    primera(k -> k^2 >= 2000, 1000)             # 45
    buscar([2, 3, 5, 7, 11], 7)                 # 4
    veces(p -> primera(p, 1000), k -> k >= 700) # preguntas que ha hecho

============================================================================#

include("Contar.jl")

"""
    primera(cumple, n) -> Int

El primer número de 1 a `n` que cumple la condición, preguntando siempre por la
mitad. Si no la cumple ninguno, devuelve `n + 1`.
"""
function primera(cumple, n)
    desde, hasta = 1, n + 1                      # la respuesta está entre los dos
    while desde < hasta
        medio = desde + (hasta - desde) ÷ 2
        if cumple(medio)
            hasta = medio                        # es este, o uno anterior
        else
            desde = medio + 1                    # es uno posterior
        end
    end
    return desde
end

"""
    primera_de_uno_en_uno(cumple, n) -> Int

Lo mismo que `primera`, preguntando por el 1, el 2, el 3…
"""
function primera_de_uno_en_uno(cumple, n)
    for k in 1:n
        cumple(k) && return k
    end
    return n + 1
end

"""
    buscar(lista, x; menor = <) -> Union{Int, Nothing}

El lugar de `x` en una lista ORDENADA, o `nothing` si no está.
"""
function buscar(lista, x; menor = <)
    lugar = primera(k -> !menor(lista[k], x), length(lista))
    lugar <= length(lista) && lista[lugar] == x && return lugar
    return nothing
end

"""
    preguntas_del_adversario(estrategia, n) -> Int

Juega a «adivina un número del 1 al `n`» contra alguien que no ha pensado
ninguno: contesta siempre lo que deja más números posibles. La `estrategia`
recibe el primero y el último de los que quedan y dice por cuál preguntar
(«¿es mayor que…?»). Devuelve cuántas preguntas hacen falta.
"""
function preguntas_del_adversario(estrategia, n)
    primero, ultimo, preguntas = 1, n, 0
    while primero < ultimo
        x = estrategia(primero, ultimo)
        preguntas += 1
        if x - primero + 1 >= ultimo - x         # quedan más si dice que no
            ultimo = x
        else
            primero = x + 1
        end
    end
    return preguntas
end
