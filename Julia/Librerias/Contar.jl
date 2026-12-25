#============================================================================

Contar.jl — contar las veces que un algoritmo hace algo

Un cronómetro da un número distinto cada vez y en cada ordenador. Una cuenta,
no. En este libro los algoritmos reciben como argumento la operación que
interesa contar (comparar, multiplicar, mirar una casilla…), y para contarla
se les da un `Contador` en su lugar.

    include("Contar.jl")
    menor = Contador(<)
    sort([3, 1, 2]; lt = menor)
    menor.veces                                 # cuántas comparaciones ha hecho

    veces(menor -> sort([3, 1, 2]; lt = menor), <)          # lo mismo, en una línea

============================================================================#

"""
    Contador(f) -> Contador

Una función que hace lo mismo que `f` y, además, cuenta en `veces` cuántas
veces se la llama.
"""
mutable struct Contador{F} <: Function
    f::F
    veces::Int
end
Contador(f) = Contador(f, 0)

function (c::Contador)(argumentos...)
    c.veces += 1
    return c.f(argumentos...)
end

"""
    veces(algoritmo, operacion) -> Int

Ejecuta `algoritmo(operacion)` y devuelve cuántas veces ha usado la operación.
"""
function veces(algoritmo, operacion)
    contada = Contador(operacion)
    algoritmo(contada)
    return contada.veces
end
