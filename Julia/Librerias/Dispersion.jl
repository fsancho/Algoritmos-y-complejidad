#============================================================================

Dispersion.jl — tablas de dispersión, hechas a mano

Una tabla con cajones y una función que dice, para cada clave, en qué cajón
va. Es lo que hay dentro de los `Dict` y los `Set` de Julia, aquí con las
piezas a la vista: la función de dispersión se elige, y las comparaciones se
pueden contar.

    include("Dispersion.jl")
    t = Tabla(10, x -> mod(x, 10) + 1)          # diez cajones, por la última cifra
    meter!(t, 37)
    esta(t, 37)                                 # true
    t = Tabla(10, universal(10))                # o una función elegida al azar

============================================================================#

include("Contar.jl")

"""
    Tabla(m, cajon) -> Tabla

Una tabla vacía con `m` cajones. `cajon(x)` dice, entre 1 y `m`, el de `x`.
"""
mutable struct Tabla{F}
    cajones::Vector{Vector{Int}}
    cajon::F
    cuantos::Int
end
Tabla(m::Int, cajon) = Tabla([Int[] for _ in 1:m], cajon, 0)

"""
    esta(t, x; igual = ==) -> Bool

¿Está `x` en la tabla? Solo se mira en su cajón.
"""
esta(t::Tabla, x; igual = ==) = any(y -> igual(x, y), t.cajones[t.cajon(x)])

"""
    meter!(t, x) -> Tabla

Guarda `x` en su cajón, si no estaba.
"""
function meter!(t::Tabla, x)
    esta(t, x) && return t
    push!(t.cajones[t.cajon(x)], x)
    t.cuantos += 1
    return t
end

"""
    el_mas_lleno(t) -> Int

Cuántas claves hay en el cajón más lleno.
"""
el_mas_lleno(t::Tabla) = maximum(length, t.cajones)

# un primo mayor que cualquier clave que usemos
const PRIMO = 2^31 - 1

"""
    universal(m) -> Function

Una función de dispersión elegida al azar en la familia
x ↦ ((a·x + b) mod p) mod m, para claves entre 0 y 2³¹ − 2.
"""
function universal(m)
    a, b = rand(1:PRIMO-1), rand(0:PRIMO-1)
    return x -> mod(mod(a * x + b, PRIMO), m) + 1
end

"""
    ampliar(t) -> Tabla

Una tabla con el doble de cajones y las mismas claves, repartidas de nuevo.
"""
function ampliar(t::Tabla)
    m = 2 * length(t.cajones)
    nueva = Tabla(m, universal(m))
    for cajon in t.cajones, x in cajon
        push!(nueva.cajones[nueva.cajon(x)], x)
        nueva.cuantos += 1
    end
    return nueva
end
