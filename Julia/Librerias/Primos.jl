#============================================================================

Primos.jl — preguntar al azar, y equivocarse tan poco como se quiera

Dos comprobaciones del capítulo «Dudar un poco» que pueden fallar, y que
fallan tan pocas veces como se les pida: si un número es primo y si un
producto de matrices está bien hecho.

    include("Primos.jl")
    potencia(2, 560, 561)                # 1: el resto de 2^560 entre 561
    delata(2, 561)                       # true: 2 delata que 561 no es primo
    parece_primo(big(2)^127 - 1)         # true

============================================================================#

"""
    potencia(a, n, m) -> Integer

El resto de `aⁿ` al dividir entre `m`, con cuadrados sucesivos: tantas vueltas
como cifras binarias tiene `n`.
"""
function potencia(a, n, m)
    r, a = one(m), mod(a, m)
    while n > 0
        isodd(n) && (r = oftype(m, mod(widemul(r, a), m)))
        a = oftype(m, mod(widemul(a, a), m))
        n >>= 1
    end
    return mod(r, m)
end

"""
    primo_dividiendo(n) -> Bool

¿Es primo? Con seguridad, probando divisores hasta la raíz.
"""
primo_dividiendo(n) = n > 1 && all(d -> n % d != 0, 2:isqrt(n))

"""
    delata_fermat(a, n) -> Bool

¿Delata `a` que `n` es compuesto, con la prueba de Fermat?
"""
delata_fermat(a, n) = potencia(a, n - 1, n) != 1

"""
    delata(a, n) -> Bool

¿Delata `a` que el impar `n` es compuesto, con la prueba de Miller y Rabin?
Si dice que sí, `n` es compuesto con seguridad.
"""
function delata(a, n)
    s = trailing_zeros(n - 1)                   # n − 1 = 2ˢ · d, con d impar
    x = potencia(a, (n - 1) >> s, n)
    (x == 1 || x == n - 1) && return false
    for _ in 2:s
        x = oftype(n, mod(widemul(x, x), n))
        x == n - 1 && return false
    end
    return true
end

"""
    parece_primo(n; rondas = 20) -> Bool

`false`: es compuesto, seguro. `true`: es primo, o ha pasado una cosa cuya
probabilidad no llega a 1 entre 4^rondas.
"""
function parece_primo(n; rondas = 20)
    n < 4 && return n > 1
    iseven(n) && return false
    return !any(_ -> delata(rand(2:n-2), n), 1:rondas)
end

"""
    primo_al_azar(cifras; rondas = 20) -> (primo, intentos)

Prueba impares al azar con esas cifras hasta que uno parece primo.
"""
function primo_al_azar(cifras; rondas = 20)
    intentos = 0
    while true
        intentos += 1
        n = rand(big(10)^(cifras-1):big(10)^cifras - 1) | 1
        parece_primo(n; rondas) && return n, intentos
    end
end

"""
    parece_el_producto(A, B, C; rondas = 20) -> Bool

¿Es C = A·B? Sin multiplicar las matrices (Freivalds): con vectores al azar.
"""
parece_el_producto(A, B, C; rondas = 20) = all(1:rondas) do _
    x = rand(0:1, size(B, 2))
    A * (B * x) == C * x
end
