#============================================================================

Certificados.jl — comprobar es fácil

Para varios problemas del capítulo «Fácil de comprobar», la función que
comprueba una solución que alguien trae hecha. Y para uno de ellos, repartir
una herencia, dos maneras de encontrarla: mirarlo todo, o con una tabla.

    include("Certificados.jl")
    reparto_justo([3, 5, 2, 4], [1, 3, 4])      # false: 9 contra 5
    repartir([3, 5, 2, 4])                      # [1, 4]: 7 contra 7
    colorea_bien([(1, 2), (2, 3)], [1, 2, 1])   # true

============================================================================#

include("Contar.jl")

"""
    reparto_justo(valores, lado) -> Bool

¿Suman lo mismo los objetos de `lado` que los demás?
"""
reparto_justo(valores, lado) = 2 * sum(valores[lado]; init = 0) == sum(valores)

"""
    repartir(valores; justo = reparto_justo) -> Vector{Int} | nothing

Busca un reparto justo mirando todos los posibles, uno tras otro. (El primer
objeto va siempre a este lado: así no se mira cada reparto dos veces.)
"""
function repartir(valores; justo = reparto_justo)
    n = length(valores)
    for k in 0:2^(n-1)-1
        lado = [i for i in 1:n if i == 1 || (k >> (i - 2)) & 1 == 1]
        justo(valores, lado) && return lado
    end
    return nothing
end

"""
    repartir_con_tabla(valores) -> (hay, casillas)

¿Hay un reparto justo? Va apuntando qué sumas se pueden conseguir con los
primeros objetos. También dice cuántas casillas ha rellenado.
"""
function repartir_con_tabla(valores)
    total = sum(valores)
    isodd(total) && return false, 0
    mitad = total ÷ 2
    posible = falses(mitad + 1)                 # posible[s+1]: ¿se puede sumar s?
    posible[1] = true
    for v in valores, s in mitad:-1:v
        posible[s+1] |= posible[s-v+1]
    end
    return posible[end], length(valores) * mitad
end

"""
    colorea_bien(parejas, color) -> Bool

¿Tienen colores distintos los dos de cada pareja?
"""
colorea_bien(parejas, color) = all(((a, b),) -> color[a] != color[b], parejas)

"""
    recorre_todo(n, parejas, orden) -> Bool

¿Pasa `orden` por los `n` lugares, una vez por cada uno, yendo siempre de un
lugar a otro con el que está unido?
"""
function recorre_todo(n, parejas, orden)
    unidos = Set([parejas; reverse.(parejas)])
    return sort(orden) == 1:n &&
           all(k -> (orden[k], orden[k+1]) in unidos, 1:n-1)
end
